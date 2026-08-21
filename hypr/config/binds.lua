local mod = "ALT"
local noctCall = "noctalia msg "
local launchPrefix = "uwsm app -- "

-- Stop directional focus at the edge instead of cycling to another window.
hl.config({
    general = {
        no_focus_fallback = true,
    },
})

---------------------------
---- WINDOW MANAGEMENT ----
---------------------------

hl.bind(mod .. " + Q",             hl.dsp.window.close())
hl.bind(mod .. " + F",             hl.dsp.window.fullscreen())
hl.bind(mod .. " + D",             hl.dsp.window.fullscreen({ mode = 1 }))
hl.bind(mod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + J",             hl.dsp.layout("togglesplit"))
hl.bind("ALT + Tab",               hl.dsp.window.cycle_next())

-- Focus with Alt+arrows; add Shift to move the focused window.
hl.bind(mod .. " + Left",          hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + Right",         hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + Up",            hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + Down",          hl.dsp.focus({ direction = "down" }))
hl.bind(mod .. " + SHIFT + Left",  hl.dsp.window.move({ direction = "l" }))
hl.bind(mod .. " + SHIFT + Right", hl.dsp.window.move({ direction = "r" }))
hl.bind(mod .. " + SHIFT + Up",    hl.dsp.window.move({ direction = "u" }))
hl.bind(mod .. " + SHIFT + Down",  hl.dsp.window.move({ direction = "d" }))

-- Mouse manipulation remains available, but is never required.
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag())
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize())

------------------
---- LAUNCHERS ----
------------------

hl.bind(mod .. " + E",      hl.dsp.exec_cmd(noctCall .. "panel-toggle launcher"))
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(launchPrefix .. TERMINAL))
hl.bind(mod .. " + T",      hl.dsp.exec_cmd(launchPrefix .. TERMINAL))
hl.bind(mod .. " + R",      hl.dsp.exec_cmd(launchPrefix .. FILE_MANAGER))
hl.bind(mod .. " + W",      hl.dsp.exec_cmd(launchPrefix .. BROWSER))
hl.bind(mod .. " + C",      hl.dsp.exec_cmd(launchPrefix .. CALCULATOR))
hl.bind("XF86Calculator",   hl.dsp.exec_cmd(launchPrefix .. CALCULATOR))
hl.bind(mod .. " + L",      hl.dsp.exec_cmd(noctCall .. "session lock"))
hl.bind(mod .. " + X",      hl.dsp.exec_cmd(noctCall .. "panel-toggle control-center"))

---------------------------
---- HARDWARE CONTROLS ----
---------------------------

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(noctCall .. "volume-up"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(noctCall .. "volume-down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(noctCall .. "volume-mute"), { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd(noctCall .. "mic-mute"),    { locked = true })
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd(noctCall .. "media toggle"),   { locked = true })
hl.bind("XF86AudioPause",       hl.dsp.exec_cmd(noctCall .. "media toggle"),   { locked = true })
hl.bind("XF86AudioNext",        hl.dsp.exec_cmd(noctCall .. "media next"),     { locked = true })
hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd(noctCall .. "media previous"), { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(noctCall .. "brightness-up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(noctCall .. "brightness-down"), { locked = true, repeating = true })

-------------------
---- UTILITIES ----
-------------------

hl.bind(mod .. " + P",     hl.dsp.exec_cmd("hyprpicker -a -n"))
hl.bind("Print",           hl.dsp.exec_cmd(noctCall .. "screenshot-region"))
hl.bind(mod .. " + Print", hl.dsp.exec_cmd(noctCall .. "screenshot-fullscreen"))

-------------------------------
---- WORKSPACES & MONITORS ----
-------------------------------

-- Alt+1..9 selects that workspace and Alt+0 selects workspace 10.
-- Shift sends the focused window there and follows it.
for i = 1, NUM_WPM do
    local key = i % 10
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Keyboard-only access to adjacent workspaces and monitors.
hl.bind(mod .. " + CONTROL + Left",  hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mod .. " + CONTROL + Right", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mod .. " + CONTROL + Down",  hl.dsp.focus({ workspace = "emptym" }))
hl.bind(mod .. " + CONTROL + SHIFT + Left",  hl.dsp.window.move({ workspace = "m-1" }))
hl.bind(mod .. " + CONTROL + SHIFT + Right", hl.dsp.window.move({ workspace = "m+1" }))
hl.bind("CONTROL + ALT + 1", hl.dsp.focus({ monitor = MONITOR1 }))
hl.bind("CONTROL + ALT + 2", hl.dsp.focus({ monitor = MONITOR2 }))
hl.bind("CONTROL + ALT + 3", hl.dsp.focus({ monitor = MONITOR3 }))

-- Scratchpad.
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special" }))
hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special())
