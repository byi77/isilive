-- Debug window (rule 272): /il debug on opens it; a perf window started from
-- its Start button shows the reload warning until Stop stores it.
--
-- User report 2026-12-05: a perf measurement started with /isilive perf start
-- was lost because the /reload came before /isilive perf stop. The window
-- names that risk while a measurement runs.
local function Db(sim)
  return sim.Env().IsiLiveDB or {}
end

local function Marks(sim)
  local marks = Db(sim).perfMarks
  return type(marks) == "table" and #marks or 0
end

return {
  name = "debug_window",
  description = "Debug window: perf Start shows the reload warning, Stop stores the measurement",
  setup = {
    locale = "deDE",
    party = {
      { name = "Isiplayer", class = "MAGE", specID = 63, role = "DAMAGER", key = { mapID = 249, level = 12 } },
    },
  },
  run = function(sim)
    sim.Login()
    sim.Wait(1)
    sim.Slash("/il debug on")
    sim.Wait(1)
    sim.Step("Debug window open")
    sim.ExpectText("isiLive Debug")
    sim.ExpectText("Keine Messung läuft")

    local before = Marks(sim)
    sim.Click("^Start$")
    sim.Wait(75)
    sim.Step("Perf window running")
    sim.ExpectText("Messung '%d%d%-%d%d_%d%d:%d%d:%d%d' läuft seit 1:1")
    sim.ExpectText("Stop drücken")

    sim.Click("^Stop$")
    sim.Wait(1)
    sim.Step("Perf window stored")
    sim.Expect(Marks(sim) == before + 1, "Stop stores the measurement")
    sim.ExpectText("Keine Messung läuft")

    sim.Slash("/il debug off")
    sim.Wait(1)
    sim.Step("Debug window closed")
  end,
}
