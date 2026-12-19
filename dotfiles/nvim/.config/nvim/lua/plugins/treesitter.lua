-- rocks-treesitter installs parsers and highlights. nvim-treesitter adds the indentexpr and
-- queries for Neovim's bundled parsers (c, lua, markdown); last, so a rock's queries win.
local init = vim.api.nvim_get_runtime_file("lua/nvim-treesitter/init.lua", false)[1]
if init then
  vim.opt.runtimepath:append(vim.fs.joinpath(vim.fs.dirname(init), "..", "..", "runtime"))
end

vim.api.nvim_create_autocmd("FileType", {
  desc = "Treesitter indentation",
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
    if lang and vim.treesitter.language.add(lang) and vim.treesitter.query.get(lang, "indents") then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
