# Configures the system's nixpkgs
#
# `nixpkgs.config` merges with `lib.recursiveUpdate`, so lists defined in multiple modules clobber each other
# instead of concatenating. Hosts add to `noel.nixpkgs.permittedInsecurePackages` instead, which merges like a
# normal list.
{overlays}: {
  config,
  lib,
  ...
}: {
  options.noel.nixpkgs.permittedInsecurePackages = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [];
    description = "Extra insecure packages to permit, merged into `nixpkgs.config.permittedInsecurePackages`.";
  };

  config.nixpkgs = {
    inherit overlays;
    config = {
      allowUnfree = true;
      permittedInsecurePackages = config.noel.nixpkgs.permittedInsecurePackages;
    };
  };
}
