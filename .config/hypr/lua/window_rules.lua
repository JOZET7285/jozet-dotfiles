package.path = package.path .. ";" .. os.getenv("HOME") .. "/.local/share/jzt/datos.lua"
local s = require("datos")

hl.window_rule({
    name = "general",
    match = { class = "negative:^quickshell$" },
    border_size = s.border_size,
    rounding = s.border_radius,
    animation = "popin",
})

hl.layer_rule({
    match = "lockscreen",
    blur = true,
    ignore_alpha = 0.1,
})

-- ───────── Spotify ─────────

hl.window_rule({
    name = "spotify_transparence",
    match = { class = "(?i)^spotify$" },
    opacity = "0.85 0.80"
})

hl.window_rule({
    name = "spotify_rule",
    match = { class = "(?i)^spotify$" },
    float = true,
    size = {"(monitor_w*0.75)", "(monitor_h*0.65)"},
    center = true
})

-- ───────── Browser ─────────

hl.window_rule({
    name = "browser_transparence",
    match = { class = "(?i)^" .. s.apps.browser.wm_class .. "$" },
    opacity = "0.9 0.85"
})



-- ───────── File Manager ─────────

hl.window_rule({
    name = "file_manager_transparence",
    match = { class = "(?i)^".. s.apps.file_manager.wm_class .. "$"},
    opacity = "0.9 0.85"
})

hl.window_rule({
    name = "file_manager_rule",
    match = { class = "(?i)^".. s.apps.file_manager.wm_class .. "$"},
    float = true,
    size = {"(monitor_w * 0.75)", "(monitor_h*0.65)"},
    center = true
})

-- ───────── Firefox ─────────

hl.window_rule({
    name = "firefox_transparence",
    match = { class = "(?i)^firefox$" },
    opacity = "0.9 0.85"
})