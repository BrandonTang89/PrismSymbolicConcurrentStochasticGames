{
  pkgs,
  lib,
  config,
  ...
}:
{
  packages = [
    pkgs.jdt-language-server
    pkgs.graphviz
    pkgs.gcc
    pkgs.python3Packages.ruff
    pkgs.pyright
    pkgs.dos2unix
  ];

  languages = {
    python = {
      enable = true;
      venv.enable = true;
      venv.requirements = ''
        networkx
        pygraphviz
      '';
    };
    java = {
      enable = true;
      jdk.package = pkgs.jdk;
    };
  };

  scripts = {
    build.exec = ''
      make -C prism
      dos2unix prism/bin/*
    '';
    clean-temp.exec = ''
      rm results.csv
      rm out.pdf
      rm prism/out.dot
      rm prism/out.pdf
    '';
  };
}
