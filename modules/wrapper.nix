{ config, lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options = {
    overrideAttrs = mkOption {
      type = types.functionTo types.attrs;
      default = lib.id;
      description = "Function to override attributes of the wrapped package.";
    };
    wrapped = mkOption {
      description = "Final wrapped package.";
      type = types.package;
      readOnly = true;
      apply = package: package.overrideAttrs config.overrideAttrs;
    };
  };
}
