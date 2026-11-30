{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

{
  # See full reference at https://devenv.sh/reference/options/

  packages = [ pkgs.git ];

  # https://devenv.sh/languages/
  # languages.rust.enable = true;

}
