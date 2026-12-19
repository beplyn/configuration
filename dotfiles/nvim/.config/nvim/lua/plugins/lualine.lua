local p = require("host")

-- no fills; the mode shows as accent-coloured text
local function mode(fg)
  return {
    a = { fg = fg, bg = "NONE", gui = "bold" },
    b = { fg = p.subtext, bg = "NONE" },
    c = { fg = p.subtext, bg = "NONE" },
  }
end

require("lualine").setup({
  options = {
    globalstatus = true,
    theme = {
      normal = mode(p.accent),
      insert = mode(p.green),
      visual = mode(p.yellow),
      replace = mode(p.red),
      command = mode(p.orange),
      terminal = mode(p.cyan),
      inactive = mode(p.muted),
    },
    component_separators = "",
    section_separators = "",
  },
})
