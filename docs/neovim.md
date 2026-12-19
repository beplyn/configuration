# Neovim

Plain Lua config in `dotfiles/nvim/.config/nvim/`, stowed like the rest. Plugins come from
[rocks.nvim](https://github.com/lumen-oss/rocks.nvim); the language servers, luarocks and a
compiler come from Nix (`packages/nvim.nix`, a wrapper around `pkgs.neovim`). Desktop hosts
only; hoststop has `vim`.

| File                    | What it is                                                              |
|-------------------------|-------------------------------------------------------------------------|
| `init.lua`              | loads `lua/config/`, points rocks.nvim at its tree, installs it once    |
| `rocks.toml`            | the plugins and their versions; `git = ...` for ones not on luarocks    |
| `parsers.toml`          | treesitter parsers, added as their filetypes are first opened           |
| `lua/plugins/<name>.lua`| one plugin's setup, run by rocks-config (name minus `.nvim` / `nvim-`)  |
| `lua/config/`           | options, keymaps, highlights                                            |
| `lua/host.lua.tmpl`     | host name, theme, palette and font, rendered by `theme` into `host.lua` |

## Day to day

| Do                    | How                                                                    |
|-----------------------|------------------------------------------------------------------------|
| add a plugin          | `:Rocks install <name>` (or `owner/repo`), or add it to `rocks.toml` and restart |
| configure it          | `lua/plugins/<name>.lua`                                               |
| update plugins        | `:Rocks update`, then commit `rocks.toml`                              |
| a new theme           | `theme <name>`, then restart Neovim                                    |
| a new language server | add it to `packages/nvim.nix` and `vim.lsp.enable` in `lua/plugins/lspconfig.lua` |

The first start installs rocks.nvim, then everything in `rocks.toml`; restart once it's done.
Opening a new filetype installs its parser and writes it to `parsers.toml`, so commit that too.

## From Nix

The wrapper puts the tools after your PATH, so a dev shell's own toolchain wins, and sets:

| Variable            | For                                                            |
|---------------------|----------------------------------------------------------------|
| `NVIM_CORD_SERVER`  | cord.nvim's server, built by Nix                               |
| `NVIM_LSP_AI_MODEL` | lsp-ai's completion model; only where `llm.enable`             |
| `NVIM_OLLAMA_PORT`  | Ollama's port for lsp-ai; only where `llm.enable`              |

## Gotchas

- **rocks.nvim's own install** uses the rocks-binaries server: its `toml-edit` dependency builds
  with Rust through a luarocks backend that Nix's luarocks can't load.
- **cord.nvim** stays at nixpkgs' version (`vimPlugins.cord-nvim`) in `rocks.toml`, because
  the server comes from Nix. Bump both together. On the very first start it downloads a server
  of its own before its config is loaded; that copy is unused afterwards.
- **nvim-treesitter** (`main`) is there for its indentexpr and its queries; the parsers are
  rocks. `tree-sitter-cpp` is pinned because neotest-gtest needs it when it loads.
- **No leader key is set**, so `<leader>` is `\`, as it was under nixvim.
