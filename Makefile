.PHONY: test deps format lint clean

TESTS_DIR   := .tests
PLENARY_DIR := $(TESTS_DIR)/plenary.nvim
# Run a single spec with: make test FILE=test/spairs/setup_spec.lua
FILE        ?= test

test: deps
	nvim --headless --noplugin -u test/minimal_init.lua \
		-c "PlenaryBustedDirectory $(FILE) { minimal_init = 'test/minimal_init.lua', sequential = true }"

deps: $(PLENARY_DIR)

$(PLENARY_DIR):
	git clone --depth 1 https://github.com/nvim-lua/plenary.nvim $(PLENARY_DIR)

format:
	stylua lua plugin test

lint:
	stylua --check lua plugin test

clean:
	rm -rf $(TESTS_DIR)
