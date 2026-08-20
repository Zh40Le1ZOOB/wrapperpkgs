{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;
in
{
  options = {
    wrappers = mkOption {
      description = "Wrapper configurations.";
      type = types.attrsOf (
        types.submoduleWith {
          class = "wrapper";
          specialArgs = { inherit pkgs; };
          modules = [ ./wrapper.nix ];
        }
      );
      default = { };
    };
    build.packages = mkOption {
      description = "Wrapped packages, keyed by wrapper name.";
      type = types.attrsOf types.package;
      readOnly = true;
    };
  };
  config.build.packages = builtins.mapAttrs (_: wrapper: wrapper.wrapped) config.wrappers;
}
