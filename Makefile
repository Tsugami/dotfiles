.PHONY: all setup setup_tmux link reload reload-tmux install-packages test

FISHTAPE_VERSION = 4.1.1
FISHTAPE = .cache/fishtape-$(FISHTAPE_VERSION).fish

all: setup
	@command -v fish >/dev/null 2>&1 && fish || echo "[WARN] fish is not installed: run make install-packages"

setup: link
	@echo "[INFO] Setup complete"

install-packages:
	@./scripts/install-packages.sh

link:
	@echo "[INFO] Linking files..."
	@./scripts/link.sh

setup_tmux: link

reload: reload-tmux

reload-tmux:
	@echo "[INFO] Reloading tmux..."
	@tmux source-file $(CURDIR)/tmux.conf

test: $(FISHTAPE)
	@fish --no-config tests/support/run.fish $(FISHTAPE)

$(FISHTAPE):
	@mkdir -p $(@D)
	@curl --retry 3 -fsSL -o $@ https://raw.githubusercontent.com/jorgebucaran/fishtape/$(FISHTAPE_VERSION)/functions/fishtape.fish
