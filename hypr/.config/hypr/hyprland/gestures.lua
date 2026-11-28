local vars = require("variables")
local fn = require("utils.functions")

hl.config({
	gestures = {
		workspace_swipe_distance = 700,
		workspace_swipe_cancel_ratio = 0.15,
		workspace_swipe_min_speed_to_force = 5,
		workspace_swipe_direction_lock = true,
		workspace_swipe_direction_lock_threshold = 10,
		workspace_swipe_create_new = true,
		workspace_swipe_use_r = true,
	},
})

hl.gesture({ fingers = vars.workspaceSwipeFingers, direction = "horizontal", action = "workspace" })
-- The 3-finger up/down special workspace gestures follow the "Special workspaces" setting in the
-- shell, so they are functions that check it on every swipe (up is a plain toggle rather than the
-- built-in drag-along "special" action, which can't be made conditional)
hl.gesture({
	fingers = vars.gestureFingers,
	direction = "up",
	action = fn.if_special_workspaces(function()
		hl.dispatch(hl.dsp.workspace.toggle_special("special"))
	end),
})
hl.gesture({
	fingers = vars.gestureFingers,
	direction = "down",
	action = fn.if_special_workspaces(fn.toggle("specialws")),
})
hl.gesture({
	fingers = vars.gestureFingersMore,
	direction = "down",
	-- A swipe down with the shell's overview open closes it; only otherwise does it lock
	action = function()
		hl.exec_cmd(
			"sh -c 'qs -c caelestia ipc call overview closeIfOpen | grep -q true || qs -c caelestia ipc call lock lock'"
		)
	end,
})

-- Custom gestures added from the shell's Keybinds settings page: arbitrary swipes bound to a
-- command, the gesture equivalent of keybinds.lua's own customBinds loop
for _, custom in ipairs(vars.customGestures or {}) do
	local fingers = tonumber(custom.fingers)
	if
		fingers
		and type(custom.direction) == "string"
		and custom.direction ~= ""
		and type(custom.command) == "string"
		and custom.command ~= ""
	then
		hl.gesture({
			fingers = fingers,
			direction = custom.direction,
			action = function()
				hl.exec_cmd(custom.command)
			end,
		})
	end
end
