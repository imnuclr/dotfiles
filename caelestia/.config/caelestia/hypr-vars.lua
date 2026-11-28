return {
	windowOpacity = 0.97,
	customBinds = {
		{ combo = "SUPER + CTRL + I", command = "firefox --new-window https://instagram.com/" },
		{ combo = "XF86Tools", command = "bash /etc/xdg/quickshell/caelestia/assets/ocr.sh" },
		{ combo = "SHIFT + XF86Tools", command = "bash /etc/xdg/quickshell/caelestia/assets/ocr.sh" },
		{ combo = "CTRL + XF86Tools", command = "bash /etc/xdg/quickshell/caelestia/assets/lens.sh" },
		{ combo = "CTRL + SHIFT + XF86Tools", command = "bash /etc/xdg/quickshell/caelestia/assets/lens.sh" },
	},
	-- Apps
	browser = "firefox",
	editor = "code",
	fileExplorer = "dolphin",
	terminal = "foot --directory ~",
	-- Touchpad
	workspaceSwipeFingers = 3,
	-- Misc
	volumeStep = 5,
	------------------
	---- KEYBINDS ----
	------------------
	-- Workspaces
	kbMoveWinToWs = "SUPER + SHIFT",
	-- Window Action
	kbToggleWindowFloating = "SUPER + SHIFT + F",
	-- Apps
	kbTerminal = "SUPER + RETURN",
	-- Misc
	kbShowSidebar = "SUPER + SHIFT + K",
	kbTodoWs = "SUPER + R",
	kbWindowFullscreen = { "SUPER + F", "F11" },
	keybinds = {
	{"SUPER","RETURN","exec","kitty"},
	{"SUPER","B","exec","firefox"},
	{"SUPER","D","exec","vesktop"}}
}