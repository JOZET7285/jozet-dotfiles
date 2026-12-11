package.path = package.path .. ";" .. os.getenv("HOME") .. "/.local/share/jzt/datos.lua"
local s = require("datos")

-- KEYBINDIGS --
mainMod = "SUPER" 

-- Lanzadores y sistema
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("sh -c 'monitor=$(hyprctl activeworkspace -j | jq -r .monitor); qs ipc call bluetoothPopup-$monitor toggle'"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("sh -c 'monitor=$(hyprctl activeworkspace -j | jq -r .monitor); qs ipc call appLauncherPopup-$monitor toggle'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(s.apps.file_manager.exec))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(s.apps.browser.exec))
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("sh -c 'monitor=$(hyprctl activeworkspace -j | jq -r .monitor); qs ipc call settingsPopup-$monitor toggle'"))
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd(s.apps.terminal.exec))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(s.apps.music_player.exec)) 
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("sh -c 'monitor=$(hyprctl activeworkspace -j | jq -r .monitor); qs ipc call networkPopup-$monitor toggle'"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("sh -c 'monitor=$(hyprctl activeworkspace -j | jq -r .monitor); qs ipc call todayPopup-$monitor toggle'"))
hl.bind(mainMod .. " + TAB", hl.dsp.exec_cmd("sh -c 'monitor=$(hyprctl activeworkspace -j | jq -r .monitor); qs ipc call workspacePopup-$monitor toggle'"))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("sh -c 'monitor=$(hyprctl activeworkspace -j | jq -r .monitor); qs ipc call clipboardPopup-$monitor toggle'"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("sh -c 'monitor=$(hyprctl activeworkspace -j | jq -r .monitor); qs ipc call wallpapersPopup-$monitor toggle'"))

-- Ventanas
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("quickshell-client --name quickshell --send toggle"))

hl.bind(mainMod .. " + left",  hl.dsp.window.move{ direction = "left" })
hl.bind(mainMod .. " + right", hl.dsp.window.move{ direction = "right" })
hl.bind(mainMod .. " + up",    hl.dsp.window.move{ direction = "up" })
hl.bind(mainMod .. " + down",  hl.dsp.window.move{ direction = "down" })

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })


-- Movimiento de foco
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Workspaces (Ciclo automático)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Workspaces especiales
hl.bind(mainMod .. " + ALT + M", hl.dsp.workspace.toggle_special("music"))
hl.bind(mainMod .. " + ALT + T", hl.dsp.workspace.toggle_special("terminal"))
hl.bind(mainMod .. " + ALT + S", hl.dsp.workspace.toggle_special("special"))
hl.bind(mainMod .. " + SHIFT + ALT + M", hl.dsp.window.move({ workspace = "special:music" }))
hl.bind(mainMod .. " + SHIFT + ALT + T", hl.dsp.window.move({ workspace = "special:terminal" }))
hl.bind(mainMod .. " + SHIFT + ALT + S", hl.dsp.window.move({ workspace = "special:special" }))

-- Gestos del touchpad: carrusel de workspaces especiales
local carrusel = os.getenv("HOME") .. "/.config/hypr/scripts/carrusel.sh"
hl.gesture({ fingers = 3, direction = "up", action = function() hl.exec_cmd(carrusel .. " up") end })
hl.gesture({ fingers = 3, direction = "left", action = function() hl.exec_cmd(carrusel .. " next") end })
hl.gesture({ fingers = 3, direction = "right", action = function() hl.exec_cmd(carrusel .. " prev") end })

-- Multimedia
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume +2 --max-volume 100"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume -2"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness +2"), { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness -2"), { repeating = true })

-- Atajos
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy"))
