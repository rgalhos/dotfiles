---------------------------------------------------------------
--begin Window Rules

hl.layer_rule({
    match = { namespace = "^(rofi|zunder)$" },
    blur = true,
    --xray = true,
    no_screen_share = true
})

hl.layer_rule({
    match = { namespace = "^(swaync-control-center|swaync-notification-window)$" },
    no_screen_share = true
})

hl.layer_rule({
    match = { namespace = "^(waybar|swayosd|swaync-control-center|swaync-notification-window|quickshell|sekaipop-.*)$" },
    blur = true,
    blur_popups = true,
    ignore_alpha = 0,
})

hl.window_rule({ match = { class = "^.*$", xwayland = false }, center = true })
hl.window_rule({ match = { class = "^.*$" }, persistent_size = true })

hl.window_rule({ match = { class = "^vlc$" }, float = true })

hl.window_rule({ match = { class = "^kitty$" }, float = true })

hl.window_rule({
    match = { class = "^org\\.gnome\\.SystemMonitor$" },
    float = true,
    size = { 1165, 870 },
})

hl.window_rule({
    match = { class = "^org\\.gnome\\.Nautilus$" },
    float = true,
    size = { 1310, 960 },
    opacity = "0.92",
    xray = true,
})

hl.window_rule({
    match = { class = "^org\\.gnome\\.FileRoller$" },
    float = true,
    size = { 1165, 870 },
})

hl.window_rule({
    match = { class = "^org\\.pulseaudio\\.pavucontrol$" },
    float = true,
    size = { 750, 900 },
})

hl.window_rule({
    match = { class = "^org\\.kde\\.bluedevilwizard$" },
    float = true,
    size = { 450, 500 },
})

hl.window_rule({
    match = { class = "^org\\.kde\\.kdeconnect\\.app$" },
    float = true,
    size = { 900, 800 },
})

hl.window_rule({
    match = { class = "^blueman.*$" },
    float = true,
    size = { 530, 550 },
})

hl.window_rule({
    match = { title = "^Picture[- ]in[- ]Picture$" },
    float = true,
    pin = true,
    no_initial_focus = true,
    border_size = 0,
    no_blur = true,
    move = { "monitor_w-window_w", "monitor_h-window_h" },
})

hl.window_rule({
    match = { title = "^(.*[Gg]oogle [Aa]cc.*|.*[Cc]ontas? [Dd]o [Gg]oogle.*)$" },
    border_color = "rgb(f38ba8) rgb(f38ba8)",
    no_screen_share = true,
})

hl.window_rule({
    match = { class = "^virt-manager$" },
    float = true,
    size = { rcAppW, rcAppH },
})

hl.window_rule({
    match = { class = "^org\\.nomacs\\.ImageLounge$" },
    float = true,
    size = { sqAppW, sqAppW },
})

hl.window_rule({
    match = { class = "^[Xx]dg-desktop-portal-gtk$" },
    float = true,
    size = { rcAppW, rcAppH },
    no_shadow = true,
    no_blur = true,
    border_size = 0,
})

hl.window_rule({
    match = { class = "^FFPWA-01KJYX9FQT62HTN1VWBRW8P81H$" },
    workspace = "special:1whatsapp silent",
    border_color = "rgb(25d366)",
    float = true,
    no_screen_share = true,
    size = { appW, appH },
})

hl.window_rule({
    match = { class = "^vesktop$" },
    workspace = "special:2discord silent",
    border_color = "rgb(5865f2)",
    float = true,
    size = { appW, appH },
})

hl.window_rule({
    match = { class = "^[Ss]potify$" },
    workspace = "special:3spotify silent",
    border_color = "rgb(1db954)",
    float = true,
    size = { appW, appH },
})

hl.window_rule({
    match = { class = "^looking-glass-client$" },
    workspace = "5 silent",
    idle_inhibit = "always",
    fullscreen = true,
})

hl.window_rule({
    match = { class = "^hyprland-share-picker$" },
    center = true,
    size = { 700, 350 },
    no_screen_share = true,
})

--end Window Rules
---------------------------------------------------------------

---------------------------------------------------------------
--begin Rules for steam games

hl.window_rule({ match = { xdg_tag = "^proton-game$" }, content = "game" })
hl.window_rule({ match = { class = "^steam_app_.*$" }, content = "game" })
hl.window_rule({ match = { title = "^[Ss]team_app_.*$" }, content = "game" })
hl.window_rule({ match = { class = "^gamescope$" }, content = "game" })
hl.window_rule({ match = { class = "^tf_linux64$" }, content = "game" })
hl.window_rule({ match = { class = "^cs2$" }, content = "game" })

hl.window_rule({
    match = { class = "^(steam_app_.*|gamescope|tf_linux64|cs2)$" },
    workspace = gameWorkspace .. " silent",
    suppress_event = "maximize",
    idle_inhibit = "focus",
    immediate = true,
})

hl.window_rule({
    match = { xdg_tag = "^proton-game$" },
    workspace = gameWorkspace .. " silent",
    suppress_event = "maximize",
    idle_inhibit = "focus",
    immediate = true,
})

hl.window_rule({ match = { class = "^steam$" }, float = true, border_color = "rgb(66c0f4)" })
hl.window_rule({ match = { class = "^steam$", title = "^([Ss]team)$" }, size = { appW, appH }, workspace = "8 silent" })
hl.window_rule({ match = { class = "^steam$", title = "^Sign in to Steam$" }, workspace = "8 silent" })
hl.window_rule({ match = { class = "^steam$", title = "^Launching.+$" }, workspace = "8 silent" })
hl.window_rule({ match = { class = "^steam$", title = "^Special Offers.+$" }, workspace = "8 silent" })
hl.window_rule({ match = { class = "^steam$", title = "^Friends List$" }, workspace = "8 silent" })
hl.window_rule({ match = { class = "^$", title = "^Steam$" }, workspace = "8 silent" })

hl.window_rule({
    match = { class = "^steam$", title = "^notificationtoasts*$" },
    pin = true,
    no_screen_share = true,
    no_initial_focus = true,
})


--end Rules for steam games
---------------------------------------------------------------

---------------------------------------------------------------
--begin Rules for workspaces

local workspace_programs = {
    ["special:2discord"] = { "command -v vesktop && pgrep vesktop || sh vesktop" },
    ["special:3spotify"] = { "pgrep spotify || spotify --enable-features=UseOzonePlatform --ozone-platform=wayland" },
}

hl.on("workspace.created", function(ws)
    local program = workspace_programs[ws.name]
    if program == nil then return end

    local cmd = table.unpack(program)
    local rules = {
        workspace = ws.name .. " silent"
    }

    hl.exec_cmd(cmd, rules)
end)

--end Rules for workspaces
---------------------------------------------------------------
