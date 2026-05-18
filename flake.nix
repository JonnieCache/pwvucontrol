{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.pwvucontrol.overrideAttrs (old: {
            src = ./.;
            version = "local";
          });
        }
      );

      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          runDev = pkgs.writeShellScriptBin "run-dev" ''
            if [ ! -d builddir ]; then
              meson setup builddir
            fi
            meson compile -C builddir
            GSETTINGS_SCHEMA_DIR=$PWD/builddir/data \
            PWVUCONTROL_RESOURCEDIR=$PWD/builddir/data/resources \
            exec ./builddir/src/pwvucontrol "$@"
          '';
        in
        {
          default = pkgs.mkShell {
            inputsFrom = [ self.packages.${system}.default ];
            packages = [ runDev ];
          };
        }
      );
    };
}
