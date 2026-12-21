HANDBOOK := ./bin/lilac-handbook
PAGE ?= inside-generix
READER ?= user
export REV

.PHONY: test lint snapshot check integration preview export show browser-test handbook-lint handbook-snapshot test-handbook handbook-preview handbook-export
test:
	$(HANDBOOK) test
.PHONY: drift drift-os drift-repo drift-all verify-roots verify-published
verify-roots:
	$(HANDBOOK) verify-roots
verify-published:
	$(HANDBOOK) verify-roots --published
drift-repo:
	$(HANDBOOK) $@ "$(REPO)" $${REV:+"$$REV"}
drift drift-os drift-all:
	$(HANDBOOK) $@ $${REV:+"$$REV"}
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
	mkdir -p build/figures
	cp examples/figures/*.png build/figures/
VOLUMES = desktop workbench apps sessions system build chroma
.PHONY: $(addsuffix -preview,$(VOLUMES)) $(addsuffix -test,$(VOLUMES))
$(addsuffix -preview,$(VOLUMES)): %-preview:
	$(HANDBOOK) preview $*
	mkdir -p build/figures
	cp examples/figures/*.png build/figures/
$(addsuffix -test,$(VOLUMES)): %-test: test
	$(HANDBOOK) integration $*
system-test: system-offline
.PHONY: system-offline companion-test trace-login
trace-login:
	sbcl --noinform --no-sysinit --no-userinit --script examples/login-trace.lisp
system-offline:
	sbcl --noinform --no-sysinit --no-userinit --script tests/system-offline.lisp
	sbcl --noinform --no-sysinit --no-userinit --script tests/definitions.lisp
	sbcl --noinform --no-sysinit --no-userinit --script tests/login.lisp
	sbcl --noinform --no-sysinit --no-userinit --script tests/next-login.lisp
	sbcl --noinform --no-sysinit --no-userinit --script tests/builder.lisp
companion-test:
	LP_NUM_THREADS=2 LIBGL_ALWAYS_SOFTWARE=1 EGL_PLATFORM=surfaceless \
	  sbcl --noinform --no-sysinit --no-userinit --script tests/companions.lisp
	sbcl --noinform --no-sysinit --no-userinit --script tests/shell-state.lisp
.PHONY: desktop-smoke scenes-test world-test packaged-test check-staged try-desktop try-train try-writers try-routing try-read try-rescue try-jobs
try-rescue:
	python3 tests/rescue.py
try-jobs:
	python3 tests/jobs.py
try-read:
	python3 tests/terminal-read.py
try-routing:
	python3 examples/try-writers.py --routing
try-writers:
	python3 examples/try-writers.py
try-train:
	sh examples/try-train.sh
try-desktop:
	sh examples/try-desktop.sh
desktop-smoke:
	sh tests/workspace.sh
scenes-test: preview
	GENERIX_HANDBOOK_DIR="$(CURDIR)/build" sh tests/workspace.sh scenes
world-test:
	$(MAKE) -C "$${GENERIX_DIR:-../generix}" -j1 test-world test-world-workbench
check-staged:
	python3 -B src/staged.py "$(EDITION)" "$${GENERIX_DIR:-../generix}/handbook"
packaged-test:
	python3 -B src/staged.py "$(EDITION)" "$${LILAC_OS_DIR:-../lilac-os}/build/gen-001/handbook"
	EDITION="$(EDITION)" sbcl --noinform --no-sysinit --no-userinit --script tests/packaged.lisp
handbook-export export:
	$(HANDBOOK) export
show:
	$(HANDBOOK) show "$(PAGE)" --reader "$(READER)"
browser-test: preview
	node tests/browser.mjs
.PHONY: epub pdf reading-test
EDITION ?= examples
epub:
	python3 src/reading.py epub --edition "$(EDITION)"
pdf:
	python3 src/reading.py print --edition "$(EDITION)"
	node tests/print.mjs
reading-test: epub pdf
	python3 tests/reading.py --edition "$(EDITION)"
.PHONY: commands-test refresh-commands
refresh-commands:
	python3 src/commands.py --write
commands-test:
	python3 src/commands.py
	python3 -B tests/commands.py
.NOTPARALLEL: edition-test
edition-test: verify-roots commands-test browser-test
	python3 tests/roots.py
	python3 tests/staged.py
	$(MAKE) -j1 reading-test EDITION=build
	node tests/edition.mjs
edition: edition-test
	@set -e; for volume in $(VOLUMES); do \
	    name=$$(printf '%s' "$$volume" | tr 'a-z' 'A-Z'); \
	    cp "build/$$name.md" "examples/$$name.md"; \
	done
	cp build/index.html examples/handbook.html
	cp build/handbook.json examples/handbook.json
	cp build/REFERENCE.md examples/REFERENCE.md
	cmp build/handbook.json examples/handbook.json
	cp build/chroma.html examples/chroma.html
	cp build/Generix-Handbook.epub examples/Generix-Handbook.epub
	cp build/evidence.sexp evidence.sexp

.PHONY: mcp mcp-test
mcp:
	mkdir -p build
	cd mcp && CGO_ENABLED=0 go build -trimpath -o ../build/lilac-handbook-mcp .
mcp-test: EDITION = build
mcp-test: mcp
	cd mcp && go test ./...
	python3 tests/handbook_mcp.py $(wildcard $(EDITION)/handbook.json)
