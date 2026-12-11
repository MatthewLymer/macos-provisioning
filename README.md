# macos-provisioning

Development environment provisioning for macOS and Ubuntu.

## Prerequisites

- **macOS:**
  - Xcode Command Line Tools: running `make` the first time prompts to install them; accept, then re-run.
  - [Homebrew](https://brew.sh), with `brew` on your PATH (follow the installer's "Next steps", then open a new terminal).
  - Rosetta 2 on Apple Silicon: `sudo softwareupdate --install-rosetta --agree-to-license`
- **Ubuntu:** `sudo apt install -y make curl`
- **Both:** [uv](https://docs.astral.sh/uv/): `curl -LsSf https://astral.sh/uv/install.sh | sh`

`make provision` checks for these and explains how to install any that are missing.

## Provision your machine

```sh
make provision
```

You are asked for your sudo password (`BECOME password`) once at the start.

Ansible and a suitable Python are fetched automatically by uv.
Override versions with `make provision PYTHON=3.13 ANSIBLE='ansible==11.*'`.

## Notes

- Provisioning is meant to run on the machine being set up, from a terminal in its desktop session. Running it over SSH is not supported: some settings (such as the Ubuntu power and lid settings, applied with `gsettings`) only take effect inside the logged-in desktop session.

- On Ubuntu, Google Antigravity is installed to `/opt/antigravity` by a script, since Google offers no apt repository for it. Re-running `make provision` updates it.

## Options

Set in `playbooks/group_vars/all.yml`:

- `install_xcode` (default `false`): install full Xcode from the App Store via `mas`. Requires being signed in to the App Store.

## Remote desktop (Ubuntu)

Provisioning turns on GNOME Remote Login over RDP (port 3389). Set its credentials afterwards; use a password you use nowhere else, as it may be stored unencrypted:

```sh
sudo grdctl --system rdp set-credentials && sudo systemctl restart gnome-remote-desktop
```

Log out at the machine before connecting. You sign in twice: first with the RDP credentials, then at the Ubuntu login screen.

Remote Login hands each connection over to a new session, so the client must follow the server's redirection. In the Windows App, export or edit the connection's `.rdp` file and add `use redirection server name:i:1`, then open that file.
