require("treesitter-context").setup({
  -- off until <leader>tc
  enable = false,
  max_lines = 3,
  min_rows = 2,
  multiline_threshold = 1,
  trim_scope = "outer",
  mode = "cursor",
  winblend = 0,
})
