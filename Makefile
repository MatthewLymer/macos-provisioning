PYTHON  ?= 3.12
ANSIBLE ?= ansible
UV      := $(HOME)/.local/bin/uv
# ansible-playbook comes from ansible-core; $(ANSIBLE) adds the collections (community.general etc.).
# The warning filter hides a DSA deprecation that ansible-core triggers when it loads cryptography.
RUN     := PYTHONWARNINGS='ignore:DSA is deprecated' $(UV) tool run --python $(PYTHON) --from ansible-core --with $(ANSIBLE)
OS      := $(shell uname -s)

.PHONY: provision
provision: check-deps
	$(RUN) ansible-playbook playbooks/developer.yml --ask-become-pass --inventory ./playbooks/local-inventory

.PHONY: validate
validate: check-deps
	@$(RUN) python -I scripts/validate_yaml.py playbooks
	@$(RUN) ansible-playbook playbooks/developer.yml --syntax-check --inventory ./playbooks/local-inventory >/dev/null

# Checks only: anything missing is reported with instructions for installing it, never installed here.
.PHONY: check-deps
check-deps:
ifeq ($(OS),Darwin)
	@command -v brew >/dev/null 2>&1 || { \
	  echo "Homebrew is required, but 'brew' is not on your PATH." >&2; \
	  echo "" >&2; \
	  echo "  1. Install Homebrew (see https://brew.sh):" >&2; \
	  echo '       /bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"' >&2; \
	  echo "  2. Run the 'Next steps' commands the installer prints, which add brew to your PATH." >&2; \
	  echo "     On Apple Silicon, add this line to ~/.zprofile (on Intel, use /usr/local/bin/brew):" >&2; \
	  echo '       eval "$$(/opt/homebrew/bin/brew shellenv)"' >&2; \
	  echo "  3. Open a new terminal, check that 'brew --version' works, then re-run: make provision" >&2; \
	  exit 1; }
	@[ "$$(uname -m)" != arm64 ] || pgrep -q oahd || { \
	  echo "Rosetta 2 is required on Apple Silicon, but it is not installed." >&2; \
	  echo "" >&2; \
	  echo "  1. Install Rosetta 2:" >&2; \
	  echo "       sudo softwareupdate --install-rosetta --agree-to-license" >&2; \
	  echo "  2. Re-run: make provision" >&2; \
	  exit 1; }
endif
	@test -x $(UV) || { \
	  echo "uv is required (it provides Python and Ansible), but it was not found at $(UV)." >&2; \
	  echo "" >&2; \
	  echo "  1. Install uv (see https://docs.astral.sh/uv/getting-started/installation/):" >&2; \
	  echo "       curl -LsSf https://astral.sh/uv/install.sh | sh" >&2; \
	  echo "  2. Re-run: make provision" >&2; \
	  exit 1; }
