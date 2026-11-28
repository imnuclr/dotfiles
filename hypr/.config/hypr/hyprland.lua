local home   = os.getenv("HOME")
local hypr   = home .. "/.config/hypr"
package.path = package.path .. ";" .. home .. "/.config/caelestia/?.lua"

-- Create a file if it doesn't exist, optionally with initial content
local function maybe_create(file, content)
    local f = io.open(file)

    if f then
        f:close()
        return
    end

    f = io.open(file, "w")
    if f then
        if content then f:write(content) end
        f:close()
    end
end

-- Copy src to dst, but only if dst doesn't already exist
local function maybe_copy(src, dst)
    local out = io.open(dst)
    if out then
        out:close()
        return
    end

    local input = io.open(src, "r")
    if not input then return end

    out = io.open(dst, "w")
    if out then
        out:write(input:read("*a"))
        out:close()
    end
    input:close()
end

-- Maybe set current colours to defaults
maybe_copy(hypr .. "/scheme/default.lua", hypr .. "/scheme/current.lua")

-- User variables
maybe_create(home .. "/.config/caelestia/hypr-vars.lua", "return {}\n")
local overrides = require("hypr-vars")
if type(overrides) == "table" then
    local vars = require("variables")
    for k, v in pairs(overrides) do
        vars[k] = v
    end
end

-- Default monitor conf
hl.monitor({
    output   = "eDP-1",
    mode     = "2880x1800@120",
    position = "520x1440",
    -- position = "auto"
    scale    = 1.2,
})

-- Second home monitor conf
hl.monitor({
	output = "desc:HKC OVERSEAS LIMITED 34E6UC 0000000000001",
	mode = "3440x1440@100Hz",
	position = "0x0",
	scale = 1,
})





-- Configs
require("hyprland.env")
require("hyprland.general")
require("hyprland.input")
require("hyprland.misc")
require("hyprland.animations")
require("hyprland.decoration")
require("hyprland.group")
require("hyprland.execs")
require("hyprland.rules")
require("hyprland.gestures")
require("hyprland.keybinds")

-- User configs
maybe_create(home .. "/.config/caelestia/hypr-user.lua")
require("hypr-user")
-- shellctl: now loaded per-shell by shellctl-binds.lua
-- dofile(os.getenv("HOME") .. "/.config/hypr/stratum-binds.lua")
-- shellctl: the active shell is started by shellctl-binds.lua
-- hl.on("hyprland.start", function() hl.exec_cmd("qs -c stratum") end)

-- shellctl: loads the active shell's keybinds, and starts that shell
dofile(os.getenv("HOME") .. "/.config/hypr/shellctl-binds.lua")

-- shellctl: lucid's installer appended requires for modules.lucid-look,
-- modules.glass, modules.settings and modules.startup here. Loaded from
-- hyprland.lua they applied to every session -- lucid's rounding, blur and
-- window settings landed on caelestia too, and after the loader above, so they
-- also overrode whichever shell's overlay had just been read. They are loaded
-- from ~/.config/hypr/lucid-binds.lua instead, which only runs while lucid owns
-- the session. A lucid reinstall will append them again; move them back.
