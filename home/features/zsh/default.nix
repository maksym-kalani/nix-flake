{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.zsh.enable = lib.mkEnableOption "Zsh configuration";

  config = lib.mkIf config.features.zsh.enable {
    programs.zsh = {
      enable = true;
      dotDir = "${config.xdg.configHome}/zsh";

      history = {
        size = 10000;
        save = 10000;
        path = "${config.home.homeDirectory}/.zsh_history";
        append = true;
        ignoreDups = true;
        ignoreSpace = true;
        share = true;
      };

      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      enableCompletion = true;

      oh-my-zsh = {
        enable = true;
        plugins = [
          "git"
          "sudo"
          "web-search"
          "copyfile"
          "copybuffer"
          "dirhistory"
        ];
      };

      shellAliases = {
        ls = "eza -a --icons=always";
        ll = "eza -al --icons=always";
        lt = "eza -a --tree --level=1 --icons=always";
        nf = "fastfetch";
        pf = "fastfetch";
        ff = "fastfetch";
      };

      initContent = ''
        if [[ $(tty) == *"pts"* ]]; then
          if [[ -n "$KITTY_WINDOW_ID" ]]; then
            fastfetch_pic=$(find "$HOME/Pictures/fastfetch-pics" -type f \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" \) 2>/dev/null | shuf -n 1)
            if [[ -n "$fastfetch_pic" ]]; then
              fastfetch --kitty "$fastfetch_pic" --logo-height 16
            else
              fastfetch
            fi
          else
            fastfetch
          fi
        fi

        ns() { nix shell "''${@/#/nixpkgs#}"; }
      '';
    };

    home.sessionPath = [
      "$HOME/.cargo/bin"
      "$HOME/.local/bin"
    ];

    # module sources `fzf --zsh` for keybindings/completion
    programs.fzf.enable = true;

    # module clears the init cache when the package store path changes
    programs.oh-my-posh = {
      enable = true;
      configFile = ./themes/probua.minimal.omp.json;
    };

    home.packages = with pkgs; [
      eza
      fastfetch
    ];

    xdg.configFile."fastfetch/config.jsonc".text = ''
      {
        "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
        "logo": {
          "type": "small"
        },
        "display": {
          "separator": " "
        },
        "modules": [
          {
              "key": "╭───────────╮",
              "type": "custom"
          },
          {
              "key": "│ {#31} user    {#keys}│",
              "type": "title",
              "format": "{user-name}"
          },
          {
              "key": "│ {#32}󰇅 hname   {#keys}│",
              "type": "title",
              "format": "{host-name}"
          },
          {
              "key": "│ {#33}󰅐 uptime  {#keys}│",
              "type": "uptime"
          },
          {
              "key": "│ {#34}{icon} distro  {#keys}│",
              "type": "os"
          },
          {
              "key": "│ {#35} kernel  {#keys}│",
              "type": "kernel"
          },
          {
              "key": "│ {#36} wm      {#keys}│",
              "type": "wm"
          },
          {
              "key": "│ {#36}󰇄 desktop {#keys}│",
              "type": "de"
          },
          {
              "key": "│ {#31} term    {#keys}│",
              "type": "terminal"
          },
          {
              "key": "│ {#32} shell   {#keys}│",
              "type": "shell"
          },
          {
              "key": "│ {#33}󰍛 cpu     {#keys}│",
              "type": "cpu",
              "showPeCoreCount": true
          },
          {
              "key": "│ {#34}󰉉 disk    {#keys}│",
              "type": "disk",
              "folders": "/"
          },
          {
              "key": "│ {#36} memory  {#keys}│",
              "type": "memory"
          },
          {
              "key": "├───────────┤",
              "type": "custom"
          },
          {
              "key": "│ {#39} colors  {#keys}│",
              "type": "colors",
              "symbol": "circle"
          },
          {
              "key": "╰───────────╯",
              "type": "custom"
          }
        ]
      }
    '';
  };
}
