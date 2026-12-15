{
  config,
  lib,
  pkgs,
  ...
}:
let
  servers = import ../../../lib/agent-mcp.nix;
  patch = pkgs.writeText "shared-agent-mcp.json" (builtins.toJSON { mcpServers = servers; });
  claudePatch = pkgs.writeText "claude-agent-mcp.json" (
    builtins.toJSON {
      mcpServers = lib.mapAttrs (
        _: server:
        server
        // {
          type = if server ? url then "http" else "stdio";
        }
      ) servers;
    }
  );
  # Empty strings disable Claude Code's Co-Authored-By / "Generated with" lines.
  claudeSettingsPatch = pkgs.writeText "claude-settings.json" (
    builtins.toJSON {
      attribution = {
        commit = "";
        pr = "";
      };
    }
  );
in
{
  home.activation.sharedAgentMcp = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.python3}/bin/python3 ${./merge-agent-config.py} \
      ${lib.escapeShellArg "${config.home.homeDirectory}/.claude.json"} ${claudePatch}
    run ${pkgs.python3}/bin/python3 ${./merge-agent-config.py} \
      ${lib.escapeShellArg "${config.home.homeDirectory}/.claude/settings.json"} ${claudeSettingsPatch}
    run ${pkgs.python3}/bin/python3 ${./merge-agent-config.py} \
      ${lib.escapeShellArg "${config.home.homeDirectory}/.pi/agent/mcp.json"} ${patch}
  '';
}
