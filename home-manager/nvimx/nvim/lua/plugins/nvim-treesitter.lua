return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  config = function()
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "rust", "vue", "typescript", "javascript", "css" },
      callback = function()
        vim.treesitter.start()
      end,
    })
  end,
}
