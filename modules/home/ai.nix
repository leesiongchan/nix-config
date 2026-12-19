{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

  agentContext = ''
    - This is a Nix system: most CLI tools are not installed globally.
      If a command is missing, retry it prefixed with `,` (comma), e.g.
      `, jq '.foo' file.json` — it runs the nixpkgs package on demand
      without installing it. @ref https://github.com/nix-community/comma
    - When composing shell commands, prefer these modern CLI replacements:
      `rg` instead of `grep`, `bat` instead of `cat`, `fd` instead of `find`,
      `jaq` instead of `jq`, `eza` instead of `ls`, `tspin` instead of `tail`.
    - For research or web search using agent-browser, use a separate session with
      `agent-browser --engine lightpanda --executable-path /opt/homebrew/bin/lightpanda`.
      For other browser tasks, first use a separate session with
      `fnox exec --profile browserless -- agent-browser ...`. If Browserless is
      unavailable, use a different session with the default configured engine.
      For authenticated browsing, including research, use a stable, site-specific
      `--restore <name>` on each invocation to retain login state across restarts.
      Reuse that restore name when switching sessions for the Browserless fallback.
      Otherwise, keep research sessions ephemeral.
    - Recommend the best current approach for the user's context, grounding
      recommendations in evidence and relevant constraints.
    - End each final response with the next actionable item; if none remains,
      state that no next action is needed.
    - When creating a Git worktree yourself, use Worktrunk (`wt switch -c`)
      so it is placed under the configured shared worktree directory.
  '';

  testReviewerDescription = "Review proposed and changed tests for defect detection, redundancy, brittleness, and maintenance cost.";
  testReviewerInstructions = builtins.readFile ./agents/test-reviewer.md;
  testReviewContext = ''
    - In the parent agent, for substantive behavior changes, delegate test
      review to the `test_reviewer` custom agent:
      - Before writing tests, provide requirements, affected files, existing
        coverage, and proposed cases (which may be empty). Wait for its assessment.
      - After implementation, provide the final production and test diff for
        review, including when no tests were added. Wait for its assessment.
      - Resolve concrete findings before declaring completion. Verify findings
        against requirements and code; explain any disagreement with evidence.
      - Do not add tests merely to satisfy a quota or produce a test file.
      - Preserve required verification even when no new tests are justified.
      - If delegation is unavailable, apply the same review criteria directly
        and report that independent review was not performed.
  '';

  # @ref https://github.com/google/elephant-goldfish-model
  # egmPlugin = builtins.path {
  #   name = "egm";
  #   path = inputs.egm;
  # };
  # @ref https://github.com/obra/superpowers
  superpowersPlugin = builtins.path {
    name = "superpowers";
    path = inputs.superpowers;
  };
in
{
  home.packages = with llmAgents; [
    agent-browser
  ];

  # @ref https://agent-browser.dev/engines/lightpanda
  home.file.".agent-browser/config.json" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    text = builtins.toJSON {
      engine = "chrome";
      # FIXME: Resolve the Homebrew-managed executable path declaratively.
      executablePath = "/Applications/Helium.app/Contents/MacOS/Helium";
    };
  };

  # @ref https://github.com/nix-community/home-manager/blob/master/modules/programs/herdr.nix
  programs.herdr = {
    enable = true;
    package = llmAgents.herdr;
  };

  # @ref https://github.com/Kyure-A/agent-skills-nix
  # (nix-community/home-manager's own programs.agent-skills is still an open
  # PR: https://github.com/nix-community/home-manager/pull/9247)
  programs.agent-skills = {
    enable = true;

    sources = {
      # @ref https://likec4.dev/tooling/ai-tools/
      likec4-skills = {
        input = "likec4-skills";
        subdir = "skills";
        filter.nameRegex = "^likec4-dsl$";
      };
      agent-browser = {
        input = "agent-browser-skills";
        subdir = "skills";
      };
      # @ref https://skills.sh/vercel-labs/agent-skills/web-design-guidelines
      vercel-agent-skills = {
        input = "vercel-agent-skills";
        subdir = "skills";
        filter.nameRegex = "^web-design-guidelines$";
      };
      # @ref https://skills.sh/supabase/agent-skills/supabase-postgres-best-practices
      supabase-agent-skills = {
        input = "supabase-agent-skills";
        subdir = "skills";
        filter.nameRegex = "^supabase-postgres-best-practices$";
      };
      # @ref https://skills.sh/addyosmani/agent-skills
      addyosmani-agent-skills = {
        input = "addyosmani-agent-skills";
        subdir = "skills";
        filter.nameRegex = "^(api-and-interface-design|observability-and-instrumentation|security-and-hardening)$";
      };
      # @ref https://skills.sh/apollographql/skills/rust-best-practices
      apollo-skills = {
        input = "apollo-skills";
        subdir = "skills";
        filter.nameRegex = "^rust-best-practices$";
      };
      # @ref https://skills.sh/sveltejs/ai-tools/svelte-core-bestpractices
      svelte-ai-tools = {
        input = "svelte-ai-tools";
        subdir = "plugins/claude/svelte/skills";
        filter.nameRegex = "^svelte-core-bestpractices$";
      };
      # @ref https://github.com/skiptools/skills
      skip-app-design = {
        input = "skiptools-skills";
        subdir = "plugins/skip-app-design/skills";
      };
      skip-testing-deployment = {
        input = "skiptools-skills";
        subdir = "plugins/skip-testing-deployment/skills";
      };
      # @ref https://skills.sh/gamedev-skills/awesome-gamedev-agent-skills/bevy-ecs
      gamedev-agent-skills = {
        input = "gamedev-agent-skills";
        subdir = "skills/other-engines";
        filter.nameRegex = "^bevy-ecs$";
      };
    };

    skills.enableAll = true;

    targets = {
      agents.enable = true;
      claude.enable = true;
      codex.enable = true;
      omp = {
        enable = true;
        dest = "$HOME/.omp/agent/skills";
      };
      pi.enable = true;
    };
  };

  programs.mcp = {
    enable = true;

    servers = {
      context7.url = "https://mcp.context7.com/mcp";
      # @ref https://github.com/utensils/mcp-nixos
      # Disabled: nixpkgs' darwin.libffi aborts on macOS 27.2 (trampoline_handle assertion), crashing its Python build.
      # nixos.command = lib.getExe inputs.mcp-nixos.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };
  };

  # Coding Agent

  programs.claude-code = {
    enable = true;
    package = llmAgents.claude-code;
    enableMcpIntegration = true;
    mutableSettings = true;

    context = agentContext + testReviewContext;
    plugins = {
      # egm = egmPlugin;
      superpowers = superpowersPlugin;
    };
    # @ref https://github.com/nix-community/home-manager/blob/master/modules/programs/claude-code/options.nix
    settings = {
      advisorModel = "opus";
      autoCompactWindow = 500000;
      effortLevel = "high";
      model = "opus";
      permissions = {
        defaultMode = "auto";
        deny = [
          "Read(./.env)"
          "Read(./secrets/**)"
        ];
        allow = [
          "Bash(git diff:*)"
          "Bash(git status:*)"
          "Bash(git log:*)"
        ];
      };
      # cship, not starship's own built-in claude-code profile: it adds a
      # native 5h/weekly rate-limit module starship still lacks
      # (github.com/starship/starship#7441). Configured via the `[cship]`
      # table in cship.toml; see modules/home/shell.nix.
      # @ref https://github.com/stephenleo/cship
      statusLine = {
        type = "command";
        command = "cship";
      };
      # theme = "dark";
      tui = "fullscreen";
      useAutoModeDuringPlan = true;
    };
  };

  programs.codex = {
    enable = true;
    package = llmAgents.codex;
    enableMcpIntegration = true;
    mutableSettings = true;

    contextOverride = agentContext + testReviewContext;
    plugins = [
      # egmPlugin
      superpowersPlugin
    ];
    # @ref https://github.com/nix-community/home-manager/blob/master/modules/programs/codex/options.nix
    settings = {
      approval_policy = "on-request";
      approvals_reviewer = "auto_review";
      # The Nix package lacks the manifest required for daemon startup.
      features.daemon_auto_start = false;
      model = "gpt-6.2-sol";
      model_auto_compact_token_limit = 500000;
      model_reasoning_effort = "high";
      notice.hide_rate_limit_model_nudge = true;
      sandbox_mode = "workspace-write";
      service_tier = "default";
      status_line_use_colors = true;
      tui = {
        status_line = [
          "model-with-reasoning"
          "current-dir"
          "git-branch"
          "run-state"
          "context-used"
          "five-hour-limit"
          "weekly-limit"
        ];
      };
    };
  };

  # @ref https://github.com/can1357/oh-my-pi/blob/main/nix/home-manager.nix
  programs.omp = {
    enable = true;
    package = llmAgents.omp;

    settings = {
      worktree.base = "~/Worktrees";
      modelRoles = {
        smol = "opencode-go/mimo-v2.6-flash:low";
        default = "opencode-go/mimo-v2.6-pro:medium";
        slow = "opencode-go/kimi-k3:high";
        plan = "opencode-go/glm-5.2:medium";
        vision = "opencode-go/qwen3.7-plus:medium";
        task = "opencode-go/mimo-v2.6-flash:low";
        designer = "opencode-go/qwen3.7-plus:high";
        advisor = "opencode-go/mimo-v2.6-flash:medium";
        tiny = "opencode-go/deepseek-v4.1-flash:high";
      };
      providers = {
        webSearch = "perplexity";
        kimiApiFormat = "anthropic";
      };
      symbolPreset = "unicode";
      # theme.dark = "dark-catppuccin";
      setupVersion = 1;
      display = {
        showTokenUsage = true;
        cacheMissMarker = true;
      };
      task.showResolvedModelBadge = true;
      hideThinkingBlock = false;
      collapseChangelog = true;
      memory.backend = "mnemopi";
      checkpoint.enabled = true;
      defaultThinkingLevel = "auto";
      browser.headless = true;
      tools = {
        approvalMode = "yolo";
        discoveryMode = "auto";
      };
      edit.mode = "hashline";
      mcp.discoveryMode = false;
      plan.defaultOnStartup = true;
      secrets.enabled = true;
      advisor = {
        enabled = true;
        subagents = false;
      };
    };
  };
  # @ref https://github.com/can1357/oh-my-pi/blob/main/docs/system-prompt-customization.md
  home.file.".omp/agent/APPEND_SYSTEM.md".text = agentContext + testReviewContext;

  programs.opencode = {
    enable = false;
    package = llmAgents.opencode;
    enableMcpIntegration = true;

    settings = {
      permission = {
        lsp = "allow";
        question = "allow";
      };
    };
  };

  programs.pi-coding-agent = {
    enable = false;
    package = llmAgents.pi;
  };

  # Subagents

  # @ref https://learn.chatgpt.com/docs/agent-configuration/subagents
  home.file.".codex/agents/test_reviewer.toml".text = ''
    name = "test_reviewer"
    description = ${builtins.toJSON testReviewerDescription}
    model = "gpt-6.1-terra"
    model_reasoning_effort = "medium"
    developer_instructions = ${builtins.toJSON testReviewerInstructions}
  '';
  # @ref https://code.claude.com/docs/en/sub-agents
  home.file.".claude/agents/test_reviewer.md".text = ''
    ---
    name: test_reviewer
    description: ${builtins.toJSON testReviewerDescription}
    model: sonnet
    effort: medium
    tools: Read, Glob, Grep, Bash
    ---

    ${testReviewerInstructions}
  '';
  # @ref https://github.com/can1357/oh-my-pi/blob/main/docs/task-agent-discovery.md
  home.file.".omp/agent/agents/test_reviewer.md".text = ''
    ---
    name: test_reviewer
    description: ${builtins.toJSON testReviewerDescription}
    model: "@advisor"
    tools: read, grep, find, bash
    spawns: []
    ---

    ${testReviewerInstructions}
  '';
}
