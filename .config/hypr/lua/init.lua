hl.on("hyprland.start", function ()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("QML2_IMPORT_PATH="..os.getenv("HOME").."/jozet-dotfiles/backend/build quickshell")
    hl.exec_cmd("systemctl --user restart pipewire pipewire-pulse wireplumber")
    hl.exec_cmd("sleep 2 && nm-applet --indicator &")
    hl.exec_cmd("sleep 2 && swayosd-server --style " .. os.getenv("HOME") .. "/.config/swayosd/style.css &")
    hl.exec_cmd("sleep 3 && hypridle &")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("blueman-applet")
end)

package.path = package.path .. ";" .. os.getenv("HOME") .. "/.local/share/jzt/config/?.lua"

local ok, datos = pcall(require, "datos")
if not ok then
    datos = {
        gaps_in = 5,
        gaps_out = 15,
        border_radius = 8,
        border_size = 2,
        kb_layout = "latam",
        cursor_theme = "Bibata-Modern-Ice",
        cursor_size = 24,
        cursor_speed = 0.0,
    }
end
