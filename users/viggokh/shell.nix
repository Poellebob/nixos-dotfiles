{ pkgs, ... }:

{
  home.packages = with pkgs; [
    afetch
    btop
    duf
    dust
    git
    lazygit
    openssh
  ];

  services.ssh-agent.enable = true;

  programs = {
    bat = {
      enable = true;
      config.pager = "never";
    };

    fd = {
      enable = true;
      hidden = true;
      ignores = [
        ".git"
        "*.bak"
      ];
    };

    fzf = {
      enable = true;
      enableZshIntegration = true;
      defaultCommand = "fd --type f --hidden --exclude .git";
      fileWidget.command = "fd --type f --hidden --exclude .git";
      changeDirWidget.command = "fd --type d --hidden --exclude .git";
      defaultOptions = [ "--preview 'bat --color=always {}'" ];
    };

    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    ripgrep.enable = true;

    eza = {
      enable = true;
      enableZshIntegration = true;
      git = true;
      icons = "auto";
    };

    zsh = {
      enable = true;
      defaultKeymap = "emacs";
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      # eza's integration supplies ls, ll, la, lla, and lt.
      shellAliases = {
        cd = "z";
        tree = "eza --tree";
        du = "dust";
        df = "duf";
        top = "btop";
        lg = "lazygit";
        less = "less -R";
        hibernate = "systemctl hibernate";
        suspend = "systemctl suspend";
        reboot = "systemctl reboot";
        poweroff = "systemctl poweroff";
        logout = ''loginctl terminate-session "$XDG_SESSION_ID"'';
      };
    };

    starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = true;
        directory.style = "cyan";
        character = {
          success_symbol = "[>](green)";
          error_symbol = "[>](red)";
        };
        git_branch = {
          style = "purple";
          symbol = "󰘬 ";
        };
        git_status.style = "purple";
        cmd_duration.disabled = false;
        aws.symbol = "󰸏 ";
        bun.symbol = " ";
        c.symbol = "󰙱 ";
        conda.symbol = "󱔎 ";
        dart.symbol = "󰔶 ";
        docker_context.symbol = "󰡨 ";
        elixir.symbol = "󰘉 ";
        elm.symbol = "󰏚 ";
        golang.symbol = "󰟓 ";
        haskell.symbol = "󰲒 ";
        java.symbol = "󰬷 ";
        julia.symbol = "󱌞 ";
        kotlin.symbol = "󱈙 ";
        lua.symbol = "󰢱 ";
        memory_usage.symbol = "󰍛 ";
        nim.symbol = "󰆥 ";
        nix_shell.symbol = "󱄅 ";
        nodejs.symbol = "󰎙 ";
        package.symbol = "󰏗 ";
        php.symbol = "󰌟 ";
        python.symbol = "󰌠 ";
        ruby.symbol = "󰴭 ";
        rust.symbol = "󱘗 ";
        scala.symbol = " ";
        swift.symbol = "󰛥 ";
        zig.symbol = "󱐋 ";
      };
    };
  };
}
