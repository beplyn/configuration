{
  inputs,
  pkgs,
  themeName,
  ...
}:

let
  watchtower = inputs.self.nixosConfigurations."watchtower-${themeName}".config;

  mediaUpload = pkgs.writeShellApplication
  {
    name = "media-upload";
    runtimeInputs = with pkgs;
    [
      rsync
      openssh
    ];
    runtimeEnv =
    {
      WATCHTOWER_HOST = watchtower.proxy.domain;
      WATCHTOWER_PORT = toString (builtins.head watchtower.services.openssh.ports);
      WATCHTOWER_BULK = watchtower.k3s.storage.bulk;
    };
    text = builtins.readFile ./media-upload.sh;
  };
in
{
  home.packages = [ mediaUpload ];
}
