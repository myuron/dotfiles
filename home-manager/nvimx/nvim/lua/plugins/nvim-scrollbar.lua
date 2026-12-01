return {
  "petertriho/nvim-scrollbar",
  branch = "v1",
  dependencies = { "lewis6991/gitsigns.nvim", "catppuccin" },
  config = function()
    local colors = require("catppuccin.palettes").get_palette("mocha")
    require("scrollbar").setup({
      handle = {
        color = colors.surface2,
      },
    })
    require("scrollbar.handlers.gitsigns").setup()
  end,
}
