-- discord rich presence, equibop's arrpc takes it
local server = vim.env.NVIM_CORD_SERVER

require("cord").setup({
  display = { theme = "atom" },
  -- the server from Nix (packages/nvim.nix); without it cord fetches its own
  advanced = server and { server = { executable_path = server, update = "none" } } or nil,
})
