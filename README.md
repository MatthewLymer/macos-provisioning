# macos-provisioning

Development environment provisioning for macOS and Ubuntu.

## Prerequisites

- **macOS:** none. Running `make` the first time prompts to install the Xcode Command Line Tools; accept, then re-run.
- **Ubuntu:** `sudo apt install -y make curl`

## Provision your machine

```sh
make provision
```

Ansible and a suitable Python are installed automatically via [uv](https://docs.astral.sh/uv/).
Override versions with `make provision PYTHON=3.13 ANSIBLE='ansible==11.*'`.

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
