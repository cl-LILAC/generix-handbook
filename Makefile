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
preview handbook-preview:
	$(HANDBOOK) preview
handbook-export export:
	$(HANDBOOK) export
show:
	$(HANDBOOK) show "$(PAGE)" --reader "$(READER)"
browser-test: preview
	node tests/browser.mjs
