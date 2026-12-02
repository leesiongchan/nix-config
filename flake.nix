{
  description = "My system configuration";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    catppuccin.url = "github:catppuccin/nix";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    hunk.url = "github:modem-dev/hunk";
    hunk.inputs.nixpkgs.follows = "nixpkgs";
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    agent-skills.url = "github:Kyure-A/agent-skills-nix";
    agent-skills.inputs.nixpkgs.follows = "nixpkgs";
    # Agent skill and plugin sources (see modules/home/ai.nix)
    addyosmani-agent-skills.url = "github:addyosmani/agent-skills";
    addyosmani-agent-skills.flake = false;
    agent-browser-skills.url = "github:vercel-labs/agent-browser";
    agent-browser-skills.flake = false;
    apollo-skills.url = "github:apollographql/skills";
    apollo-skills.flake = false;
    egm.url = "github:google/elephant-goldfish-model/v0.1.0";
    egm.flake = false;
    gamedev-agent-skills.url = "github:gamedev-skills/awesome-gamedev-agent-skills";
    gamedev-agent-skills.flake = false;
    likec4-skills.url = "github:likec4/likec4";
    likec4-skills.flake = false;
    penpot-ai-kit.url = "github:penpot/penpot-ai-kit";
    penpot-ai-kit.flake = false;
    supabase-agent-skills.url = "github:supabase/agent-skills";
    supabase-agent-skills.flake = false;
    skiptools-skills.url = "github:skiptools/skills";
    skiptools-skills.flake = false;
    superpowers.url = "github:obra/superpowers";
    superpowers.flake = false;
    svelte-ai-tools.url = "github:sveltejs/ai-tools";
    svelte-ai-tools.flake = false;
    vercel-agent-skills.url = "github:vercel-labs/agent-skills";
    vercel-agent-skills.flake = false;
    # @ref https://github.com/numtide/llm-agents.nix
    llm-agents.url = "github:numtide/llm-agents.nix";
    # nixpkgs' mcp-nixos is broken by the mcp 2.x bump (fastmcp-slim); upstream's flake carries its own fastmcp 4 stack.
    # No nixpkgs follows: its fastmcp4 extension infinitely recurses on current unstable (mcp-types derives from mcp).
    mcp-nixos.url = "github:utensils/mcp-nixos";
    omp.url = "github:can1357/oh-my-pi";
    sops-nix.url = "github:mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    # Darwin-specific inputs
    darwin.url = "github:lnl7/nix-darwin";
    darwin.inputs.nixpkgs.follows = "nixpkgs";
    homebrew-core.url = "github:homebrew/homebrew-core";
    homebrew-core.flake = false;
    homebrew-cask.url = "github:homebrew/homebrew-cask";
    homebrew-cask.flake = false;
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    # Keep brew compatible with the pinned core tap's bottle DSL.
    nix-homebrew.inputs.brew-src.follows = "brew-src";
    brew-src.url = "github:Homebrew/brew/7.0.18";
    brew-src.flake = false;
    # Homebrew Taps
    hewigovens-tap.url = "github:hewigovens/homebrew-tap";
    hewigovens-tap.flake = false;
    lightpanda-browser-tap.url = "github:lightpanda-io/homebrew-browser";
    lightpanda-browser-tap.flake = false;
    # spotifly-tap.url = "github:ralph/homebrew-spotifly";
    # spotifly-tap.flake = false;
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      mkSystem = import ./lib/mksystem.nix { inherit nixpkgs inputs; };
    in
    {
      darwinConfigurations.atlas = mkSystem "atlas" {
        system = "aarch64-darwin";
        user = "harvey";
        email = "harvey@snsoft.my";
      };
      darwinConfigurations.borisov = mkSystem "borisov" {
        system = "aarch64-darwin";
        user = "leesiongchan";
        email = "huger_outback.0s@icloud.com";
      };
      nixosConfigurations.oumuamua = mkSystem "oumuamua" {
        system = "x86_64-linux";
        user = "leesiongchan";
        email = "huger_outback.0s@icloud.com";
      };
    };
}
