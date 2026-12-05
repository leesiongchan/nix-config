{ homeDir, pkgs, ... }:

{
  # fnox invokes `vault` by name for KV reads.
  home.packages = [ pkgs.vault ];

  sops = {
    defaultSopsFile = ../../secrets.yaml;
    age.keyFile = "${homeDir}/.config/sops/age/keys.txt";

    secrets = {
      bao_role_id = { };
      bao_secret_id = { };
      ssh-key.path = "${homeDir}/.ssh/id_ed25519";
    };
  };
}
