-- Pull in the wezterm API
local wezterm = require 'wezterm'

-- This will hold the configuration.
local config = wezterm.config_builder()

-- Pick one: "matrix" | "bluered" | "glass" | "green_bluered"
local STYLE = "green_bluered"

config.launch_menu = {
  { label = "PowerShell", args = { "powershell.exe", "-NoLogo" } },
  { label = "PowerShell 7", args = { "pwsh.exe", "-NoLogo" } },
  { label = "Command Prompt", args = { "cmd.exe" } },
}

config.default_prog = { "powershell.exe", "-NoLogo" }

-- ============================================================
-- HELPERS
-- ============================================================
-- Recursively merges `over` into a copy of `base`. Used so each style
-- only declares what differs from the shared palette.
local function merge(base, over)
  local out = {}
  for k, v in pairs(base) do
    if type(v) == "table" then out[k] = merge(v, {}) else out[k] = v end
  end
  for k, v in pairs(over or {}) do
    if type(v) == "table" and type(out[k]) == "table" then
      out[k] = merge(out[k], v)
    elseif type(v) == "table" then
      out[k] = merge({}, v)
    else
      out[k] = v
    end
  end
  return out
end

-- ============================================================
-- SHARED BASE COLORS (green / red / white / black / blue palette)
-- Command output (ansi/brights), cursor, selection and tab bar.
-- Each style below overrides only the pieces it needs to.
-- ============================================================
local base_colors = {
  foreground = "#e6f2e6",
  background = "#0a0e0a",
  cursor_bg = "#39ff88",
  cursor_fg = "#0a0e0a",
  cursor_border = "#39ff88",
  selection_bg = "#1e3a5f",
  selection_fg = "#ffffff",

  ansi = {
    "#0a0e0a", -- black
    "#ff4d4d", -- red
    "#39ff88", -- green
    "#f1fa8c", -- yellow (kept muted, used sparingly)
    "#3b82f6", -- blue
    "#a855f7", -- magenta (subtle accent)
    "#22d3ee", -- cyan
    "#f5f5f5", -- white
  },
  brights = {
    "#4a4a4a", -- bright black
    "#ff7a7a", -- bright red
    "#6dffb0", -- bright green
    "#f9f871", -- bright yellow
    "#60a5fa", -- bright blue
    "#c084fc", -- bright magenta
    "#67e8f9", -- bright cyan
    "#ffffff", -- bright white
  },

  tab_bar = {
    background = "#0a0e0a",
    active_tab = {
      bg_color = "#111a11",
      fg_color = "#39ff88",
      intensity = "Bold",
    },
    inactive_tab = {
      bg_color = "#0a0e0a",
      fg_color = "#5c6b5c",
    },
    inactive_tab_hover = {
      bg_color = "#1e3a5f",
      fg_color = "#3b82f6",
    },
    new_tab = {
      bg_color = "#0a0e0a",
      fg_color = "#ff4d4d",
    },
    new_tab_hover = {
      bg_color = "#1e3a5f",
      fg_color = "#ff7a7a",
    },
  },
}

-- ============================================================
-- STYLE 1: "matrix" — black-to-green diagonal gradient,
-- red cursor accent, high transparency, terminal-hacker vibe
-- ============================================================
local matrix = {
  gradient = {
    colors = { "#000000", "#031a0d", "#04240f", "#000000" },
    orientation = { Linear = { angle = -45.0 } },
    interpolation = "Linear",
    blend = "Rgb",
    noise = 0,
  },
  opacity = 0.85,
  colors = {
    foreground = "#d8f5de",
    background = "#000000",
    cursor_bg = "#ff4d4d",        -- red cursor accent
    cursor_fg = "#000000",
    cursor_border = "#ff4d4d",
    selection_bg = "#0f3d22",
    ansi = { [1] = "#000000", [3] = "#00ff66" },
    brights = { [3] = "#7dffb0" },
    tab_bar = {
      background = "#000000",
      active_tab = { bg_color = "#04240f", fg_color = "#00ff66" },
      inactive_tab = { bg_color = "#000000", fg_color = "#3f5f49" },
      inactive_tab_hover = { bg_color = "#0f3d22", fg_color = "#7dffb0" },
      new_tab = { bg_color = "#000000", fg_color = "#ff4d4d" },
    },
  },
  frame = { active = "#000000", inactive = "#000000" },
}

