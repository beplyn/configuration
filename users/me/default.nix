{ username, ... }:

{
  imports = [ ../../home-manager ];

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.11";
  # home-manager is only on master (26.11); the system's nixpkgs is 27.05
  home.enableNixpkgsReleaseCheck = false;
}
