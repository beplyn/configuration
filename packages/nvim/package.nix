# Neovim, built by nixvim from ./default.nix. `host` is what the config takes from the machine:
# name, theme, palette, base16, font, llm, unfree, ollamaPort (modules/nixos/user).
{
  inputs,
  pkgs,
  subst,
  host,
}:

inputs.nixvim.legacyPackages.${pkgs.stdenv.hostPlatform.system}.makeNixvimWithModule
{
  module = ./default.nix;
  extraSpecialArgs = { inherit inputs subst host; };
}
