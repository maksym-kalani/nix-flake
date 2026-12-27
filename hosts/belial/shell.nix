{ config, pkgs, ... }:
{
  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  sops.secrets.vikunja_api_token.owner = "maksym";

  home-manager.users.maksym.programs.zsh.initContent = ''
    if [[ -r "${config.sops.secrets.vikunja_api_token.path}" ]]; then
      IFS= read -r VIKUNJA_API_TOKEN < "${config.sops.secrets.vikunja_api_token.path}" || true
      export VIKUNJA_API_TOKEN
    fi
  '';

  environment.interactiveShellInit = ''
    alias rebuild='sudo nixos-rebuild switch --flake .#belial'
  '';

  services.getty.helpLine = ''
    \e[1;34m          ▗▄▄▄       ▗▄▄▄▄    ▄▄▄▖             \e[1;31m\e[0m
    \e[1;34m          ▜███▙       ▜███▙  ▟███▛             \e[1;31m\e[0m
    \e[1;34m           ▜███▙       ▜███▙▟███▛              \e[1;31m\e[0m
    \e[1;34m            ▜███▙       ▜██████▛               \e[1;31m\e[0m
    \e[1;34m     ▟█████████████████▙ ▜████▛     ▟▙         \e[1;31m\e[0m
    \e[1;34m    ▟███████████████████▙ ▜███▙    ▟██▙        \e[1;31m@@@@@@@   @@@@@@@@  @@@       @@@   @@@@@@   @@@\e[0m
    \e[1;34m           ▄▄▄▄▖           ▜███▙  ▟███▛        \e[1;31m@@@@@@@@  @@@@@@@@  @@@       @@@  @@@@@@@@  @@@\e[0m
    \e[1;34m          ▟███▛             ▜██▛ ▟███▛         \e[1;31m@@!  @@@  @@!       @@!       @@!  @@!  @@@  @@!\e[0m
    \e[1;34m         ▟███▛               ▜▛ ▟███▛          \e[1;31m!@   @!@  !@!       !@!       !@!  !@!  @!@  !@!\e[0m
    \e[1;34m▟███████████▛                  ▟██████████▙    \e[1;31m@!@!@!@   @!!!:!    @!!       !!@  @!@!@!@!  @!!\e[0m
    \e[1;34m▜██████████▛                  ▟███████████▛    \e[1;31m!!!@!!!!  !!!!!:    !!!       !!!  !!!@!!!!  !!!\e[0m
    \e[1;34m      ▟███▛ ▟▙               ▟███▛             \e[1;31m!!:  !!!  !!:       !!:       !!:  !!:  !!!  !!:\e[0m
    \e[1;34m     ▟███▛ ▟██▙             ▟███▛              \e[1;31m:!:  !:!  :!:        :!:      :!:  :!:  !:!   :!:\e[0m
    \e[1;34m    ▟███▛  ▜███▙           ▝▀▀▀▀               \e[1;31m :: ::::   :: ::::   :: ::::   ::  ::   :::   :: ::::\e[0m
    \e[1;34m    ▜██▛    ▜███▙ ▜██████████████████▛         \e[1;31m:: : ::   : :: ::   : :: : :  :     :   : :  : :: : :\e[0m
    \e[1;34m     ▜▛     ▟████▙ ▜████████████████▛          \e[1;31m\e[0m
    \e[1;34m           ▟██████▙         ▜███▙              \e[1;31m\e[0m
    \e[1;34m          ▟███▛▜███▙         ▜███▙             \e[1;31m\e[0m
    \e[1;34m         ▟███▛  ▜███▙         ▜███▙            \e[1;31m\e[0m
    \e[1;34m         ▝▀▀▀    ▀▀▀▀▘         ▀▀▀▘            \e[1;31m\e[0m
  '';
}
