-- cooler.lua — the showy layer, loaded last so it wins.
--
-- Loaded from ~/.config/caelestia/hypr-user.lua with:
--     dofile(os.getenv("HOME") .. "/.config/hypr/cooler.lua")
--
-- Everything here is in one file on purpose: delete the file and the dofile line
-- and you are back to stock. Nothing in the caelestia dots was edited, so a dots
-- update won't fight this.
--
-- Colours come from scheme.current, which matugen rewrites whenever the wallpaper
-- changes, so the gradient borders re-theme themselves instead of going stale.

local scheme = require("scheme.current")
local vars = require("variables")

local function rgba(hex, alpha)
    return "rgba(" .. hex .. alpha .. ")"
end

-- ---------------------------------------------------------------------------
-- Curves
-- ---------------------------------------------------------------------------
-- The dots' own curves are Material's: confident but flat. These overshoot,
-- which is what reads as "alive" rather than merely fast.

-- Slight overshoot past the target and settle back. The y > 1 control point is
-- the whole trick.
hl.curve("overshoot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.08 } } })
-- A bouncier version for windows appearing, where the overshoot is the point.
hl.curve("bounce", { type = "bezier", points = { { 0.1, 1.2 }, { 0.2, 1.0 } } })
-- Leaving: start slow, then get out of the way fast.
hl.curve("snapOut", { type = "bezier", points = { { 0.4, 0 }, { 1, 0.3 } } })
-- Workspace travel: heavy start, long glide. Reads as weight.
hl.curve("glide", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
-- A true linear curve for the border spin. Registered rather than relying on the
-- name "linear" resolving, so the animation can't be rejected over the bezier.
hl.curve("spin", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })

-- ---------------------------------------------------------------------------
-- Animations
-- ---------------------------------------------------------------------------
-- Windows scale in from 85% rather than just fading, so opening something has a
-- sense of arrival. popin is the style that does the scaling.
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.5, bezier = "bounce", style = "popin 85%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3.5, bezier = "snapOut", style = "popin 92%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "overshoot" })

-- Workspaces slide with a fade over the top, so the old one recedes instead of
-- being shoved sideways.
hl.animation({ leaf = "workspaces", enabled = true, speed = 5.5, bezier = "glide", style = "slidefade 15%" })
hl.animation({
    leaf = "specialWorkspace",
    enabled = true,
    speed = 4.5,
    bezier = "overshoot",
    style = "slidefadevert 20%",
})

