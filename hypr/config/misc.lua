hl.config({
    dwindle = {
        preserve_split = true,
    },
    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
    misc = {
        background_color = "rgba(000000ff)",
        col = {
            splash = CACHYLGREEN,
        },
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        middle_click_paste = false,
        enable_swallow = true,
        force_default_wallpaper = 0,
        swallow_regex = "(kitty|ghostty|[Kk]onsole|Alacritty|gnome-terminal|xfce[0-9]?-terminal)",
        vrr = 3,
    },
    render = {
        direct_scanout = 2,
    },
    xwayland = {
        force_zero_scaling = true
    },
})
