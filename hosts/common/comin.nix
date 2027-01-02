{
  config,
  inputs,
  pkgs,
  ...
}:
let
  notify = pkgs.writeShellScript "comin-ntfy" ''
    case "$COMIN_PHASE/$COMIN_STATUS" in
      deploy/done) priority=2 title="deployed" tag=white_check_mark ;;
      deploy/failed | build/failed) priority=4 title="$COMIN_PHASE failed" tag=x ;;
      *) exit 0 ;;
    esac
    ${pkgs.curl}/bin/curl --fail --silent --show-error \
      --connect-timeout 5 --max-time 15 \
      -H "Title: ${config.networking.hostName} comin $title" \
      -H "Priority: $priority" \
      -H "Tags: $tag" \
      -d "''${COMIN_GIT_SHA:0:7} $COMIN_GIT_REF: $COMIN_GIT_MSG $COMIN_ERROR_MSG" \
      http://192.168.2.50:8081/homelab || true
  '';
in
{
  imports = [ inputs.comin.nixosModules.comin ];
  nixpkgs.overlays = [ inputs.comin.overlays.default ];

  services.comin = {
    enable = true;
    remotes = [
      {
        name = "origin";
        url = "https://github.com/maksym-kalani/nix-flake.git";
        branches.main.name = "develop";
      }
    ];
    postDeploymentCommand = notify;
    postBuildCommand = notify;
  };
}
