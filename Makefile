.PHONY: test

test:
	nvim --headless --noplugin -u test/init.lua -c "lua require(\"plenary.busted\").run(\"$(FILE)\")"
