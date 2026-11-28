-- glyph keybinds, loaded only while glyph owns the session.
--
-- shellctl reads this from ~/.config/hypr/shellctl-binds.lua.
--
-- Unlike caelestia, glyph is NOT installed: it runs out of the checkout at
-- ~/.config/quickshell/glyph, and glyph's own Hyprland config was deliberately
-- not installed over yours (it would have replaced hypr, kitty, fish, gtk and
-- the SDDM theme wholesale). So the binds glyph needs live here instead.
--
-- glyph registers its globals under the "shell" appid -- shell:launcher,
-- shell:quick and so on -- while your config binds caelestia:* unconditionally
-- from hyprland/keybinds.lua. Those caelestia globals are simply dead while
-- glyph is up, so every key glyph wants is dropped first and rebound here.

local locked    = { locked = true }
local repeating = { locked = true, repeating = true }
local release   = { release = true }

-- Hyprland normalises bind keys inconsistently, so unbind the case variants
-- too -- the same approach Stratum's own overlay takes.
local function drop(key)
    if type(hl.unbind) ~= "function" then return end
    local seen = {}
    for _, k in ipairs({
        key, key:upper(), key:lower(),
        key:sub(1, 1):upper() .. key:sub(2):lower(),
    }) do
        if not seen[k] then
            seen[k] = true
            pcall(hl.unbind, k)
        end
    end
end

local function rebind(key, action, flags)
    drop(key)
    hl.bind(key, action, flags)
end

local function global(name)
    return hl.dsp.global("shell:" .. name)
end

-- Launcher: a tap of Super opens it on release. Without the interrupts every
-- Super+<key> would open it too, so each one fires launcherInterrupt without
-- consuming the event (Hyprland's bindin catchall has been broken since 0.55).
rebind("SUPER + SUPER_L", global("launcher"), release)
-- After a Super+<key> the release bind above never fires and the interrupt
-- sticks, so pressing Super alone re-arms it.
hl.bind("SUPER_L", global("launcherArm"), { ignore_mods = true, non_consuming = true })
for _, key in ipairs({
    -- secondary modifiers: cover every Super+Mod+key combo
    "Control_L", "Control_R", "Shift_L", "Shift_R", "Alt_L", "Alt_R",
    -- workspaces
    "0", "1", "2", "3", "4", "5", "6", "7", "8", "9",
    -- the Super+<key> binds
    "Q", "W", "E", "R", "T", "A", "D", "F", "G", "K", "L", "C", "V", "M", "N", "P",
    "Z", "X", "U", "S", "H", "I", "space", "Escape",
    "Comma", "Period", "Minus", "Equal", "Backslash",
    "left", "right", "up", "down",
    "Page_Up", "Page_Down", "F12",
    "mouse:272", "mouse:273", "mouse:274", "mouse:275", "mouse:276", "mouse:277",
    "mouse_up", "mouse_down",
}) do
    -- non_consuming, so your own Super+<key> binds still fire as well.
    hl.bind("SUPER + " .. key, global("launcherInterrupt"), { non_consuming = true })
end

-- Panels
rebind("SUPER + space", global("altar"))      -- deck: the dashboard from the bottom edge
rebind("SUPER + A", global("quick"))          -- quick settings
rebind("SUPER + N", global("ward"))           -- quick settings (was caelestia:sidebar)
rebind("SUPER + I", global("settings"))       -- prefs
rebind("SUPER + SHIFT + W", global("wall"))   -- wallpapers
rebind("SUPER + Escape", global("power"))     -- power menu
rebind("CTRL + ALT + Delete", global("power"))
rebind("SUPER + V", global("clip"))           -- clipboard (was caelestia clipboard via fuzzel)
rebind("SUPER + Period", global("charms"))    -- emoji, kaomoji, symbols (was caelestia emoji)

-- Screenshots: glyph's own capture UI, with an editor and recording.
rebind("Print", global("shot"))
rebind("SUPER + SHIFT + S", global("shot"))

-- Lock is its own process, so it survives the shell dying. Guarded the way
-- glyph's `rice lock` guards it, so a second press does not stack another one.
local lock = hl.dsp.exec_cmd(
    "pgrep -f '^qs .*/lock[.]qml' >/dev/null || qs -p \"$HOME/.config/quickshell/glyph/lock.qml\""
)
rebind("SUPER + L", lock)
rebind("SUPER + CTRL + L", lock, locked) -- lock crashed while locked: bring it back

-- Brightness: the shell sets it (services/Backlight), so the OSD moves at once
-- and brightnessctl catches up.
rebind("XF86MonBrightnessUp", global("briUp"), repeating)
rebind("XF86MonBrightnessDown", global("briDown"), repeating)

-- Audio and media: glyph has no globals for these -- it drives wpctl and
-- playerctl directly and its edge OSD picks the change up from PipeWire. Your
-- config points them at caelestia:* globals, which are dead here, so without
-- these the volume keys would do nothing at all under glyph.
local vars = require("variables")
local step = vars.volumeStep or 5
local max  = (vars.volumeMax or 100) / 100

rebind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(
    "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l " .. max ..
    " @DEFAULT_AUDIO_SINK@ " .. step .. "%+"), repeating)
rebind("XF86AudioLowerVolume", hl.dsp.exec_cmd(
    "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ " ..
    step .. "%-"), repeating)
rebind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), locked)
rebind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), locked)

rebind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), locked)
rebind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), locked)
rebind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), locked)
rebind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), locked)
rebind("XF86AudioStop", hl.dsp.exec_cmd("playerctl stop"), locked)

-- Left unbound on purpose:
--   shell:pact  (VPN / Clash Verge panel) -- glyph wants SUPER+P, which is your
--               kbPinWindow. Bind it here on a free key if you want the panel.
--   shell:game  (game mode) -- glyph ships no default key for it.
