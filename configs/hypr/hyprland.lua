-- ~/.config/hypr/hyprland.lua
-- Hyprland 0.55 ke atas memakai format Lua (diuji pada 0.57.2).
-- Setelah mengedit, jalankan: hyprctl configerrors   (kosong = aman)

local mainMod  = "SUPER"
local terminal = "kitty"
local menu     = "rofi -show drun"
local scripts  = "$HOME/.config/hypr/scripts"
local cfg      = "$HOME/.config"

---------------------------------------------------------------
-- MONITOR (cek nama layar dengan: hyprctl monitors all)
---------------------------------------------------------------
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "1" })

-- Contoh: hanya memakai monitor eksternal (ganti nama sesuai hasil perintah di atas)
-- hl.monitor({ output = "eDP-1", disabled = true })
-- hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "0x0", scale = "1" })

---------------------------------------------------------------
-- ENVIRONMENT
---------------------------------------------------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("LIBVA_DRIVER_NAME", "iHD")            -- akselerasi video Intel; hapus jika bukan GPU Intel
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

---------------------------------------------------------------
-- AUTOSTART (hanya berjalan saat Hyprland DIMULAI, bukan saat reload)
---------------------------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")                      -- bar tersembunyi (start_hidden), toggle Super + M
    hl.exec_cmd("mako")                        -- notifikasi
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("hypridle")                    -- kunci layar otomatis
    hl.exec_cmd(scripts .. "/wallpaper.sh init")   -- butuh paket awww; beri komentar jika tidak dipakai
    hl.exec_cmd("kitty --class btop-monitor --title btop -e btop")
end)

---------------------------------------------------------------
-- TAMPILAN
---------------------------------------------------------------
hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 6,
        border_size = 2,
        col = {
            active_border   = "rgba(b4befeff)",   -- Catppuccin lavender
            inactive_border = "rgba(45475aaa)",   -- Catppuccin surface1
        },
        resize_on_border = true,
        layout = "dwindle",
    },
    decoration = {
        rounding = 0,
        shadow = { enabled = false },
        blur   = { enabled = false },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    misc = {
        force_default_wallpaper = 0,       -- wallpaper dikelola awww
        disable_hyprland_logo = true,
        background_color = 0xff1e1e2e,
    },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        touchpad = { natural_scroll = true, tap_to_click = true },
    },
})

-- Animasi cepat: speed bersatuan desidetik (2 = 0,2 detik)
hl.curve("snap", { type = "bezier", points = { {0.25, 1}, {0.5, 1} } })
hl.animation({ leaf = "global",     enabled = true, speed = 2, bezier = "snap" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 2, bezier = "snap", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "snap", style = "popin 90%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "snap", style = "fade" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2, bezier = "snap" })
hl.animation({ leaf = "border",     enabled = true, speed = 2, bezier = "snap" })

---------------------------------------------------------------
-- ATURAN JENDELA
---------------------------------------------------------------
-- btop senyap di workspace 9, layar penuh
hl.window_rule({
    name = "btop-ws9",
    match = { class = "^btop-monitor$" },
    workspace = "9 silent",
    fullscreen = true,
})
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

---------------------------------------------------------------
-- PINTASAN
-- Setiap menambah pintasan, tambahkan juga ke ~/.config/hypr/pintasan.txt
---------------------------------------------------------------
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("pkill rofi || " .. menu))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))      -- tampil/sembunyi Waybar
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.exit()'"))
-- hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("zeditor"))                 -- opsional: editor Zed

-- Daftar pintasan (Super + H)
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd("pkill rofi || rofi -dmenu -i -no-custom -p Pintasan -input " .. cfg .. "/hypr/pintasan.txt -theme " .. cfg .. "/rofi/help.rasi"))

-- Wallpaper (butuh awww dan skrip wallpaper.sh)
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(scripts .. "/wallpaper.sh pick"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(scripts .. "/wallpaper.sh transition"))
hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd(scripts .. "/wallpaper.sh random"))
hl.bind(mainMod .. " + ALT + W", hl.dsp.exec_cmd(scripts .. "/wallpaper.sh login-transition"))

-- Fokus
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Workspace 1-9 (Super + 9 = layar btop)
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Mouse: geser dan ubah ukuran jendela
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Tombol multimedia
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })

-- Screenshot area ke clipboard
hl.bind("Print", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
