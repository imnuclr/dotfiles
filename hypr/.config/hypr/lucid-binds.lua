-- lucid keybinds, loaded only while lucid owns the session.
--
-- shellctl reads this from ~/.config/hypr/shellctl-binds.lua.
--
-- Like glyph, lucid's own Hyprland config was deliberately not installed: it
-- replaces hyprland.lua wholesale, and with it the shellctl loader that makes
-- switching shells possible at all. So the pieces lucid needs from Hyprland
-- are brought in here, where they apply only while lucid is the active shell.
--
-- Nothing is written out by hand. lucid's binds are data, not lua: ~60 entries
-- in ~/.config/lucid/keybinds.json, which its Settings -> Keybinds page edits,
-- read by lucid's own support/hypr/modules/binds.lua. This file delegates to
-- that module, so a bind changed in Settings -- or added by a lucid update --
-- needs no change here and is one `hyprctl reload` away.
--
-- Two things are adjusted around that delegation:
--
--   * every key is dropped before it is bound. Your config loads caelestia's
--     binds unconditionally (hyprland/keybinds.lua, required from
--     hyprland.lua), and Hyprland fires both binds when two share a key: the
--     dead caelestia globals would sit alongside lucid's, and a key both use
--     for a real action -- a terminal, closing a window -- would do it twice.
--
--   * `qs ipc call ...` becomes `qs -c lucid ipc call ...`. Upstream lucid IS
--     the default quickshell config, so a bare `qs` finds it. Here it is one
--     config among several, under ~/.config/quickshell/lucid, and a bare `qs`
--     finds nothing at all.

local home  = os.getenv("HOME")

-- through the symlink rather than the checkout, so this follows wherever
-- shellctl's lucid entry points
local LUCID = home .. "/.config/quickshell/lucid"
local HYPR  = LUCID .. "/support/hypr"

local function exists(path)
    local f = io.open(path)
    if not f then return false end
    f:close()
    return true
end

if not exists(HYPR .. "/modules/binds.lua") then
    io.stderr:write("lucid-binds: " .. HYPR .. "/modules/binds.lua is missing; no lucid binds loaded\n")
    return
end

-- Hyprland normalises bind keys inconsistently, so unbind the case variants
-- too -- the same approach Stratum's and glyph's overlays take.
local function drop(key)
    if type(hl.unbind) ~= "function" or type(key) ~= "string" then return end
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

-- Wrapping hl.bind rather than reading keybinds.json here is deliberate: the
-- file's entries expand (an "each": "workspace" entry becomes ten binds, with
-- {n} and {key} filled in), and lucid's module already knows how. Wrapping
-- means every key it actually binds is dropped first, whatever produced it.
local real_bind = hl.bind
local dsp       = hl.dsp
local real_exec = dsp and dsp.exec_cmd

pcall(function()
    hl.bind = function(keys, action, opts)
        drop(keys)
        return real_bind(keys, action, opts)
    end
    if real_exec then
        dsp.exec_cmd = function(cmd)
            if type(cmd) == "string" then
                cmd = cmd:gsub("^qs ", "qs -c lucid ")
            end
            return real_exec(cmd)
        end
    end
end)

-- binds.lua does require("modules.json") for the reader, and optionally
-- modules.specials; both live under lucid's support/hypr.
local saved_path = package.path
package.path = HYPR .. "/?.lua;" .. saved_path

-- The binds themselves, and the layer rules lucid's own surfaces need: the bar,
-- dock, OSD and launcher blur through ext-background-effect-v1, and the pointer
-- the desktop draws must not animate. Scoped to lucid's namespaces, so they
-- cost the other shells nothing -- this file is only read while lucid is up.
--
-- Not loaded, because they reach past lucid's own surfaces and you have
-- caelestia's equivalents: windowrules.lua, glass.lua, animations.lua,
-- decorations.lua, input.lua, gestures.lua, layout.lua. Add one by name here
-- if you want it while lucid is active.
local load_order = { "modules/binds.lua", "modules/layerrules.lua" }

local failed = {}
for _, rel in ipairs(load_order) do
    if exists(HYPR .. "/" .. rel) then
        local ok, err = pcall(dofile, HYPR .. "/" .. rel)
        if not ok then failed[#failed + 1] = rel .. ": " .. tostring(err) end
    else
        failed[#failed + 1] = rel .. ": missing"
    end
end

-- Put everything back, whatever happened above: nothing after this file should
-- inherit the wrappers or lucid's module path.
package.path = saved_path
package.loaded["modules.json"] = nil
package.loaded["modules.specials"] = nil
hl.bind = real_bind
if real_exec then dsp.exec_cmd = real_exec end

-- The modules lucid's installer appends to hyprland.lua when it installs its
-- "look": window rounding, blur and shadows (lucid-look, glass), the Hyprland
-- options its Settings writes (settings, from lucid-settings.lua) and its
-- startup entries (startup). It appends them unconditionally, where they apply
-- to caelestia and every other shell as well -- and after the shellctl loader,
-- so they also land on top of whichever overlay was just read. Required here
-- instead, they apply only while lucid owns the session.
--
-- Each sets a global its Settings page calls back into, such as
-- `hyprctl eval 'LucidSettings.apply(true)'`, so they have to be require'd
-- rather than dofile'd, and after package.path is back to normal so they
-- resolve to ~/.config/hypr/modules rather than lucid's copies of them.
for _, mod in ipairs({
    "modules.lucid-look", "modules.glass", "modules.settings", "modules.startup",
}) do
    local ok, err = pcall(require, mod)
    if not ok then failed[#failed + 1] = mod .. ": " .. tostring(err) end
end

for _, msg in ipairs(failed) do
    io.stderr:write("lucid-binds: " .. msg .. "\n")
end

-- What binds.lua managed to apply, and what it could not, goes to
-- $XDG_RUNTIME_DIR/lucid-keybinds-status.json -- which lucid's Settings reads.
