# home-manager module of herdr-setup: the herdr-placement skill, difftastic for the
# sleeve-changes panel, and the layouts, themes, mods, keys and settings copied into the
# Herdr app's folder. Herdr rewrites those files, so they are copies, not links.
{ self }:
{ config, lib, pkgs, ... }:
let
  cfg = config.herdr-setup;
  appHome = "${config.home.homeDirectory}/.config/herdr-app";
  # The source last copied into Herdr. A switch copies again only when it changed, so
  # changes made in the app survive switches that don't touch herdr-setup.
  stampFile = "${appHome}/.herdr-setup-source";
  # Activation starts with an empty PATH; herdr-app and agent-history live in ~/.local/bin.
  copyPath = lib.concatStringsSep ":" [
    (lib.makeBinPath [ pkgs.coreutils pkgs.diffutils pkgs.rsync ])
    "${config.home.homeDirectory}/.local/bin"
    "/usr/bin"
    "/bin"
  ];
in
{
  options.herdr-setup.enable = lib.mkEnableOption "the Herdr app setup (layouts, mods, skill)";

  config = lib.mkIf cfg.enable {
    home.file.".claude/skills/herdr-placement/SKILL.md".source =
      "${self}/herdr/home/.claude/skills/herdr-placement/SKILL.md";

    home.packages = [ pkgs.difftastic ];

    home.activation.herdrSetup = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ "$(cat ${lib.escapeShellArg stampFile} 2>/dev/null)" != "${self}" ]; then
        # A subshell, so this PATH doesn't leak into home-manager's later steps.
        (
          export PATH="${copyPath}"
          if run ${self}/herdr/post-install && [ -d ${lib.escapeShellArg "${appHome}/mods"} ]; then
            run sh -c 'echo "$1" > "$2"' _ "${self}" ${lib.escapeShellArg stampFile}
          fi
        )
      fi
    '';
  };
}
