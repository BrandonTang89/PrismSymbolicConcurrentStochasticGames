{
  pkgs,
  lib,
  config,
  ...
}:
{
  # https://devenv.sh/packages/
  packages = [
    pkgs.jdt-language-server
    pkgs.graphviz
    pkgs.gcc
    pkgs.python3Packages.ruff
    pkgs.pyright
  ];

  # https://devenv.sh/languages/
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
  
  # See full reference at https://devenv.sh/reference/options/
}