-- ============================================================
-- STYLE 2: "bluered" — blue-to-black-to-red radial gradient,
-- white text pops against it, more "cyberpunk dashboard"
-- ============================================================
local bluered = {
  gradient = {
    colors = { "#2a0d0d", "#000000", "#0a111a" },
    orientation = { Radial = { radius = 1.2, cx = 0.2, cy = 0.1 } },
    interpolation = "CatmullRom",
    blend = "Rgb",
    noise = 0,
  },
  opacity = 0.82,
  colors = {
    foreground = "#f2f6ff",       -- white text pops
    background = "#050810",
    cursor_bg = "#60a5fa",
    cursor_border = "#60a5fa",
    cursor_fg = "#050810",
    selection_bg = "#3a1620",
    ansi = { [1] = "#050810", [2] = "#ff5c6c", [3] = "#4ade80", [5] = "#4f8cff" },
    brights = { [2] = "#ff8a94", [3] = "#86efac", [5] = "#7db0ff" },
    tab_bar = {
      background = "#050810",
      active_tab = { bg_color = "#1a0d12", fg_color = "#60a5fa" },
      inactive_tab = { bg_color = "#050810", fg_color = "#6b6478" },
      inactive_tab_hover = { bg_color = "#3a1620", fg_color = "#ff7a7a" },
      new_tab = { bg_color = "#050810", fg_color = "#ff5c6c" },
    },
  },
  frame = { active = "#050810", inactive = "#050810" },
}

-- ============================================================
-- STYLE 3: "glass" — subtle near-black gradient with heavy
-- transparency + blur, colors mostly come from text/UI, not bg
-- ============================================================
local glass = {
  gradient = {
    colors = { "#050505", "#0a1512", "#050505" },
    orientation = { Linear = { angle = 30.0 } },
    interpolation = "Linear",
    blend = "Rgb",
    noise = 0,
  },
  opacity = 0.68, -- most transparent / "glass" look
  colors = {
    foreground = "#eaf3f0",
    background = "#050505",
    cursor_bg = "#5eead4",
    cursor_border = "#5eead4",
    cursor_fg = "#050505",
    selection_bg = "#173a35",
    ansi = { [1] = "#050505", [3] = "#4ade80", [7] = "#5eead4" },
    brights = { [3] = "#86efac", [7] = "#99f6e4" },
    tab_bar = {
      background = "#050505",
      active_tab = { bg_color = "#0f1f1b", fg_color = "#5eead4" },
      inactive_tab = { bg_color = "#050505", fg_color = "#5a6662" },
      inactive_tab_hover = { bg_color = "#173a35", fg_color = "#99f6e4" },
      new_tab = { bg_color = "#050505", fg_color = "#ff7a7a" },
    },
  },
  frame = { active = "#050505", inactive = "#050505" },
}

-- ============================================================
-- STYLE 4: "green_bluered" — green-to-black-to-blue/red radial
-- Command colors and UI share the same three accents as the
-- gradient: green (focus/active), blue (hover/selection),
-- red (errors/new-tab).
-- ============================================================
local green_bluered = {
  gradient = {
    colors = { "#16503d", "#000000", "#152336" },
    orientation = { Radial = { radius = 1.2, cx = 0.2, cy = 0.1 } },
    interpolation = "CatmullRom",
    blend = "Rgb",
    noise = 0,
  },
  opacity = 0.80,
  colors = {
    foreground = "#e6f2e6",
    background = "#050a07",
    cursor_bg = "#39ff88",
    cursor_border = "#39ff88",
    cursor_fg = "#050a07",
    selection_bg = "#1e3a5f",     -- blue end of the gradient
    selection_fg = "#ffffff",
    ansi = {
      [1] = "#050a07",
      [2] = "#ff4d4d",            -- red end of the palette
      [3] = "#39ff88",            -- green start of the gradient
      [5] = "#3b82f6",            -- blue end of the gradient
    },
    brights = {
      [2] = "#ff7a7a",
      [3] = "#6dffb0",
      [5] = "#60a5fa",
    },
    tab_bar = {
      background = "#07140c",     -- sits between green and black
      active_tab = { bg_color = "#14381f", fg_color = "#39ff88", intensity = "Bold" },
      inactive_tab = { bg_color = "#07140c", fg_color = "#5f8a6f" },
      inactive_tab_hover = { bg_color = "#1e3a5f", fg_color = "#60a5fa" },
      new_tab = { bg_color = "#07140c", fg_color = "#ff4d4d" },
      new_tab_hover = { bg_color = "#3a1620", fg_color = "#ff7a7a" },
    },
  },
  frame = { active = "#07140c", inactive = "#050a07" },
}

