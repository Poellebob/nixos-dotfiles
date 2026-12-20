"""Format tabular rows after latexindent sets the surrounding indentation."""

import re
import sys
from dataclasses import dataclass


# Consume commands and inline verbatim before looking for structural punctuation.
TOKEN = re.compile(
    r"(?P<verbatim>\\(?:verb\*?|lstinline(?:\[[^\]]*\])?)"
    r"(?P<delimiter>[^a-zA-Z\s]).*?(?P=delimiter))"
    r"|(?P<environment>\\(?P<action>begin|end)\{(?P<name>[^{}\s]+)\})"
    r"|(?P<terminator>(?:\\\\\*?|\\tabularnewline\b)(?:[ \t]*\[[^\]]*\])?)"
    r"|(?P<command>\\(?:[a-zA-Z@]+|.))"
    r"|(?P<comment>%.*)|(?P<brace>[{}])|(?P<separator>&)|(?P<space>[ \t]+)"
)
TABLE_RULE = re.compile(
    r"\\(?:toprule|midrule|bottomrule|specialrule|hline|cline|cmidrule|"
    r"hhline|addlinespace|noalign)\b"
)
VERBATIM = {
    "verbatim", "verbatim*", "Verbatim", "lstlisting", "minted",
    "filecontents", "filecontents*",
}
NO_INDENT = re.compile(r"%[ \t]*\\(?P<action>begin|end)\{(?P<name>noindent|cmhtest)\}")
END_OF_ROW = re.compile(r"[ \t]*(?:%.*)?$")


def brace_change(token):
    return 1 if token[0] == "{" else -1


def table_bounds(lines):
    """Find tabular environments, excluding comments and verbatim text."""
    starts = []
    bounds = {}
    verbatim = None
    no_indent = None
    for index, line in enumerate(lines):
        if verbatim:
            if line.lstrip().startswith(r"\end{" + verbatim + "}"):
                verbatim = None
            continue
        marker = NO_INDENT.match(line.lstrip())
        if marker:
            if marker["action"] == "begin":
                no_indent = marker["name"]
            elif marker["name"] == no_indent:
                no_indent = None
            continue
        if no_indent:
            continue

        for token in TOKEN.finditer(line):
            if token.lastgroup != "environment":
                continue
            name = token["name"]
            if name in VERBATIM and token["action"] == "begin":
                verbatim = name
                break
            if name == "tabular":
                if token["action"] == "begin":
                    starts.append((index, token.end()))
                elif starts:
                    start, preamble = starts.pop()
                    # Leave multiline column specifications to latexindent.
                    arguments = list(TOKEN.finditer(lines[start], preamble))
                    braces = [token for token in arguments if token.lastgroup == "brace"]
                    if start < index and braces and sum(map(brace_change, braces)) == 0:
                        bounds[start] = index
    return bounds


@dataclass
class Row:
    cells: list[str]
    terminator: str
    separate_terminator: bool

    def compact(self, indent, widths=()):
        cells = self.cells.copy()
        for column, width in enumerate(widths):
            cells[column] = cells[column].ljust(width)
        body = " & ".join(cells)
        if not cells[0]:
            body = body.lstrip(" ")
        return indent + (body + " " if body else "") + self.terminator


def read_row(lines, start):
    """Return one logical row, or its original lines for complex TeX."""
    cells = [[]]
    depth = 0
    environments = []
    preserve = False
    for index in range(start, len(lines)):
        line = lines[index]
        content = line.lstrip()
        if index != start and not (depth or environments) and (
            not content or TABLE_RULE.match(content) or content.startswith("%")
        ):
            return lines[start:index], index

        if environments and environments[-1] in VERBATIM:
            if content.startswith(r"\end{" + environments[-1] + "}"):
                environments.pop()
            continue

        fragment_start = 0
        for token in TOKEN.finditer(line):
            kind = token.lastgroup
            if kind == "environment":
                preserve = True
                if token["action"] == "begin":
                    environments.append(token["name"])
                    if token["name"] in VERBATIM:
                        break
                elif environments and environments[-1] == token["name"]:
                    environments.pop()
            elif kind == "brace":
                depth += brace_change(token)
            elif kind == "command" and token[0][1:].isspace():
                preserve = True  # Trimming an explicit control space can change TeX.
            elif not (depth or environments):
                if kind == "comment":
                    preserve = True
                elif kind in {"separator", "terminator"}:
                    fragment = line[fragment_start:token.start()].strip()
                    if fragment:
                        cells[-1].append(fragment)
                    if kind == "separator":
                        cells.append([])
                        fragment_start = token.end()
                        continue

                    end = index + 1
                    if preserve or not END_OF_ROW.fullmatch(line[token.end():]):
                        return lines[start:end], end
                    values = [" ".join(fragments) for fragments in cells]
                    standalone = not line[:token.start()].strip()
                    return Row(values, line[token.start():], standalone), end

        fragment = line[fragment_start:].strip()
        if fragment:
            cells[-1].append(fragment)
    return lines[start:], len(lines)


