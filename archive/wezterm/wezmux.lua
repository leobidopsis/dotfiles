local wezterm = require 'wezterm'
local config = wezterm.config_builder()
local act = wezterm.action

-- ── Terminal styling (kept from dotfiles) ──────────────────────────────
config.font = wezterm.font('JetBrains Mono')
config.font_size = 12
config.color_scheme = 'Catppuccin Mocha'

config.window_background_opacity = 0.9
config.macos_window_background_blur = 20

-- Native macOS title bar (traffic lights): paint it solid with the color
-- scheme background. Without the last flag it shows the translucent window
-- (and the desktop) through it because of window_background_opacity above.
config.window_decorations = 'TITLE | RESIZE | MACOS_USE_BACKGROUND_COLOR_AS_TITLEBAR_COLOR'

-- macOS colors the title text from the *system* appearance (black in Light
-- mode), not from the bar color, so it is unreadable on the dark bar.
-- Wezmux can't force a dark title bar from config, so blank the title text;
-- the sidebar already shows which workspace/pane is active.
wezterm.on('format-window-title', function()
  return ''
end)

config.hide_tab_bar_if_only_one_tab = true

-- ── Wezmux sidebar ─────────────────────────────────────────────────────
pcall(function()
  config.sidebar = {
    width = '600px',
    colors = {
      bg = '#515161',
      accent = '#5091ff',
    },
  }
end)

-- Sidebar surfaces notifications, so suppress native toasts from the focused pane
config.notification_handling = 'SuppressFromFocusedPane'

-- Dim inactive panes
config.inactive_pane_hsb = {
  saturation = 0.5,
  brightness = 0.5,
}

config.keys = {
  -- ── Pane splitting + navigation (Super key) ──────────────────────────
  { key = 'd', mods = 'SUPER',       action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = 'd', mods = 'SUPER|SHIFT', action = act.SplitVertical   { domain = 'CurrentPaneDomain' } },
  { key = '[', mods = 'SUPER',       action = act.ActivatePaneDirection 'Prev' },
  { key = ']', mods = 'SUPER',       action = act.ActivatePaneDirection 'Next' },

  -- ── Mac-native basics ────────────────────────────────────────────────
  { key = 't', mods = 'SUPER', action = act.SpawnTab 'CurrentPaneDomain' },
  { key = 'w', mods = 'SUPER', action = act.CloseCurrentPane { confirm = true } },
  { key = 'f', mods = 'SUPER', action = act.Search 'CurrentSelectionOrEmptyString' },
  { key = '+', mods = 'SUPER', action = act.IncreaseFontSize },
  { key = '-', mods = 'SUPER', action = act.DecreaseFontSize },
  { key = '0', mods = 'SUPER', action = act.ResetFontSize },

  -- ── Tabs ─────────────────────────────────────────────────────────────
  { key = 'LeftArrow',  mods = 'SUPER|SHIFT', action = act.ActivateTabRelative(-1) },
  { key = 'RightArrow', mods = 'SUPER|SHIFT', action = act.ActivateTabRelative(1) },
  { key = '1', mods = 'SUPER', action = act.ActivateTab(0) },
  { key = '2', mods = 'SUPER', action = act.ActivateTab(1) },
  { key = '3', mods = 'SUPER', action = act.ActivateTab(2) },
  { key = '4', mods = 'SUPER', action = act.ActivateTab(3) },
  { key = '5', mods = 'SUPER', action = act.ActivateTab(4) },
  { key = '6', mods = 'SUPER', action = act.ActivateTab(5) },
  { key = '7', mods = 'SUPER', action = act.ActivateTab(6) },
  { key = '8', mods = 'SUPER', action = act.ActivateTab(7) },
  { key = '9', mods = 'SUPER', action = act.ActivateTab(8) },

  -- ── Workspaces ───────────────────────────────────────────────────────
  -- Cycle prev/next
  { key = 'UpArrow',   mods = 'SUPER|SHIFT', action = act.SwitchWorkspaceRelative(-1) },
  { key = 'DownArrow', mods = 'SUPER|SHIFT', action = act.SwitchWorkspaceRelative(1) },
  -- Jump by index + fuzzy launcher. phys:N targets the physical digit-row key
  -- so AZERTY (digits behind Shift) doesn't break. SwitchToWorkspace
  -- auto-creates the workspace if it doesn't exist yet.
  { key = 'phys:1', mods = 'OPT|SHIFT', action = act.SwitchToWorkspace { name = '1' } },
  { key = 'phys:2', mods = 'OPT|SHIFT', action = act.SwitchToWorkspace { name = '2' } },
  { key = 'phys:3', mods = 'OPT|SHIFT', action = act.SwitchToWorkspace { name = '3' } },
  { key = 'phys:4', mods = 'OPT|SHIFT', action = act.SwitchToWorkspace { name = '4' } },
  { key = 'phys:5', mods = 'OPT|SHIFT', action = act.SwitchToWorkspace { name = '5' } },
  { key = 'phys:6', mods = 'OPT|SHIFT', action = act.SwitchToWorkspace { name = '6' } },
  { key = 'phys:7', mods = 'OPT|SHIFT', action = act.SwitchToWorkspace { name = '7' } },
  { key = 'phys:8', mods = 'OPT|SHIFT', action = act.SwitchToWorkspace { name = '8' } },
  { key = 'phys:9', mods = 'OPT|SHIFT', action = act.SwitchToWorkspace { name = '9' } },
  { key = 'phys:0', mods = 'OPT|SHIFT', action = act.ShowLauncherArgs { flags = 'FUZZY|WORKSPACES' } },

  -- ── AZERTY characters (kept from dotfiles) ───────────────────────────
  { key = 'l', mods = 'ALT|SHIFT', action = act.SendString('|') },
  { key = 'n', mods = 'ALT',       action = act.SendString('~') },
  { key = '/', mods = 'ALT|SHIFT', action = act.SendString('\\') },

  -- Reload config (handy when editing this file)
  { key = 'r', mods = 'SUPER|SHIFT', action = act.ReloadConfiguration },
}

-- Cmd+click to open links (works inside TUIs like vim/lazygit too, since a
-- modifier-click bypasses mouse reporting)
config.mouse_bindings = {
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'SUPER',
    action = act.OpenLinkAtMouseCursor,
  },
}

return config