local styles = {
  matrix = matrix,
  bluered = bluered,
  glass = glass,
  green_bluered = green_bluered,
}

-- Fall back to green_bluered if STYLE is mistyped
local style = styles[STYLE] or green_bluered

-- ============================================================
-- Apply the chosen style (gradient + opacity + colors + UI frame)
-- ============================================================

-- For example, changing the initial geometry for new windows:
config.initial_cols = 120
config.initial_rows = 28

config.colors = merge(base_colors, style.colors)
config.window_background_gradient = style.gradient
config.window_background_opacity = style.opacity
config.text_background_opacity = 1.0

-- Fancy tab bar / title bar colors follow the style as well
config.window_frame = {
  active_titlebar_bg = style.frame.active,
  inactive_titlebar_bg = style.frame.inactive,
  font = wezterm.font_with_fallback {
    "Agave Nerd Font",
    "AnnotationM NF",
    "AnnotationM Nerd Font Mono",
  },
  font_size = 11.0,
}

-- ============================================================
-- FONT & UI - Modern dev look
-- ============================================================
config.font = wezterm.font_with_fallback {
  "Agave Nerd Font",
  "AnnotationM NF",
  "AnnotationM Nerd Font Mono",
}
config.font_size = 13.0
config.line_height = 1.1

config.window_decorations = "RESIZE"
config.window_padding = {
  left = 14,
  right = 14,
  top = 10,
  bottom = 10,
}
config.enable_tab_bar = true
config.use_fancy_tab_bar = true
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = false


-- Cursor
config.default_cursor_style = "SteadyBar"
config.cursor_blink_rate = 500

-- Scrollback / misc QoL
config.scrollback_lines = 5000
config.audible_bell = "Disabled"

-- ============================================================
-- Key bindings
-- ============================================================
config.keys = {
  -- PASTE — Ctrl+V and right-click paste from the clipboard.
  -- (Ctrl+Shift+V keeps working via WezTerm's defaults.)
  {
    key = "v",
    mods = "CTRL",
    action = wezterm.action.PasteFrom "Clipboard",
  },
  -- Split pane vertically (side-by-side)
  {
    key = 'd',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' },
  },
  -- Split pane horizontally (top-and-bottom)
  {
    key = 'e',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' },
  },
  -- Close the current active pane
  {
    key = 'x',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.CloseCurrentPane { confirm = true },
  },
  -- Move focus between panes using ALT + Arrow Keys
  {
    key = 'LeftArrow',
    mods = 'ALT',
    action = wezterm.action.ActivatePaneDirection 'Left',
  },
  {
    key = 'RightArrow',
    mods = 'ALT',
    action = wezterm.action.ActivatePaneDirection 'Right',
  },
  {
    key = 'UpArrow',
    mods = 'ALT',
    action = wezterm.action.ActivatePaneDirection 'Up',
  },
  {
    key = 'DownArrow',
    mods = 'ALT',
    action = wezterm.action.ActivatePaneDirection 'Down',
  },
}

config.mouse_bindings = {
  {
    event = { Down = { streak = 1, button = "Right" } },
    mods = "NONE",
    action = wezterm.action.PasteFrom "Clipboard",
  },
}


-- Finally, return the configuration to wezterm:
return config