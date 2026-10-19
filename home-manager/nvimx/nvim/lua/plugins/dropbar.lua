return {
  "bekaboo/dropbar.nvim",
  dependencies = {
    "nvim-telescope/telescope-fzf-native.nvim",
    build = "make"
  },
  config = function()
    vim.keymap.set("n", "gs", require("dropbar.api").pick, { desc = "dropbar" })
  end,
}
