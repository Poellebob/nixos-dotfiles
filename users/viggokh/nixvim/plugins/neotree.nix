{
  programs.nixvim.plugins.neo-tree = {
    enable = true;

    settings = {
      close_if_last_window = true;
      event_handlers = [
        {
          event = "file_open_requested";
          handler.__raw = ''
            function(args)
              if args.open_cmd ~= "edit" then
                return
              end

              local function is_empty_buffer(buf)
                return vim.api.nvim_buf_is_loaded(buf)
                  and vim.api.nvim_buf_get_name(buf) == ""
                  and vim.bo[buf].buftype == ""
                  and not vim.bo[buf].modified
                  and vim.api.nvim_buf_line_count(buf) == 1
                  and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
              end

              -- Neo-tree opens files with :buffer, which leaves an empty
              -- startup buffer behind when it replaces it in the editor window.
              for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                local buf = vim.api.nvim_win_get_buf(win)
                if is_empty_buffer(buf) then
                  vim.schedule(function()
                    if vim.api.nvim_win_is_valid(win)
                      and vim.api.nvim_win_get_buf(win) ~= buf
                      and is_empty_buffer(buf)
                      and #vim.fn.win_findbuf(buf) == 0 then
                      vim.api.nvim_buf_delete(buf, {})
                    end
                  end)
                end
              end
            end
          '';
        }
      ];
      default_component_configs = {
        indent = {
          with_expanders = true;
        };
      };
      filesystem = {
        follow_current_file.enabled = true;
        hijack_netrw_behavior = "open_default";
        filtered_items = {
          visible = true;
          hide_dotfiles = false;
          hide_gitignored = false;
        };
        window = {
          mappings = {
            "l" = {
              __raw = ''
                function(state)
                  local node = state.tree:get_node()
                  if node.type == "directory" and node:is_expanded() then
                    require("neo-tree.ui.renderer").focus_node(state, node.id)
                    vim.cmd("normal! j")
                  else
                    require("neo-tree.sources.filesystem.commands").open(state)
                  end
                end
              '';
            };
            "h" = {
              __raw = ''
                function(state)
                  local node = state.tree:get_node()
                  local parent_id = node:get_parent_id()
                  if node.type == "directory" and node:is_expanded() then
                    require("neo-tree.sources.filesystem.commands").close_node(state)
                  elseif parent_id then
                    require("neo-tree.ui.renderer").focus_node(state, parent_id)
                  else
                    local cwd = vim.fn.fnamemodify(vim.fn.getcwd(), ":p")
                    local root = vim.fn.fnamemodify(state.path, ":p")
                    if root ~= cwd and root:sub(1, #cwd) == cwd then
                      require("neo-tree.sources.filesystem.commands").navigate_up(state)
                    end
                  end
                end
              '';
            };
            "<esc>" = "close_window";
          };
        };
      };
      window = {
        mappings = {
          "<esc>" = "close_window";
        };
      };
    };
  };

  programs.nixvim.keymaps = [
    {
      mode = "n";
      key = "<leader>e";
      action = "<cmd>Neotree toggle<CR>";
      options.desc = "File explorer";
    }
  ];

  programs.nixvim.autoCmd = [
    {
      event = "WinLeave";
      desc = "Close Neo-tree when focus moves to another editor window";
      callback.__raw = ''
        function(args)
          if vim.bo[args.buf].filetype ~= "neo-tree" then
            return
          end

          local win = vim.api.nvim_get_current_win()
          local state = require("neo-tree.sources.manager").get_state_for_window(win)
          vim.schedule(function()
            local focused = vim.api.nvim_get_current_win()
            if state and state.winid == win and focused ~= win
              and vim.api.nvim_win_is_valid(win)
              and vim.api.nvim_win_get_buf(win) == args.buf
              -- Keep the tree open while using floating previews and dialogs.
              and vim.api.nvim_win_get_config(focused).relative == "" then
              require("neo-tree.ui.renderer").close(state, false)
            end
          end)
        end
      '';
    }
    {
      event = "FileType";
      pattern = [
        "neo-tree"
        "neo-tree-popup"
      ];
      callback.__raw = ''
        function(args)
          vim.schedule(function()
            for _, win in ipairs(vim.api.nvim_list_wins()) do
              if vim.api.nvim_win_get_buf(win) == args.buf then
                local wo = vim.wo[win]
                wo.statuscolumn = ""
                wo.foldcolumn = "0"
                wo.signcolumn = "no"
                wo.number = false
                wo.relativenumber = false
                wo.colorcolumn = ""
              end
            end
          end)
        end
      '';
      desc = "Clear gutter options in neo-tree windows";
    }
  ];
}
