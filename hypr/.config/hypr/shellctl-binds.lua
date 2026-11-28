-- shellctl — loads the keybinds of whichever shell owns the session, and starts it.
--
-- Written by `shellctl binds setup`; your edits here are lost on the next run.
-- Put per-shell binds in the overlay files instead:
--
--     stratum    ~/.config/hypr/stratum-binds.lua    (Stratum's Settings -> Keybinds writes this)
--     caelestia  ~/.config/hypr/caelestia-binds.lua  (hand-written; caelestia's own binds already
--                                                     come from hyprland/keybinds.lua)
--
-- Loaded from your Hyprland config with:
--     dofile(os.getenv("HOME") .. "/.config/hypr/shellctl-binds.lua")
--
-- Only the active shell's overlay is read. Reading both is what broke Super: an
-- overlay unbinds a key before claiming it, so the file read last won the key and
-- aimed it at a global ("stratum:launcher") that the running shell never answers.

local home = os.getenv("HOME")
local config = os.getenv("XDG_CONFIG_HOME") or (home .. "/.config")

local function first_line(path)
    local f = io.open(path)
    if not f then return nil end
    local line = f:read("*l")
    f:close()
    if type(line) ~= "string" then return nil end
    line = line:gsub("%s+", "")
    return line ~= "" and line or nil
end

local function exists(path)
    local f = io.open(path)
    if not f then return false end
    f:close()
    return true
end

-- Launch commands, kept in step with shellctl's own shell table.
local launch = {
    ["stratum"] = "qs -c stratum",
    ["caelestia"] = "caelestia shell",
    ["luca-caelestia"] = "qs -c luca-caelestia",
    ["glyph"] = "qs -c glyph",
    ["lucid"] = "lucid-shell",
}

-- Aliases, so a name like cykler-caelestia in active-shell still resolves.
local aliases = {
    ["cykler"] = "caelestia",
    ["cykler-caelestia"] = "caelestia",
    ["luca"] = "luca-caelestia",
    ["luca-saggese"] = "luca-caelestia",
    ["glyph-rice"] = "glyph",
    ["nothing"] = "glyph",
}

-- A trial (`shellctl try`) points active-shell at the shell being tried, because
-- that is what decides whose keybinds load below. The marker it leaves names the
-- shell to come back to and the Hyprland instance the trial began in.
--
-- A marker from a different instance means that session ended while the trial
-- was still running -- logout, reboot or a crash -- so the trial is abandoned
-- here and the session comes up on the shell it was before. That is what keeps a
-- trial from quietly becoming your shell. `hyprctl reload` re-runs this file
-- inside the same instance, where the signature still matches, so a reload
-- during a trial keeps it.
local function read_kv(path)
    local f = io.open(path)
    if not f then return nil end
    local t = {}
    for line in f:lines() do
        local k, v = line:match("^(%w+)=(.*)$")
        if k then t[k] = v end
    end
    f:close()
    return t
end

local state_file = config .. "/stratum/active-shell"
local trial_file = config .. "/shellctl/trial"
local trial = read_kv(trial_file)
if trial and trial.session ~= (os.getenv("HYPRLAND_INSTANCE_SIGNATURE") or "") then
    if trial.restore and trial.restore ~= "" then
        local f = io.open(state_file, "w")
        if f then
            f:write(trial.restore .. "\n")
            f:close()
        end
    end
    os.remove(trial_file)
end

local active = first_line(state_file) or "stratum"
active = aliases[active] or active
if not launch[active] then active = "stratum" end

local overlay = config .. "/hypr/" .. active .. "-binds.lua"
if exists(overlay) then
    local ok, err = pcall(dofile, overlay)
    if not ok then
        io.stderr:write("shellctl: " .. active .. " keybinds failed to load: " .. tostring(err) .. "\n")
    end
end

-- Once per session, not on every config reload: shellctl starts the shell itself
-- when you switch, and a reload re-reads this file.
hl.on("hyprland.start", function()
    hl.exec_cmd(launch[active])
end)
