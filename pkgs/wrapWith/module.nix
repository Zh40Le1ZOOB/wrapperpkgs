{ wrapWith }:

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

  envsType = types.attrsOf (
    types.submodule (
      { name, config, ... }: {
        options = {
          key = mkOption {
            description = "Environment variable name.";
            type = types.str;
            default = name;
          };
          value = mkOption {
            description = ''
              Environment variable value.

              Required unless `unset` is true.
            '';
            type = types.nullOr strLike;
            default = null;
          };
          setDefault = mkOption {
            description = ''
              Whether to set the value only if the variable is not already set.

              Conflicts with `unset`.
            '';
            type = types.bool;
            default = true;
          };
          unset = mkOption {
            description = ''
              Whether to unset the variable.

              Cannot be used with `value`. Conflicts with `setDefault`.
            '';
            type = types.bool;
            default = false;
          };
        };
      }
    )
  );

  envFixesType = types.attrsOf (
    types.submodule (
      { name, ... }: {
        options = {
          key = mkOption {
            description = "Environment variable name.";
            type = types.str;
            default = name;
          };
          sep = mkOption {
            description = "Separator between the existing and added values.";
            type = types.str;
          };
          value = mkOption {
            description = "Value to prepend or append.";
            type = strLike;
          };
        };
      }
    )
  );

  wrappersType = types.attrsOf (
    types.submodule (
      {
        name,
        config,
        ...
      }:
      {
        options = {
          wrapperImpl = mkOption {
            description = "Wrapper implementation to use.";
            type = types.enum [
              "binary"
              "shell"
            ];
            default = "binary";
          };
          prefix = mkOption {
            description = "Prefix for executable and target paths.";
            type = types.str;
            default = "$out/bin/";
          };
          exes = mkOption {
            description = ''
              Executables to wrap, relative to `prefix`.

              Must not be empty. Wrapped in place when `targets` is empty.
            '';
            type = types.listOf types.str;
            default = [ "${name}" ];
          };
          targets = mkOption {
            description = ''
              Wrapper paths to create, relative to `prefix`.

              Requires exactly one entry in `exes`. In-place wrapping is skipped.
            '';
            type = types.listOf types.str;
            default = [ ];
          };
          runtimeInputs = mkOption {
            description = "Paths to add to the wrapper's `PATH` at runtime.";
            type = pathsType;
            default = [ ];
          };
          runtimeEnvs = mkOption {
            description = "Environment variables to set or unset.";
            type = envsType;
            default = { };
          };
          prefixEnvs = mkOption {
            description = "Environment variables to prepend values to.";
            type = envFixesType;
            default = { };
          };
          suffixEnvs = mkOption {
            description = "Environment variables to append values to.";
            type = envFixesType;
            default = { };
          };
          chdir = mkOption {
            description = "Directory to change to before executing the executable.";
            type = types.nullOr types.path;
            default = null;
          };
          run = mkOption {
            description = ''
              Shell commands to run before executable invocation.
              Only supported for `shell` wrappers.
            '';
            type = types.nullOr types.lines;
            default = null;
          };
          prependFlags = mkOption {
            description = "Arguments to prepend to the executable invocation.";
            type = types.listOf strLike;
            default = [ ];
          };
          appendFlags = mkOption {
            description = "Arguments to append to the executable invocation.";
            type = types.listOf strLike;
            default = [ ];
          };
          extraArgs = mkOption {
            description = "Additional attributes for `toCommandLine`.";
            type = types.attrsOf types.anything;
            default = { };
          };
        };
      }
    )
  );
in
{
  _class = "wrapper";

  options = {
    package = mkOption {
      description = "Package to wrap.";
      type = types.package;
    };
    wrappers = mkOption {
      description = "Wrapper configurations for executables.";
      type = wrappersType;
      default = { };
    };
    extraPaths = mkOption {
      description = "Additional paths for `symlinkJoin`.";
      type = pathsType;
      default = [ ];
    };
    extraNativeBuildInputs = mkOption {
      description = "Additional paths for `nativeBuildInputs`.";
      type = pathsType;
      default = [ ];
    };
    postWrap = mkOption {
      description = "Shell commands to append to `postBuild` after `makeWrapper`.";
      type = types.lines;
      default = "";
    };
  };

  config.wrapped = wrapWith {
    inherit (config)
      package
      wrappers
      extraPaths
      extraNativeBuildInputs
      postWrap
      ;
  };
}
