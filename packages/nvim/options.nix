{ inputs, host, ... }:

{
  # nixvim 26.11 is only on master; the system's nixpkgs is 27.05
  version.enableNixpkgsReleaseCheck = false;
  nixpkgs.source = inputs.nixpkgs;
  nixpkgs.config.allowUnfree = host.unfree;

  opts =
  {
    number = true;
    relativenumber = true;
    cursorline = true;
    signcolumn = "yes";
    splitbelow = true;
    splitright = true;
    scrolloff = 8;
    sidescrolloff = 8;
    updatetime = 250;
    timeoutlen = 400;
    undofile = true;
    ignorecase = true;
    smartcase = true;
    shiftwidth = 2;
    tabstop = 2;
    expandtab = true;
  };
}
