{
  description = "prism-games development shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }: let
    systems = [ "x86_64-linux" "aarch64-linux" ];
    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    devShells = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};

      buildScript = pkgs.writeShellScriptBin "build" ''
        make -C prism -j 8
        dos2unix prism/bin/*
      '';

      benchmarkScript = pkgs.writeShellScriptBin "benchmark" ''
        make -C prism -j 8
        python3 -m csgBenchmarks.bench_csg_model_check -v --csv default
        python3 -m csgBenchmarks.bench_csg_model_check -v --csv default --regret
      '';

      cleanTempScript = pkgs.writeShellScriptBin "clean-temp" ''
        rm out.pdf
        rm prism/out.dot
        rm prism/out.pdf
        rm .attach_pid*
      '';

    in {
      default = pkgs.mkShell {
        buildInputs = [
          pkgs.jdk25
          pkgs.gradle
          pkgs.jdt-language-server
          pkgs.graphviz
          pkgs.gcc
          pkgs.uv
          pkgs.dos2unix
          pkgs.async-profiler
          pkgs.time
          buildScript
          cleanTempScript
          benchmarkScript
        ];
        NIX_LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
          pkgs.stdenv.cc.cc
          pkgs.openssl
        ];
        # When using direnv, use 'use flake --impure' due to this line.
        NIX_LD = pkgs.lib.fileContents "${pkgs.stdenv.cc}/nix-support/dynamic-linker";
      };
    });
  };
}
