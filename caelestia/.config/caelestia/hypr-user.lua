hl.config({
	input = {
		accel_profile = "flat",
		sensitivity = 0.5,
		--force_no_accel = true,
	},
})

--[[ monitors = {
	{ name = "DP-1", resolution = "1280x1024@60", position = "0x0", scale = "1" },
	{ name = "DP-2", resolution = "1920x1080@144", position = "1280x0", scale = "1" },
	{ name = "HDMI-A-1", resolution = "1920x1080@75", position = "3200x0", scale = "1" },
} ]]

hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty --directory ~"))
hl.bind("SUPER + CTRL + S", hl.dsp.exec_cmd("bash ~/.local/bin/ssh-menu.sh"))
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("bash ~/.local/bin/power-menu.sh"))
hl.bind("SUPER + T", hl.dsp.exec_cmd("bash ~/.local/bin/todo-list.sh"))

-- (Set the same combo in Discord Settings -> Keybinds -> Toggle Mute.)
hl.bind("CTRL + SHIFT + M", hl.dsp.send_shortcut({ mods = "CTRL,SHIFT", key = "M", window = "class:^(vesktop)$" }))

hl.dsp.exec_cmd("killall -e xdg-desktop-portal-hyprland")
hl.dsp.exec_cmd("killall -e xdg-desktop-portal-wlr")
hl.dsp.exec_cmd("killall -e xdg-desktop-portal-gtk")
hl.dsp.exec_cmd("killall -e xdg-desktop-portal")
hl.dsp.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
hl.dsp.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
hl.dsp.exec_cmd("/usr/lib/xdg-desktop-portal-hyprland &")
hl.dsp.exec_cmd("sleep 1")
hl.dsp.exec_cmd("/usr/lib/xdg-desktop-portal &")


-- The showy layer; see ~/.config/hypr/cooler.lua. Delete both to revert.
dofile(os.getenv("HOME") .. "/.config/hypr/cooler.lua")


-- >>> caelestia window settings
hl.config({
    decoration = {
        inactive_opacity = 0.92,
    },
})
-- <<< caelestia window settings

-- >>> caelestia input settings
hl.config({
    input = {
        sensitivity = 1,
        touchpad = {
            natural_scroll = true,
        },
    },
})
-- <<< caelestia input settings

-- snap-ask: screenshot region -> AI -> clipboard
hl.bind("SUPER + SHIFT + A", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/snap-ask"))
