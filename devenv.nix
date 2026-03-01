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
    pkgs.async-profiler
    pkgs.time
  ];

  languages = {
    python = {
      enable = true;
      venv.enable = true;
      venv.requirements = ''
        networkx
        networkx-stubs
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
      make -C prism -j 8
      dos2unix prism/bin/*
    '';
    clean-temp.exec = ''
      rm out.pdf
      rm prism/out.dot
      rm prism/out.pdf
      rm .attach_pid*
    '';
  };
}
