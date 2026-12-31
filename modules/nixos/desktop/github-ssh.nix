{ lib, ... }:
import ../../shared/github-ssh.nix {
  inherit lib;
  username = "see2et";
}
