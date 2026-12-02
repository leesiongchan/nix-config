{ nixpkgs, inputs }:

hostname:
{
  system,
  user,
  email,
}:

let
  isDarwin = system == "aarch64-darwin";

  homeDir = if isDarwin then "/Users/${user}" else "/home/${user}";

  hostConfig = ../hosts/${hostname};
  moduleConfig = if isDarwin then ../modules/darwin else ../modules/nixos;

  # FIXME: no darwin modules yet
  # catppuccinModules = if isDarwin then inputs.catppuccin.darwinModules else inputs.catppuccin.nixosModules;
  homeManagerModules =
    if isDarwin then inputs.home-manager.darwinModules else inputs.home-manager.nixosModules;
  sopsModules = if isDarwin then inputs.sops-nix.darwinModules else inputs.sops-nix.nixosModules;

  systemFunc = if isDarwin then inputs.darwin.lib.darwinSystem else nixpkgs.lib.nixosSystem;
in
systemFunc {
  inherit system;

  modules = [
    {
      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
      nixpkgs.config.allowUnfree = true;
      nixpkgs.overlays = [
        (final: prev: {
          direnv = prev.direnv.overrideAttrs (old: {
            doCheck = false;
          });

          # Not yet in nixpkgs.
          # @ref https://github.com/stephenleo/cship
          cship = final.rustPlatform.buildRustPackage rec {
            pname = "cship";
            version = "1.8.3";

            src = final.fetchFromGitHub {
              owner = "stephenleo";
              repo = "cship";
              rev = "v${version}";
              hash = "sha256-wGav3UXcN8UzeY8vFZgILSi1OZSHk9hqpm9/0P1D36c=";
            };

            cargoHash = "sha256-X9V/oAe7HdhLdF9YCVzzfPyKpV76o1Hrq6Tph5dpUn0=";

            meta = with final.lib; {
              description = "A beautiful, fully customizable statusline for Claude Code";
              homepage = "https://github.com/stephenleo/cship";
              license = licenses.asl20;
              mainProgram = "cship";
            };
          };
        })
      ];
    }
  ]
  ++ nixpkgs.lib.optionals isDarwin [
    inputs.nix-homebrew.darwinModules.nix-homebrew
    {
      nix-homebrew = {
        inherit user;
        enable = true;
        package = inputs.brew-src // {
          name = "brew-7.0.18";
          version = "7.0.18";
        };

        enableRosetta = false;
        mutableTaps = false;
        taps = {
          "homebrew/homebrew-core" = inputs.homebrew-core;
          "homebrew/homebrew-cask" = inputs.homebrew-cask;
          "hewigovens/homebrew-tap" = inputs.hewigovens-tap;
          "lightpanda-io/homebrew-browser" = inputs.lightpanda-browser-tap;
          # "ralph/homebrew-spotifly" = inputs.spotifly-tap;
        };
        trust = {
          taps = [
            "hewigovens/homebrew-tap"
            "lightpanda-io/homebrew-browser"
          ];
        };
      };
    }
  ]
  ++ [
    sopsModules.sops
    # catppuccinModules.catppuccin
    homeManagerModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        users.${user} = ../modules/home;
        extraSpecialArgs = { inherit homeDir user email inputs; };
        sharedModules = [
          inputs.agent-skills.homeManagerModules.default
          inputs.catppuccin.homeModules.catppuccin
          inputs.hunk.homeManagerModules.default
          inputs.nix-index-database.homeModules.default
          inputs.omp.homeManagerModules.default
          inputs.sops-nix.homeManagerModules.sops
        ];
      };
    }

    moduleConfig
    hostConfig
  ];
  specialArgs = { inherit homeDir hostname user; };
}
