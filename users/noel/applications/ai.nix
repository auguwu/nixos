{
  pkgs,
  lib,
  ...
}: let
  i-have-adhd = "${pkgs.fetchFromGitHub {
    owner = "ayghri";
    repo = "i-have-adhd";
    rev = "658a9d0ff51e087300d864d8fa3569426337f997";
    hash = "sha256-CflypQ4xAqRdxFW9/PaPawlDcl1r80Se/qdPxitKbB8=";
  }}/skills/i-have-adhd";
in {
  programs.claude-code = {
    enable = true;
    enableMcpIntegration = true;
    settings = {
      includeCoAuthoredBy = false;
      remoteControlAtStartup = false;
      permissions.allow = [
        "WebSearch"
        "WebFetch"
        "Read(/nix/store/**)"
      ];

      hooks.SessionStart = [
        {
          matcher = "startup|clear|compact";
          hooks = [
            {
              type = "command";
              command = "${pkgs.coreutils}/bin/cat ${i-have-adhd}/SKILL.md";
            }
          ];
        }
      ];
    };

    skills = {
      inherit i-have-adhd;
    };
  };

  programs.mcp = {
    enable = true;
    servers = {
      nixos = {
        command = lib.getExe pkgs.mcp-nixos;
      };
    };
  };
}
