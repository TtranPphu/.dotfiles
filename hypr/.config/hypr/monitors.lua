-- Scale, resolution and arrangement are set from the monitor panel in the top
-- bar, as are refresh rate and rotation, and saved for each monitor in
-- ~/.local/state/omarchy/monitors/settings. This file is for what the panel
-- doesn't cover, and it loads after Omarchy's defaults. A choice made in the
-- panel still wins for that monitor, unless the panel's choices are switched
-- off below.
--
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- Ignore the monitor panel's saved choices, so this file alone sets every
-- monitor, such as to keep the same setup in your dotfiles across machines.
-- The panel's changes then last only until Hyprland reloads. With the panel
-- off, match a monitor by its description rather than the port it's in:
-- hl.monitor({ output = "desc:Dell Inc. DELL U2723QE", mode = "preferred", position = "auto", scale = 1.5 })
-- omarchy_monitor_panel_settings = false

-- Scale every monitor without a choice of its own (Omarchy picks "auto").
-- hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.6 })

-- GTK and XWayland scale, a whole number (Omarchy sets 2 until a scale is
-- chosen in the panel, then follows the lowest monitor scale).
-- hl.env("GDK_SCALE", "1")

-- Keep a monitor off, such as the phantom output an Apple 6K XDR can show.
-- hl.monitor({ output = "DP-3", disabled = true })

-- Run a mode the panel doesn't offer: a resolution below 1080p or of another
-- shape, a fast rate at a resolution other than the current one, or a scale
-- outside its presets.
-- hl.monitor({ output = "DP-2", mode = "2560x1440@144", position = "auto", scale = 1.5 })

-- 10-bit color.
-- hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, bitdepth = 10 })

-- Variable refresh rate (0 = off, 1 = always, 2 = fullscreen only, 3 = fullscreen games/video).
-- hl.config({ misc = { vrr = 2 } })

-- Kept from your earlier monitors.lua, which is saved as monitors.lua.bak.1797560179.
local omarchy_monitor_scale = 1.6

-- Per-output scales. scripts/monitor-scale edits these constants; one variable
-- per output so each display scales independently.
local scale_eDP_2 = 2
local scale_HDMI_A_1 = 1.6

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = omarchy_monitor_scale })

-- Positions are derived from the physical modes and each output's own scale, so
-- the laptop panel sits left of the ultrawide with their edges touching and the
-- ultrawide vertically centred against it.
-- Physical modes: eDP-2 2560x1600, HDMI-A-1 3440x1440.
local function round(value)
  return math.floor(value + 0.5)
end

local laptop_width = round(2560 / scale_eDP_2)
local laptop_height = round(1600 / scale_eDP_2)
local ultrawide_height = round(1440 / scale_HDMI_A_1)
local hdmi_x = laptop_width
local hdmi_y = round((laptop_height - ultrawide_height) / 2)

-- Pinned to 0x0 so the laptop panel sits left of the ultrawide, edges touching.
hl.monitor({ output = "eDP-2", mode = "preferred", position = "0x0", scale = scale_eDP_2 })

-- Specific rule for the LG ultrawide external, after the catch-all.
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = hdmi_x .. "x" .. hdmi_y, scale = scale_HDMI_A_1 })

