-- What's new card (rule 256): fresh login shows the newest entry as a hero
-- header with feature tiles; the confirm button closes it.
return {
  name = "whats_new",
  description = "What's new card after login: hero, feature tiles, confirm button",
  setup = {
    locale = "deDE",
    party = {
      {
        name = "Isiplayer",
        realm = "Blackrock",
        class = "MAGE",
        specID = 63,
        role = "DAMAGER",
        ilvl = 712,
        rating = 3120,
        key = { mapID = 249, level = 14 },
      },
    },
  },
  run = function(sim)
    sim.Login()
    sim.Wait(9)
    sim.Step("What's new card")
    sim.ExpectText("Defensiv%-Spalte")
    sim.ExpectText("Das ist neu seit dem letzten Mal%.")
    sim.ExpectText("Ein%- und ausschalten")
    sim.Click("^Verstanden!$")
    sim.Wait(1)
    sim.Step("Closed with the confirm button")
  end,
}
