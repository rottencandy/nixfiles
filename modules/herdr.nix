{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.herdr = {
    enable = true;
    settings = {
      keys = {
        prefix = "ctrl+j";
        new_tab = "prefix+t";
        detach = "prefix+d";
        split_vertical = "prefix+\\";
      };
      onboarding = false;
    };
  };
}

# vim: fdm=marker:fdl=0:et:sw=2
