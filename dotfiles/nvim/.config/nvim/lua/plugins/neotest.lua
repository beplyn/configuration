require("neotest").setup({
  adapters = {
    require("neotest-gtest"),
    require("neotest-haskell"),
    require("neotest-rust"),
    require("neotest-zig"),
  },
})
