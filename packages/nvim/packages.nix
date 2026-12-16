{ pkgs, ... }:

{
  # telescope; the LSP servers come with lsp.nix
  extraPackages = with pkgs;
  [
    fd
    ripgrep
  ];
}
