PYTHON  ?= 3.12
ANSIBLE ?= ansible
UV      := $(HOME)/.local/bin/uv
# ansible-playbook comes from ansible-core; $(ANSIBLE) adds the collections (community.general etc.).
# The warning filter hides a DSA deprecation that ansible-core triggers when it loads cryptography.
RUN     := PYTHONWARNINGS='ignore:DSA is deprecated' $(UV) tool run --python $(PYTHON) --from ansible-core --with $(ANSIBLE)
OS      := $(shell uname -s)

.PHONY: provision
provision: install-deps
	$(RUN) ansible-playbook playbooks/developer.yml --inventory ./playbooks/local-inventory

.PHONY: validate
validate:
	@test -x $(UV) || { echo "uv not found at $(UV); run make provision first" >&2; exit 1; }
	@$(RUN) python -I scripts/validate_yaml.py playbooks
	@$(RUN) ansible-playbook playbooks/developer.yml --syntax-check --inventory ./playbooks/local-inventory >/dev/null

.PHONY: install-deps
install-deps:
	@sudo -v
ifeq ($(OS),Darwin)
	@test -x /opt/homebrew/bin/brew || test -x /usr/local/bin/brew || \
	  NONINTERACTIVE=1 /bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	@[ "$$(uname -m)" != arm64 ] || pgrep -q oahd || \
	  sudo softwareupdate --install-rosetta --agree-to-license
endif
	@test -x $(UV) || curl -LsSf https://astral.sh/uv/install.sh | sh
