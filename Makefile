HANDBOOK := ./bin/lilac-handbook
PAGE ?= chroma
READER ?= user

.PHONY: test lint snapshot check integration preview export show browser-test handbook-lint handbook-snapshot test-handbook handbook-preview handbook-export
test:
	$(HANDBOOK) test
lint handbook-lint:
	$(HANDBOOK) lint
snapshot handbook-snapshot:
	$(HANDBOOK) snapshot
check:
	$(HANDBOOK) check
integration test-handbook: test
	$(HANDBOOK) integration
	sbcl --noinform --no-sysinit --no-userinit --script examples/window-tour.lisp
	sbcl --noinform --no-sysinit --no-userinit --script examples/two-windows.lisp
.PHONY: emulator-test edition-test edition
emulator-test: export REQUIRE_SAMEBOY = 1
emulator-test: integration
	python3 examples/studio_probe.py --generix "$${GENERIX_DIR:-../generix}"
	python3 examples/studio_probe.py --generix "$${GENERIX_DIR:-../generix}" --tap
	python3 examples/studio_probe.py --generix "$${GENERIX_DIR:-../generix}" --watch
	python3 examples/studio_probe.py --generix "$${GENERIX_DIR:-../generix}" --watch --tap
preview handbook-preview:
	$(HANDBOOK) preview
handbook-export export:
	$(HANDBOOK) export
show:
	$(HANDBOOK) show "$(PAGE)" --reader "$(READER)"
browser-test: preview
	node tests/browser.mjs
edition-test: browser-test
	node tests/edition.mjs
edition: edition-test
	cp build/CHROMA.md examples/CHROMA.md
	cp build/index.html examples/chroma.html
	cp build/anatomy.png examples/reader.png
