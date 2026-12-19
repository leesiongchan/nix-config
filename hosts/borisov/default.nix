{
  lib,
  pkgs,
  user,
  ...
}:

let
  # The ingestion route only accepts traffic from home and Tailscale.
  metricsEndpoint = "https://metrics.harflix.lol/opentelemetry/v1/metrics";
  logsEndpoint = "https://metrics.harflix.lol/opentelemetry/v1/logs";
in
{
  # Resolve private ingestion through home DNS, including over Tailscale.
  environment.etc."resolver/metrics.harflix.lol".text = "nameserver 192.168.0.240\n";

  homebrew = {
    casks = [
      # AI
      # { name = "comfy"; args = { appdir = "~/Applications"; }; }
      # { name = "draw-things"; args = { appdir = "~/Applications"; }; }

      # Development
      { name = "xcodes-app"; args = { appdir = "~/Applications"; }; }

      # Design
      { name = "blender"; args = { appdir = "~/Applications"; }; }

      # Messenger
      { name = "discord"; args = { appdir = "~/Applications"; }; }

      # Networking
      { name = "private-internet-access"; args = { appdir = "~/Applications"; }; }
      { name = "tailscale-app"; args = { appdir = "~/Applications"; }; }

      # Productivity
      { name = "logi-options+"; args = { appdir = "~/Applications"; }; }
    ];
    masApps = {
      # Browser Extensions
      "JSON Peep for Safari" = 1458969831;
      "Keepa - Price Tracker" = 1533805339;
      "Noir – Dark Mode for Safari" = 1592917505;
    };
  };

  home-manager.users.${user} = { config, ... }: {
    imports = [
      ({ inputs, ... }: {
        programs.claude-code.plugins.penpot-ai-kit = builtins.path {
          name = "penpot-ai-kit";
          path = inputs.penpot-ai-kit;
        };
        programs.codex.contextOverride = ''
          - For Penpot design work, read ${inputs.penpot-ai-kit}/AGENTS.md and route requests using
            ${inputs.penpot-ai-kit}/skills/penpot-router/SKILL.md. The kit's shared references,
            workflows, and prompts are in ${inputs.penpot-ai-kit}.
        '';
      })
    ];

    programs.claude-code.settings.env = {
      CLAUDE_CODE_ENABLE_TELEMETRY = "1";
      OTEL_METRICS_EXPORTER = "otlp";
      OTEL_LOGS_EXPORTER = "otlp";
      OTEL_EXPORTER_OTLP_LOGS_PROTOCOL = "http/protobuf";
      OTEL_EXPORTER_OTLP_LOGS_ENDPOINT = logsEndpoint;
      OTEL_LOG_USER_PROMPTS = "0";
      OTEL_EXPORTER_OTLP_METRICS_PROTOCOL = "http/protobuf";
      OTEL_EXPORTER_OTLP_METRICS_ENDPOINT = metricsEndpoint;
      OTEL_EXPORTER_OTLP_METRICS_TEMPORALITY_PREFERENCE = "cumulative";
    };

    programs.codex.settings = {
      analytics.enabled = true;
      otel = {
        environment = "homelab";
        exporter.otlp-http = {
          endpoint = logsEndpoint;
          protocol = "binary";
        };
        trace_exporter = "none";
        log_user_prompt = false;
        metrics_exporter.otlp-http = {
          endpoint = metricsEndpoint;
          protocol = "binary";
        };
      };
    };

    # home.packages = with pkgs; [
    #   # Productivity
    #   openlogi
    # ];

    programs.mise.globalConfig.tools = {
      # k8s
      kubectl = "latest";
      "cargo:kdash" = "latest";
    };

    programs.mcp = {
      servers = {
        # Apps must enable Bevy's `bevy_remote` feature and add `RemotePlugin`.
        # @ref https://github.com/natepiano/bevy_brp
        # Installed via mise (cargo-binstall)
        bevy.command = "bevy_brp_mcp";
        # @ref https://projects.blender.org/lab/blender_mcp
        blender = {
          command = "${pkgs.uv}/bin/uvx";
          args = [
            "--from"
            "git+https://projects.blender.org/lab/blender_mcp.git@v1.0.3#subdirectory=mcp"
            "blender-mcp"
          ];
        };
        penpot.url = "https://design.harflix.lol/mcp/stream?userToken=eyJhbGciOiJBMjU2S1ciLCJlbmMiOiJBMjU2R0NNIn0.eb6Lc-_IF1Oqer8SmGoMpd336JlHWNRPz432U7wIV7l33wA8_mHqJw.sAwplHLdXBLsd7-I.XtaX2JJ-D2MGROCCDryOK7AWot3VcVW4eLd_ObL8F3fCLIHmsy5ITM0gHm5pFc7kdGU9TXaLlW0tEOgK7zjbwZmWmtTrzQs5XQ6-QmmTF9TGxkuyBcAyoKAX37nP2_31ka6--fn-xrKEbevojayEPPomNK0DKHpO5Cp2KttKSwmasZ1f8byRhmZxCRTphcevrN0IMyiFDsdJ_KyRuqlbBXs.d6woPpEseMtJhAH5KscQuQ";
        # @ref https://github.com/usekaneo/kaneo/blob/main/apps/docs/core/integrations/mcp.mdx
        kaneo.url = "https://tasks.harflix.lol/api/mcp";
        # @ref https://docs.silverbullet.md/Integrations/MCP
        silverbullet.url = "https://notes.harflix.lol/.mcp";
        # @ref https://developer.apple.com/documentation/xcode/giving-external-agents-access-to-xcode#Update-Intelligence-settings-to-give-external-agents-access-to-Xcode
        xcode = { command = "xcrun"; args = [ "mcpbridge" ]; };
      };
    };

    programs.fnox = {
      enable = true;

      settings = {
        prompt_auth = false;
        providers.openbao-ai = rec {
          type = "vault";
          address = "https://vault.harflix.lol";
          path = "homelab/ai";
          credential_command = ''
            ${lib.getExe pkgs.vault} write -address=${lib.escapeShellArg address} -field=token auth/approle/login \
              ${lib.escapeShellArg "role_id=@${config.sops.secrets.bao_role_id.path}"} \
              ${lib.escapeShellArg "secret_id=@${config.sops.secrets.bao_secret_id.path}"}
          '';
        };
        profiles.browserless.secrets = {
          BROWSERLESS_TOKEN = {
            provider = "openbao-ai";
            value = "browserless/TOKEN";
            env = "exec";
            if_missing = "error";
          };
          AGENT_BROWSER_CDP = {
            default = "wss://browser.harflix.lol/chromium?token=\${BROWSERLESS_TOKEN}";
            env = "exec";
            if_missing = "error";
          };
        };
      };
    };
  };
}
