{
  config,
  lib,
  pkgs,
  ...
}:

{
  home.packages = with pkgs; [
    doggo    # DNS client
    dust     # Disk usage analyzer
    dysk     # Disk usage/filesystem info tool
    jaq      # jq clone written in Rust
    nixd     # Nix language server
    nixfmt   # Nix code formatter
    onefetch # Git repository summary tool
    ouch     # Archive/compression tool
    pik      # Interactive process picker/killer
    procs    # Modern replacement for ps
    # proxelar # Programmable MITM proxy for HTTP/HTTPS traffic
    sd       # Find & replace CLI (sed alternative)
    serie    # Git commit graph visualizer
    tailspin # Log file highlighter
    tokei    # Code statistics tool
    xh       # HTTP client (httpie alternative)

    # Development
    # devenv
    oha  # HTTP load testing tool

    # Fonts
    dm-mono
    dm-sans
    ibm-plex
    # jetbrains-mono
    martian-mono

    # Networking
    gping    # Ping with a graph
    sniffnet # Network traffic monitor
  ];

  home.sessionPath = [
    "${config.home.homeDirectory}/.bun/bin"
    "${config.home.homeDirectory}/.npm/bin"
  ];

  programs = {
    aria2.enable = true;
    bash.enable = true;
    bat.enable = true;
    bottom.enable = true;
    broot.enable = true;
    carapace.enable = true;
    eza.enable = true;
    fd.enable = true;
    fzf.enable = true;
    gpg.enable = true;
    # granted.enable = true;
    # jq.enable = true;
    kubecolor.enable = true;
    mise = {
      enable = true;

      # Use the upstream Apple Silicon release to avoid compiling mise on Darwin.
      package = lib.mkIf (pkgs.stdenv.hostPlatform.system == "aarch64-darwin") (
        pkgs.runCommand "mise-2026.11.6-bin" { meta.mainProgram = "mise"; } ''
          install -Dm755 ${
            pkgs.fetchurl {
              url = "https://github.com/jdx/mise/releases/download/v2026.11.6/mise-v2026.11.6-macos-arm64";
              hash = "sha256-i5s0WfMxveHnuDDYKd3dfNpaVYBjED5FH7qfl26RrNs=";
            }
          } "$out/bin/mise"
        ''
      );

      globalConfig = {
        tools = {
          # Languages
          bun = "latest";
          node = "latest";
          python = "latest";
          rust = "latest";

          # Package Managers
          aube = "latest";
          cargo-binstall = "latest";
          uv = "latest";

          # MCP Servers
          "cargo:bevy_brp_mcp" = "latest";
        };
      };
    };
    navi.enable = true;
    nix-index-database.comma.enable = true;
    # npm.enable = true;
    ripgrep.enable = true;
    tealdeer.enable = true;
    trippy.enable = true;
    zoxide.enable = true;
  };
}
