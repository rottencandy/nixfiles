{
  config,
  lib,
  pkgs,
  ...
}:

{
  services.syncthing = {
    enable = true;
  };
}

# vim: fdm=marker:fdl=0:et:sw=2
