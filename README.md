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
