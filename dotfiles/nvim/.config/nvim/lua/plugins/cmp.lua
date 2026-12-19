local cmp = require("cmp")

-- <S-Tab> past the first item deselects
local function step(select)
  return cmp.mapping(function(fallback)
    if cmp.visible() then
      select({ behavior = cmp.SelectBehavior.Select })
    else
      fallback()
    end
  end, { "i", "s" })
end

cmp.setup({
  sources = {
    { name = "nvim_lsp" },
    { name = "path" },
    { name = "buffer" },
  },
  -- never preselect; <CR> only confirms a <Tab> pick
  preselect = cmp.PreselectMode.None,
  mapping = {
    ["<Down>"] = cmp.mapping.select_next_item(),
    ["<Up>"] = cmp.mapping.select_prev_item(),
    -- confirm selection, else newline
    ["<CR>"] = cmp.mapping.confirm({ select = false }),
    ["<C-y>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = step(cmp.select_next_item),
    ["<S-Tab>"] = step(cmp.select_prev_item),
  },
})
