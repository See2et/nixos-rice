{ config, lib, ... }:
import ../../shared/github-ssh.nix {
  inherit lib;
  username = "see2et";
  homeDirectory = config.users.users.see2et.home;
}
