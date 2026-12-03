{
  pkgs,
  inputs,
  ...
}:

{
  # See full reference at https://devenv.sh/reference/options/

  packages = [
    pkgs.git
    inputs.roc.packages.${pkgs.stdenv.system}.default
  ];

}