def cell_words(cell):
    """Split only at spaces outside braces, commands, and inline verbatim."""
    depth = 0
    start = 0
    for token in TOKEN.finditer(cell):
        if token.lastgroup == "brace":
            depth += brace_change(token)
        elif token.lastgroup == "space" and depth == 0:
            yield cell[start:token.start()], token[0]
            start = token.end()
    yield cell[start:], ""


def wrap_cell(cell, prefix, indent, step, suffix, columns):
    lines = []
    line = prefix
    gap = ""
    continuation = indent + step
    for word, following_space in cell_words(cell):
        end = "" if following_space else suffix
        if gap and (len(line + gap + word + end) > columns or line.endswith(r"\par")):
            lines.append(line)
            line = continuation + word
        else:
            line += gap + word
        gap = following_space
    if len(line + suffix) > columns and suffix:
        return [*lines, line.rstrip(), indent + suffix.lstrip()]
    return [*lines, (line + suffix).rstrip()]


def format_long_row(row, indent, step, columns):
    lines = []
    for index, cell in enumerate(row.cells):
        if index == 0 and not cell and len(row.cells) > 1:
            continue
        prefix = indent + "& " if index else indent
        is_last = index == len(row.cells) - 1
        suffix = " " + row.terminator if is_last and not row.separate_terminator else ""
        lines.extend(wrap_cell(cell, prefix, indent, step, suffix, columns))
    if row.separate_terminator:
        lines.append(indent + row.terminator)
    return lines


def aligned_rows(rows, indent, columns):
    """Align the rows that can stay on one line, widest overflow first."""
    candidates = {
        index: row for index, row in enumerate(rows)
        if len(row.compact(indent)) <= columns
    }
    aligned = {}
    while candidates:
        widths = [
            max(map(len, cells)) for cells in zip(*(row.cells[:-1] for row in candidates.values()))
        ]
        aligned = {index: row.compact(indent, widths) for index, row in candidates.items()}
        widest = max(aligned, key=lambda index: len(aligned[index]))
        if len(aligned[widest]) <= columns:
            break
        del candidates[widest]
        del aligned[widest]
    return aligned


def format_rows(rows, indent, step, columns):
    compact = aligned_rows(rows, indent, columns)
    lines = []
    previous_row_was_long = False
    for index, row in enumerate(rows):
        long_row = index not in compact
        if lines and (previous_row_was_long or long_row):
            lines.append("")
        if long_row:
            lines.extend(format_long_row(row, indent, step, columns))
        else:
            lines.append(compact[index])
        previous_row_was_long = long_row
    return lines


def format_body(lines, indent, step, columns):
    result = []
    rows = []
    pending_blanks = []

    def flush_rows():
        if rows:
            result.extend(format_rows(rows, indent, step, columns))
            rows.clear()

    index = 0
    while index < len(lines):
        line = lines[index]
        if not line.strip():
            pending_blanks.append(line)
            index += 1
            continue
        if TABLE_RULE.match(line.lstrip()) or line.lstrip().startswith("%"):
            flush_rows()
            result.extend(pending_blanks)
            pending_blanks.clear()
            result.append(line)
            index += 1
            continue

        row, index = read_row(lines, index)
        if isinstance(row, Row):
            if rows and len(rows[-1].cells) != len(row.cells):
                flush_rows()
                result.extend(pending_blanks)
            rows.append(row)
        else:
            flush_rows()
            result.extend(pending_blanks)
            result.extend(row)
        pending_blanks.clear()

    flush_rows()
    return result + pending_blanks


def format_tables(source, step, columns):
    lines = source.split("\n")
    bounds = table_bounds(lines)

    def format_region(start, stop):
        result = []
        index = start
        while index < stop:
            line = lines[index]
            result.append(line)
            end = bounds.get(index)
            if end is not None and end < stop:
                indent = line[:len(line) - len(line.lstrip())] + step
                body = format_region(index + 1, end)
                result.extend(format_body(body, indent, step, columns))
                result.append(lines[end])
                index = end
            index += 1
        return result

    return "\n".join(format_region(0, len(lines)))


if __name__ == "__main__":
    width, columns = map(int, sys.argv[1:])
    sys.stdout.write(format_tables(sys.stdin.read(), " " * width, columns))
