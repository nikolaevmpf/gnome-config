{ ... }:
{
  nixpkgs.overlays = [
    (_final: prev: {
      # Substitute the icon before the package constructs installPhase.
      # Replacing only the installPhase text leaves the old fetch as a dependency.
      obsidian = prev.obsidian.override {
        fetchurl =
          args:
          if (args.url or "") == "https://obsidian.md/images/obsidian-logo-gradient.svg" then
            ../../assets/obsidian-logo-gradient.svg
          else
            prev.fetchurl args;
      };
    })
  ];
}
