-- default .clang-format for everything under ~
require("conform").setup({
  -- skip nix: nixfmt breaks the Allman braces
  format_on_save = function(bufnr)
    if vim.bo[bufnr].filetype == "nix" then
      return
    end
    return { lsp_fallback = true, timeout_ms = 500 }
  end,
})
