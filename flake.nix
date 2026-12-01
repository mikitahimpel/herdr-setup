{
  description = "My Herdr app setup, as a home-manager module";

  outputs = { self }: {
    homeManagerModules.default = import ./nix/home.nix { inherit self; };
  };
}
