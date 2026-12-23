{
  pkgs,
  lib,
  inputs,
  ...
}: let
  inherit (inputs.nix-jetbrains-plugins.lib) buildIdeWithPlugins;

  # Plugin IDs are listed at the bottom of each plugin's JetBrains Marketplace page.
  # - `./jetbrains/plugins.json`: plugins installed in every IDE
  # - `./jetbrains/plugins/<ide>.json`: plugins only installed in that IDE
  readJSON = path: builtins.fromJSON (builtins.readFile path);
  common = readJSON ./jetbrains/plugins.json;
  withPlugins = name: ide: buildIdeWithPlugins pkgs ide (lib.unique (common ++ readJSON ./jetbrains/plugins/${name}.json));
in {
  # The `lib.optionals` check is here because on Darwin, it pulls `musl` for some reason
  # and `musl` is not supported on Darwin. I don't really use JetBrains IDEs on Darwin
  # but I will once Bazel for C++ is supported then I'll have to debug this.
  home.packages = lib.optionals (pkgs.stdenv.hostPlatform.isLinux) [
    (withPlugins "idea" pkgs.intellij-idea)
    (withPlugins "clion" pkgs.clion)
  ];
}
