hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 14,
        border_size = 2,
        col = {
            active_border = "rgba(7dd4bfda)",
            inactive_border = "rgba(41545da0)",
        },
        resize_on_border = true,
    },
    decoration = {
        rounding = 12,
        shadow = { enabled = true, range = 18, render_power = 3, color = "rgba(080b10bb)" },
        blur = { enabled = true, size = 5, passes = 2 },
    },
    input = {
        follow_mouse = 0,
        touchpad = { natural_scroll = true, tap_to_click = true },
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.layer_rule({ match = { namespace = "^waybar$" }, blur = true, ignore_alpha = 0.15 })

hl.window_rule({
    name = "float-normal-windows",
    match = { class = ".+" },
    float = true,
    center = true,
})

local function launch(keys, command)
    hl.bind(keys, hl.dsp.exec_cmd(command))
end

launch("SUPER + SPACE", "fuzzel")
launch("SUPER + A", "macnix-apps")
launch("SUPER + W", "macnix-windows")
launch("SUPER + TAB", "macnix-windows")
launch("SUPER + COMMA", "macnix-settings")
launch("SUPER + E", "thunar")
launch("SUPER + RETURN", "alacritty")
launch("SUPER + SHIFT + 4", "macnix-screenshot")
launch("SUPER + CTRL + Q", "hyprlock")

hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + F", hl.dsp.window.fullscreen())
hl.bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

for i = 1, 9 do
    hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

local media = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), media)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), media)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), media)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), media)
