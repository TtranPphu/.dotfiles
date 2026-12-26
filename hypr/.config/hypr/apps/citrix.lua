-- Citrix Workspace (wfica) opens a tiny ~20x20 logical helper window
-- (class "Wfica", title "wfica") at session start. It is only a stray white
-- box on screen; closing it leaves the ICA session and its main window
-- running.
--
-- Require both the exact title "wfica" and the tiny size so the main session
-- window (class "Wfica", title = hostname, ~2150x874) and the Citrix popup
-- menu (also class "Wfica", title "wfica", ~414x197) are never closed.
hl.on("window.open", function(window)
  if window.class ~= "Wfica" or window.title ~= "wfica" then
    return
  end
  local size = window.size
  if not size or not size.x or not size.y then
    return
  end
  if size.x > 32 or size.y > 32 then
    return
  end
  hl.dispatch(hl.dsp.window.close({ window = window }))
end)
