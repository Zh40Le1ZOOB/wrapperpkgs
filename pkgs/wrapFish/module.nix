{ wrapFish }:

{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;
  pathsType = types.listOf types.path;
  strLike = types.coercedTo types.anything (x: "${x}") types.str;
in
{
  _class = "wrapper";

  options.fish = {
    package = mkOption {
      description = "Fish package to wrap. Must be version 4.9.3.";
      type = types.package;
      default = pkgs.fish;
    };
    config = mkOption {
      description = "Fish configuration code for `config.fish`.";
      type = types.lines;
      default = "";
    };
    abbrs = mkOption {
      description = "Fish abbreviations for interactive shells.";
      type = types.attrsOf strLike;
      default = { };
    };
    aliases = mkOption {
      description = "Fish aliases for interactive shells.";
      type = types.attrsOf strLike;
      default = { };
    };
    themes = mkOption {
      description = "Theme files to install.";
      type = types.listOf (
        types.submodule (
          { config, ... }: {
            options = {
              source = mkOption {
                description = "Theme file to install.";
                type = types.path;
              };
              target = mkOption {
                description = ''
                  File name in `themes`.

                  Defaults to the base name of `source`. Directory components are not allowed.
                '';
                type = types.str;
                default = builtins.baseNameOf config.source;
              };
            };
          }
        )
      );
      default = [ ];
    };
    plugins = mkOption {
      description = "Fish plugins to install.";
      type = types.listOf types.package;
      default = [ ];
    };
    extraConf = mkOption {
      description = "Directory contents to install into `conf.d`.";
      type = pathsType;
      default = [ ];
    };
    extraCompletions = mkOption {
      description = "Directory contents to install into `completions`.";
      type = pathsType;
      default = [ ];
    };
    extraFunctions = mkOption {
      description = "Directory contents to install into `functions`.";
      type = pathsType;
      default = [ ];
    };
  };

  config.wrapped = wrapFish {
    inherit (config.fish)
      package
      config
      abbrs
      aliases
      themes
      plugins
      extraConf
      extraCompletions
      extraFunctions
      ;
  };
}
