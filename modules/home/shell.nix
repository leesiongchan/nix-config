{
  pkgs,
  lib,
  config,
  ...
}:

let
  shellAliases = {
    cat = "bat";
    df = "dysk";
    dig = "doggo";
    du = "dust";
    find = "fd";
    grep = "rg";
    jq = "jaq";
    kubectl = "kubecolor";
    ls = "eza";
    ping = "gping";
    pkill = "pik";
    ps = "procs";
    # sed = "sd";
    tail = "tspin";
    top = "btm";
    tree = "broot";
    vi = "hx";
  };
in
{
  # @ref https://github.com/nix-community/home-manager/blob/master/modules/programs/direnv.nix
  programs.direnv = {
    enable = true;

    nix-direnv.enable = true;
  };

  # @ref https://github.com/nix-community/home-manager/blob/master/modules/programs/fish.nix
  programs.fish = {
    inherit shellAliases;
    enable = true;
    shellInit = ''
      if not status is-interactive
        ${lib.getExe config.programs.mise.package} activate fish --shims | source
      end
    '';

    plugins = [
      {
        name = "plugin-git";
        src = pkgs.fishPlugins.plugin-git.src;
      }
    ];
  };

  home.packages = with pkgs; [
    cship
  ];

  # @ref https://github.com/nix-community/home-manager/blob/master/modules/programs/starship.nix
  programs.starship = {
    enable = true;
    presets = [ "catppuccin-powerline" ];

    # @ref https://github.com/stephenleo/cship#1--hero--recommended
    settings.cship = {
      lines = [
        "$starship_prompt"
        "$cship.model $cship.effort $cship.cost $cship.context_bar $cship.usage_limits $cship.peak_usage"
      ];

      model = {
        symbol = " ";
        style = "bold cyan";
      };

      effort = {
        symbol = "⚡ ";
        style = "fg:#7dcfff";
        high_style = "fg:#e0af68";
        xhigh_style = "bold fg:#e0af68";
        max_style = "bold fg:#f7768e";
      };

      context_bar = {
        symbol = " ";
        filled_char = "●";
        empty_char = "○";
        format = "[$symbol$value]($style)";
        width = 10;
        style = "fg:#7dcfff";
        warn_threshold = 40.0;
        warn_style = "fg:#e0af68";
        critical_threshold = 70.0;
        critical_style = "bold fg:#f7768e";
      };

      cost = {
        symbol = "💰 ";
        style = "fg:#a9b1d6";
        warn_threshold = 10;
        warn_style = "fg:#e0af68";
        critical_threshold = 50;
        critical_style = "bold fg:#f7768e";
      };

      # starship's own claude-code profile has no 5h/weekly rate-limit
      # module yet (github.com/starship/starship#7441); cship's native
      # usage_limits module covers exactly that gap.
      usage_limits = {
        five_hour_format = " 5h {pct}% ({reset})";
        seven_day_format = " 7d {pct}% ({reset})";
        separator = " ";
        warn_threshold = 50.0;
        warn_style = "fg:#e0af68";
        critical_threshold = 80.0;
        critical_style = "bold fg:#f7768e";
      };
    };
  };

  # @ref https://github.com/nix-community/home-manager/blob/master/modules/programs/zsh.nix
  programs.zsh = {
    inherit shellAliases;
    enable = true;

    # Framework
    oh-my-zsh = {
      enable = true;

      extraConfig = ''
        # @ref https://github.com/ohmyzsh/ohmyzsh/wiki/Settings#disable_magic_functions
        DISABLE_MAGIC_FUNCTIONS=true
      '';
      plugins = [
        "git"
        "kubectl"
      ];
    };

    # Plugins
    autosuggestion.enable = true;
    historySubstringSearch.enable = true;
    syntaxHighlighting.enable = true;
  };
}
