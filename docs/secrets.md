# Secrets (agenix)

Account password hashes are encrypted with [agenix] and stored as `.age` files
under `secrets/`. Only ciphertext belongs in git. The NixOS module is imported
once in `modules/tree/default.nix`; per-host declarations live in the host's own
directory.

## What is encrypted

| Secret | Encrypted file | Consumer |
|---|---|---|
| `ar175` password | `secrets/ar175-password.age` | `hosts/apollo/modules/secrets.nix` -> `users.users.ar175.hashedPasswordFile` |
| `mom` password | `secrets/mom-password.age` | `hosts/apollo/modules/secrets.nix` -> `users.users.mom.hashedPasswordFile` |

Each file contains only the salted `$6$...` crypt hash that used to be inline in
`hosts/apollo/host.nix`. The plaintext password is never stored in the repo.

## Boot and activation behavior

On every boot or `nixos-rebuild switch`, agenix:

1. creates a new tmpfs generation under `/run/agenix.d`
2. decrypts each `secrets/*.age` file with `/var/lib/age/agenix_pq`
3. symlinks `/run/agenix/<name>` to the decrypted file

It does **not** re-encrypt anything at boot. The `.age` files in the repo stay
encrypted; cleartext exists only in tmpfs and disappears on reboot.

This repo uses the default `users.mutableUsers = true`. NixOS therefore reads
`hashedPasswordFile` only when creating an account for the first time; existing
accounts keep their current passwords. On a fresh install the `users` activation
script depends on `agenixInstall`, so the password file is decrypted before the
account is created.

If the host key is missing or unreadable, agenix cannot decrypt the files. Back
it up before reinstalling or moving the system.

## Recipients

`secrets/agenix-rules.nix` lists who may decrypt each file. It is read by the
agenix CLI only and is not imported by the flake.

All recipients are post-quantum native age keys (`age1pq1...`, ML-KEM-768
hybrid). SSH keys used to be recipients, but `ssh-ed25519` encryption is legacy
X25519: age >= 1.4 warns it "could be decrypted by a future quantum computer",
and SSH has no post-quantum encryption mode at all. Neither SSH key is a
recipient any more; keeping one alongside a PQ key would keep the file
quantum-downgradable, so the migration removed them entirely.

The current recipients are:

- `ar175`'s personal age key (private part at `~/.config/age/keys.txt`)
- the `apollo` host age key (private part at `/var/lib/age/agenix_pq`)

The host key is what lets the system decrypt both password files at boot.
`mom` does not have an age key on `apollo` yet, so `ar175` manages both secrets
for now. When `mom` has a key, add its public key to
`secrets/agenix-rules.nix`, then rekey.

## Host key

`hosts/apollo/modules/secrets.nix` sets:

```nix
age.identityPaths = ["/var/lib/age/agenix_pq"];
```

That private key is deliberately outside the repository and is not managed by
Nix. It must exist before the first activation of a system that declares these
secrets. On a fresh install, create it once with age >= 1.3 (1.4 generates
post-quantum keys by default):

```bash
doas mkdir -p /var/lib/age
doas age-keygen -o /var/lib/age/agenix_pq
doas age-keygen -y /var/lib/age/agenix_pq   # prints the age1pq1... public key
```

Put the new public key in `secrets/agenix-rules.nix` and rekey. Back up the
private key somewhere safe: if it is lost, the existing `.age` files cannot be
decrypted until they are re-encrypted to a new key.

The pre-migration SSH host key `/var/lib/age/agenix_ed25519` may still be
sitting next to it. It is no longer a recipient or a boot identity; delete it
once a post-migration switch/reboot has been confirmed.

`ar175`'s personal key was generated the same way, without `doas`:

```bash
mkdir -p ~/.config/age
age-keygen -o ~/.config/age/keys.txt
chmod 600 ~/.config/age/keys.txt
```

Back it up in a password manager or equivalent. It is only needed to edit or
rekey the secrets; losing it does not lock you out of the machine (the host
key still decrypts at boot), but you would rekey to a fresh personal key using
the host key as the decryption identity.

## Editing a secret

On `apollo`, the `agenix` CLI is installed through `environment.systemPackages`
in `hosts/apollo/modules/secrets.nix`. On another machine, replace `agenix` below with
`nix run github:ryantm/agenix --`.

Run from `secrets/` so agenix finds `agenix-rules.nix`. The `-i` flag is
required: agenix 0.18 only auto-tries SSH keys (`~/.ssh/id_ed25519`) as
decryption identities, and the secrets are no longer encrypted to SSH keys.

```bash
cd ~/nixos-config/secrets
agenix -e ar175-password.age -i ~/.config/age/keys.txt
agenix -e mom-password.age -i ~/.config/age/keys.txt
```

`$EDITOR` opens a temporary decrypted copy; agenix removes it after the editor
exits. To replace a value without opening an editor:

```bash
printf '%s\n' 'NEW_HASH' | agenix -e ar175-password.age
```

Generate a new hash with:

```bash
nix run nixpkgs#mkpasswd -- -m sha-512
```

## Rekeying after changing recipients

```bash
cd ~/nixos-config/secrets
agenix -r -i ~/.config/age/keys.txt
```

`-r` re-encrypts every file to the current recipient list, decrypting the old
files with the `-i` identity.

`agenix -c` (recipient check) only understands SSH recipients and fails on
`age1pq...` keys, so do not rely on it. Verify a rekey with `age-inspect`
instead — it should list only `mlkem768x25519` stanzas and say the file "uses
post-quantum encryption" — plus a test decryption with each private key (see
[Verifying](#verifying)).

## Never commit plaintext

The `.age` files are encrypted and safe to commit. Do not commit:

- decrypted output, including anything produced with `age -d`
- private keys such as `/var/lib/age/agenix_pq` or `~/.config/age/keys.txt`
- plaintext password hashes outside the encrypted files

`.gitignore` covers common decrypted filenames under `secrets/`, but do not rely
on it. Check `git status` before adding. If a decrypted secret or private key is
ever committed, rotate it and rekey; deleting the commit is not enough.

## Verifying

```bash
nix flake check --show-trace --fallback --no-build
nix build .#nixosConfigurations.apollo.config.system.build.toplevel --dry-run
age-inspect secrets/ar175-password.age secrets/mom-password.age
# should report post-quantum encryption, with no legacy-warning on decrypt:
age -d -i ~/.config/age/keys.txt secrets/ar175-password.age >/dev/null
doas age -d -i /var/lib/age/agenix_pq secrets/ar175-password.age >/dev/null
```

After activation, confirm the decrypted files exist:

```bash
doas ls -l /run/agenix/ar175-password /run/agenix/mom-password
```

[agenix]: https://github.com/ryantm/agenix
