kugutsu.background_opacity = 0.9
kugutsu.background_blur = true

kugutsu.plugins.setup({
  "myuron/catppuccin.kugutsu",
  {
    "myuron/ccusage.kugutsu",
    opts = {
      cmd = { "bunx", "ccusage" },
      interval = 5 * 60 * 1000,
    },
  },
  "myuron/claude-code.kugutsu",
})

kugutsu.opt.theme = "catppuccin-mocha"

kugutsu.keymap.set("<prefix>u", function()
  require("ccusage").toggle()
end, { desc = "Toggle ccusage" })

kugutsu.keymap.set("<prefix>a", function()
  require("claude-code").new_tab()
end, { desc = "New Claude Code tab" })
