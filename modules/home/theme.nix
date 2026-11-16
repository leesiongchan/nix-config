{ ... }:

let
  codingFont = "DM Mono";
  terminalFont = "IBM Plex Mono";
  uiFont = "DeepMind Sans";
in
{
  catppuccin.autoEnable = true;
  catppuccin.enable = true;
  # tsx IPC pipes fail in Nix sandbox; disable extension, set theme manually below
  catppuccin.vscodium.profiles.default.enable = false;

  programs.ghostty.settings = {
    font-family = terminalFont;
  };

  programs.vscodium.profiles.default.userSettings = {
    "editor.fontFamily" = codingFont;
    "editor.fontSize" = 14;
    "terminal.integrated.fontFamily" = terminalFont;
    "terminal.integrated.fontSize" = 14;
    "workbench.colorTheme" = "Catppuccin Mocha";
  };

  programs.zed-editor.userSettings = {
    agent_buffer_font_size = 14;
    buffer_font_family = codingFont;
    terminal.font_family = terminalFont;
    ui_font_family = uiFont;
  };

  # Sublime Text
  xdg.configFile."sublime-text/Packages/Nix Managed/Preferences.sublime-settings".text =
    builtins.toJSON
      {
        color_scheme = "Catppuccin Mocha.sublime-color-scheme";
        file_icon_theme = "Catppuccin Mocha.sublime-file-icons";
        font_face = codingFont;
        font_size = 14;
        line_padding_bottom = 2;
        line_padding_top = 2;
        theme = "Adaptive.sublime-theme";
      };
}
