{
  description = "Scruff.jl development shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-darwin"
        "x86_64-linux"
      ];
      forAllSystems = f:
        nixpkgs.lib.genAttrs systems (system:
          f (import nixpkgs { inherit system; }));
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            curl
            git
            gnumake
            pkgs."julia_110-bin"
            pkg-config
          ];

          shellHook = ''
            echo "Scruff.jl dev shell"
            echo "  julia --project=. -e 'using Pkg; Pkg.test()'"
            echo "  julia --project=docs -e 'using Pkg; Pkg.develop(PackageSpec(path=pwd())); Pkg.instantiate()'"
            echo "  julia --project=docs docs/make.jl"
          '';
        };
      });
    };
}
