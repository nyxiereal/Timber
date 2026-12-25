CALCITE := $(abspath ../calcite)

build/timber.wasm: timber.calx calx.toml $(wildcard $(CALCITE)/plugins/sdk/*.calx)
	mkdir -p build
	calx build --release --target wasm32 timber.calx -o $@

build/integration: integration.calx
	mkdir -p build/rig
	cp -R $(CALCITE)/src $(CALCITE)/calx.toml build/rig/
	ln -sfn $(CALCITE)/bench build/rig/bench
	cp $< build/rig/src/test/timber_local.calx
	cd build/rig && calx build --release src/test/timber_local.calx -o ../integration

.PHONY: test
test: build/Timber-0.2.0.calcite build/integration
	@set -eu; tmp=$$(mktemp -d "$(CURDIR)/build/test.XXXXXX"); \
	trap 'rm -rf "$$tmp"' EXIT; \
	mkdir -p "$$tmp/plugins/timber"; \
	cp build/Timber-0.2.0.calcite "$$tmp/plugins/timber.calcite"; \
	cp capabilities.example.toml "$$tmp/plugins/capabilities.toml"; \
	cd "$(CALCITE)"; TIMBER_TEST_DIR="$$tmp" "$(CURDIR)/build/integration"; \
	echo 'apple_percent = 100' > "$$tmp/plugins/timber/config.toml"; \
	APPLES=1 TIMBER_TEST_DIR="$$tmp" "$(CURDIR)/build/integration"; \
	echo 'max_logs = 5' > "$$tmp/plugins/timber/config.toml"; \
	LIMIT=1 TIMBER_TEST_DIR="$$tmp" "$(CURDIR)/build/integration"; \
	echo 'reserve_durability = 1559' > "$$tmp/plugins/timber/config.toml"; \
	RESERVE=1 TIMBER_TEST_DIR="$$tmp" "$(CURDIR)/build/integration"; \
	echo 'preview = false' > "$$tmp/plugins/timber/config.toml"; \
	OFF=1 TIMBER_TEST_DIR="$$tmp" "$(CURDIR)/build/integration"

SERVER ?= $(CALCITE)/build/server/calcite
build/Timber-0.2.0.calcite: build/timber.wasm plugin.toml
	mkdir -p build/Timber-0.2.0
	cp plugin.toml build/Timber-0.2.0/
	cp $< build/Timber-0.2.0/plugin.wasm
	$(SERVER) --pack-plugin build/Timber-0.2.0
