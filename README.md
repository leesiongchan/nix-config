1. Install dependencies

```sh
xcode-select --install
```

2. Install Nix

```sh
curl -fsSL https://install.determinate.systems/nix | sh -s -- install --determinate
```

3. Install [nix-darwin](https://github.com/nix-darwin/nix-darwin)

```sh
# https://github.com/nix-darwin/nix-darwin?tab=readme-ov-file#step-2-installing-nix-darwin
sudo nix run nix-darwin/nix-darwin-25.05#darwin-rebuild -- switch
```

4. (Optional) Convert an SSH key to an age key

```sh
export SOPS_AGE_KEY_PATH=~/.config/sops/age
export SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt"
mkdir -p "$SOPS_AGE_KEY_FILE"
nix-shell -p ssh-to-age --run "ssh-to-age -private-key -i <ssh_key_path> > '$SOPS_AGE_KEY_FILE/keys.txt'"
```

5. Update the OpenBao Secret ID

Generate a new Secret ID:

```sh
bao write -field=secret_id -f auth/approle/role/<workstation>/secret-id
```

Edit `secrets.yaml` and replace `bao_secret_id` with the generated
value. The age key must be able to decrypt the file.

```sh
SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt" , sops edit secrets.yaml
```

6. Apply the configuration

```sh
sudo darwin-rebuild switch --flake .#<host>
# or linux
nix-rebuild switch --flake .#<host>
```
