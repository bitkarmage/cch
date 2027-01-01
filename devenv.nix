{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

{
  languages = { nim.enable = true; };
  packages = with pkgs; [ nimble nimlangserver ];
}
