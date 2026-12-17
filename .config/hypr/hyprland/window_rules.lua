-- =============================================================================
-- Window Rules — Hyprland 0.55+ (Lua format)
-- Use hyprctl clients to check current class/title
-- =============================================================================

-- Obsidian
hl.window_rule({
	name = "obsidian-opacity",
	match = { class = "^obsidian$" },
	opacity = "0.8 0.8 1.0",
})

-- Kitty terminal
hl.window_rule({
	name = "kitty-opacity",
	match = { class = "^kitty$" },
	opacity = "0.8 0.8 1.0",
})

-- Spotify
hl.window_rule({
	name = "spotify-opacity-class",
	match = { class = "^Spotify$" },
	opacity = "0.7 0.7 1.0",
})

-- GTK Portal
hl.window_rule({
	name = "gtk-portal",
	match = { class = "^org\\.freedesktop\\.impl\\.portal\\.desktop\\.gtk$" },
	opacity = "0.8 0.7 1.0",
})

-- Hyprland Portal
hl.window_rule({
	name = "hyprland-portal",
	match = { class = "^org\\.freedesktop\\.impl\\.portal\\.desktop\\.hyprland$" },
	opacity = "0.8 0.7 1.0",
})

-- Yazi file manager
hl.window_rule({
	name = "yazi-floating-setup",
	match = { class = "^Yazi$" },
	float = true,
	size = { "monitor_w * 0.9", "monitor_h * 0.9" },
	opacity = "0.8 0.2 1.0",
})

-- bluetui — Bluetooth TUI
hl.window_rule({
	name = "bluetui-floating-setup",
	match = { class = "^bluetui$" },
	float = true,
	size = { "monitor_w * 0.75", "monitor_h * 0.75" },
	opacity = "0.8 0.2 1.0",
	dim_around = true,
	stay_focused = true,
})

-- wiremix — Audio mixer
hl.window_rule({
	name = "wiremix-floating-setup",
	match = { class = "^wiremix$" },
	float = true,
	size = { "monitor_w * 0.9", "monitor_h * 0.5" },
	opacity = "0.8 0.2 1.0",
	dim_around = true,
	stay_focused = true,
})

-- nmtui — Network manager TUI
hl.window_rule({
	name = "nmtui-floating-setup",
	match = { class = "^nmtui$" },
	float = true,
	size = { "monitor_w * 0.5", "monitor_h * 0.5" },
	opacity = "0.8 0.2 1.0",
	dim_around = true,
	stay_focused = true,
})

-- nwg-look
hl.window_rule({
	name = "nwg-look-float",
	match = { class = "^nwg-look$" },
	float = true,
})

-- KDE Ark
hl.window_rule({
	name = "kde-ark-float",
	match = { class = "^org\\.kde\\.ark$" },
	float = true,
})

-- Uinta Engine - OpenGL game engine window
-- Use immediate mode to reduce latency and prevent event queue backup
hl.window_rule({
	name = "uinta-engine-immediate",
	match = { title = "^Uinta Engine" },
	immediate = true,
})

-- Quickshell bar, popups and notifications: frosted glass
hl.layer_rule({
	name = "quickshell-blur",
	match = { namespace = "^quickshell:" },
	blur = true,
	blur_popups = true,
	ignore_alpha = 0.3,
})