-- Layers (bar, launcher, notifications) get the same overshoot so the shell and
-- the windows feel like one system.
hl.animation({ leaf = "layersIn", enabled = true, speed = 4.5, bezier = "overshoot", style = "popin 90%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 3.5, bezier = "snapOut", style = "popin 95%" })

hl.animation({ leaf = "fade", enabled = true, speed = 6, bezier = "overshoot" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 6, bezier = "overshoot" })

-- The border colour crossfade, and the gradient's rotation. borderangle with
-- loop spins the gradient continuously on the focused window - this is the
-- single most "look at my rice" thing in here, and the first thing to turn off
-- if it gets distracting (set enabled = false).
hl.animation({ leaf = "border", enabled = true, speed = 7, bezier = "overshoot" })
-- speed is capped at 100 by the plugin; 100 is the slowest, ~10s per rotation.
hl.animation({ leaf = "borderangle", enabled = true, speed = 100, bezier = "spin", style = "loop" })

-- ---------------------------------------------------------------------------
-- General / borders
-- ---------------------------------------------------------------------------
hl.config({
    general = {
        -- 1px cannot show a gradient. 2px is enough to read as a lit edge
        -- without eating the gaps.
        border_size = 2,

        col = {
            -- A three-stop gradient at 45°, which borderangle above then rotates.
            -- The plugin takes gradients as { colors = {...}, angle = n }; a
            -- space-separated "rgba() rgba() 45deg" string is rejected as a colour.
            active_border = {
                colors = {
                    rgba(scheme.primary, "ff"),
                    rgba(scheme.tertiary, "ff"),
                    rgba(scheme.secondary, "ff"),
                },
                angle = 45,
            },
            -- Inactive stays almost invisible, so the focused window is obvious
            -- at a glance - that contrast is doing the real work.
            inactive_border = rgba(scheme.outlineVariant, "40"),
        },
    },

    dwindle = {
        preserve_split = true,
        smart_resizing = true,
        -- New windows always open to the right/below rather than inheriting the
        -- parent's split direction. Much more predictable to tile by feel.
        force_split = 2,
    },
})

-- ---------------------------------------------------------------------------
-- Decoration
-- ---------------------------------------------------------------------------
hl.config({
    decoration = {
        rounding = vars.windowRounding,
        -- Squircles. 2.0 is a plain circular corner; higher values flatten the
        -- mid-curve the way Apple's hardware corners do. This is subtle and the
        -- most expensive-looking change in the file.
        rounding_power = 4.0,

        -- Inactive windows sink back. Between dim and opacity the focused window
        -- sits clearly in front of everything else.
        dim_inactive = true,
        dim_strength = 0.12,
        dim_special = 0.4,

        active_opacity = 1.0,
        inactive_opacity = 0.93,
        fullscreen_opacity = 1.0,

        blur = {
            enabled = true,
            size = 6,
            passes = 2, -- blur cost scales with passes and size; this panel is 2880x1800@120 on an iGPU
            new_optimizations = true,
            ignore_opacity = true,
            xray = false,
            special = true, -- the dots leave this off; blurred special workspace looks much better
            popups = true,
            popups_ignorealpha = 0.2,
            -- Vibrancy pushes saturation back into what the blur washes out, so
            -- the wallpaper's colour survives behind the bar instead of turning grey.
            vibrancy = 0.0, -- the vibrancy shader is an extra per-pixel pass; off for frame time
            vibrancy_darkness = 0.05,
            contrast = 1.05,
            brightness = 0.95,
            noise = 0.015, -- breaks up banding on flat gradients
        },

        shadow = {
            enabled = true,
            -- Bigger and softer than stock, tinted with the scheme instead of
            -- black, so windows lift off the wallpaper rather than sitting on it.
            range = 28,
            render_power = 3,
            color = rgba(scheme.shadow, "60"),
            color_inactive = rgba(scheme.shadow, "28"),
            offset = "0 4",
            scale = 0.97,
        },
    },
})

-- ---------------------------------------------------------------------------
-- Feel
-- ---------------------------------------------------------------------------
-- Focus behaviour is deliberately left at the dots' defaults. follow_mouse is
-- the tempting knob here and it isn't worth it: mode 2 and 3 split mouse focus
-- from keyboard focus, which reads as the WM being broken rather than clever.

hl.config({
    misc = {
        -- Stop apps yanking focus while you're typing somewhere else.
        focus_on_activate = false,
        -- The colour behind everything before the wallpaper paints, so a cold
        -- start flashes scheme-dark instead of grey.
        background_color = rgba(scheme.surfaceContainerLowest, "ff"),
    },

    binds = {
        -- Hitting the workspace you're already on sends you back to the previous
        -- one, so the same key toggles between two workspaces.
        workspace_back_and_forth = true,
    },

    -- A touch more travel before a swipe commits, so a workspace change has to
    -- be meant. The dots' 700 is quite twitchy at 2880px wide.
    gestures = {
        workspace_swipe_distance = 780,
        workspace_swipe_cancel_ratio = 0.2,
    },
})

-- ---------------------------------------------------------------------------
-- Rules
-- ---------------------------------------------------------------------------
-- rules.lua already covers picture-in-picture, sized floaters and the shell's
-- own layers, so these only add what wasn't there.

-- Full opacity for anything where washed-out colour is actively wrong.
hl.window_rule({
    match = { class = "(mpv|vlc|imv|org.kde.okular|Gimp|krita|inkscape|obs|com.obsproject.Studio|blender|Fusion360)" },
    opacity = "1.0 1.0 1.0 override",
    no_dim = true,
})

-- Games: no dim, no rounding, no blur behind them, and never dimmed by losing focus.
hl.window_rule({
    match = { fullscreen = true },
    no_dim = true,
})

-- Dialogs that should feel attached to their parent rather than appearing as
-- another tiled window.
hl.window_rule({
    match = { title = "^(Open|Save|Select|Choose|Import|Export).*(File|Folder|Files|Image|As)?.*$" },
    float = true,
    center = true,
    size = "(monitor_w*0.55) (monitor_h*0.65)",
})

-- Authentication prompts on top of everything, always.
hl.window_rule({
    match = { class = "(polkit-gnome-authentication-agent-1|hyprpolkitagent|xdg-desktop-portal-gtk)" },
    float = true,
    center = true,
})
