{
  inputs,
  pkgs,
  themeName,
  ...
}:

let
  hoststop = inputs.self.nixosConfigurations."hoststop-${themeName}".config;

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
      HOSTSTOP_HOST = hoststop.proxy.domain;
      HOSTSTOP_PORT = toString (builtins.head hoststop.services.openssh.ports);
      HOSTSTOP_BULK = hoststop.k3s.storage.bulk;
    };
    text = builtins.replaceStrings [ "#!/usr/bin/env bash\n" ] [ "" ] (builtins.readFile ../../../../dotfiles/bin/.local/bin/media-upload);
  };
in
{
  home.packages = [ mediaUpload ];
}
