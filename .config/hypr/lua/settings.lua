package.path = package.path .. ";" .. os.getenv("HOME") .. "/.local/share/jzt/config/?.lua"
local s = require("datos")

wallpapers = s.wallpapers

local speed = s.cursor_speed
if speed == nil or speed < -1.0 or speed > 1.0 then 
    speed = 0.0 
end

hl.env("XCURSOR_SIZE", tostring(s.cursor_size))
hl.env("HYPRCURSOR_SIZE", tostring(s.cursor_size))
if s.cursor_theme ~= nil and s.cursor_theme ~= "" then
  hl.env("XCURSOR_THEME", s.cursor_theme)
  hl.env("HYPRCURSOR_THEME", s.cursor_theme)
end

hl.curve("bouncy_spring", {
    type = "spring",
    mass = 0.7,
    stiffness = 110,
    dampening = 14,
})

hl.curve("bezier_curve", {
    type = "bezier",
    points = { { 0.18, 0.95 }, { 0.22, 1.05 } } 
})

hl.animation({
    leaf = "global",
    enabled = true,
    speed = 6,
    spring = "bouncy_spring"
})

hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 4,
    bezier = "bezier_curve",
    style = "slide"
})

hl.config({
  input = {
    kb_layout = s.kb_layout,
    sensitivity = speed,
    touchpad = {
      natural_scroll = true
    },
  },

  general = {
    gaps_in = s.gaps_in,
    gaps_out = s.gaps_out,
    border_size = s.border_size,
    ["col.active_border"] = s.active_border,
    ["col.inactive_border"] = s.inactive_border,
  },

  decoration = {
    rounding = s.border_radius,
    blur = {
      special = true,
      enabled = true,
      size = 6,
      passes = 3,
      new_optimizations = true,
      xray = true,
    },
  },

  gestures = {
        workspace_swipe_distance = 900,
        workspace_swipe_min_speed_to_force = 80,
        workspace_swipe_invert = false,
    },
})