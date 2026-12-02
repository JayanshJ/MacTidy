# MacTidy — build, test, and package (no Xcode required, CLT is enough).

APP := dist/MacTidy.app
ZIP := dist/MacTidy.app.zip
# The repo the in-app updater checks. Keep in sync with
# Sources/CoreKit/Support/UpdateChecker.swift.
GH_REPO := JayanshJ/MacTidy

# The Command Line Tools ship Swift Testing outside the default search
# paths. The -F flag must be global (not per-target in Package.swift):
# SwiftPM's synthesized test runner is a separate module whose
# `#if canImport(Testing)` silently compiles to a no-op without it.
CLT_FRAMEWORKS := $(wildcard /Library/Developer/CommandLineTools/Library/Developer/Frameworks)
TEST_FLAGS := $(if $(CLT_FRAMEWORKS),-Xswiftc -F -Xswiftc $(CLT_FRAMEWORKS),)

# Sign with the stable "MacTidy Signing" identity when it exists (create it
# once with `make cert`) so the Full Disk Access grant survives rebuilds;
# fall back to ad-hoc otherwise.
SIGN_IDENTITY := $(shell security find-identity -v -p codesigning 2>/dev/null | grep -q "MacTidy Signing" && echo "MacTidy Signing" || echo "-")

.PHONY: build test benchmark benchmark-scale app run cert clean release

# Empty for a normal build (this Mac's processor only). `make release` sets it
# to build both Apple Silicon and Intel in one binary.
BUILD_ARCHS :=

build:
	swift build -c release $(BUILD_ARCHS)

test:
	swift test $(TEST_FLAGS) $(TEST_ARGS)

benchmark:
	MACTIDY_BENCHMARK=1 $(MAKE) test TEST_ARGS="--filter DiskMapBenchmarkTests --no-parallel"

benchmark-scale:
	MACTIDY_SCALE_BENCHMARK=1 $(MAKE) test TEST_ARGS="--filter DiskMapScaleBenchmarkTests --no-parallel"

# Wrap the SwiftPM binary into a real .app bundle and ad-hoc sign it
# (codesign -s -). Never add the App Sandbox entitlement — it breaks
# the whole tool. Grant the app Full Disk Access on first run.
app: build
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp .build/release/MacTidy $(APP)/Contents/MacOS/MacTidy
	cp Support/Info.plist $(APP)/Contents/Info.plist
	cp Support/AppIcon.icns $(APP)/Contents/Resources/AppIcon.icns
	codesign --force --sign "$(SIGN_IDENTITY)" $(APP)
	@echo "Built $(APP) (signed: $(SIGN_IDENTITY))"

run: app
	open $(APP)

cert:
	./Support/make-signing-cert.sh

clean:
	swift package clean
	rm -rf dist

# Publish a GitHub Release the in-app updater can install. Builds + signs the
# app, zips it as MacTidy.app.zip (the asset name UpdateChecker looks for),
# and creates a release tagged vX.Y from the version in Info.plist.
#
# IMPORTANT: uses `ditto -c -k` (not `zip`) so that AppleDouble resource forks
# and extended attributes are preserved. The updater extracts with `ditto -x -k`
# and then runs `codesign -v`; a zip built with plain `zip -r` loses these
# attributes and the signature check fails ("sealed resource missing/invalid").
#
#   make release                # uses the version in Support/Info.plist
#   make release NOTES=path     # attach release notes from a file
#
# Requires `gh` installed and authenticated (`gh auth login`). The zip is
# built from the already-signed dist/MacTidy.app so what the updater
# downloads and verifies is exactly what ships.
#
# A release is universal, so the updater can install it on Intel Macs too.
# Every release build lands in the same .build folder, so the recipe refuses
# to publish if the binary it is about to zip is missing either architecture.
release: BUILD_ARCHS := --arch arm64 --arch x86_64
release: app
	@command -v gh >/dev/null 2>&1 || { echo "gh CLI not found — install from https://cli.github.com and run 'gh auth login'."; exit 1; }
	@{ lipo $(APP)/Contents/MacOS/MacTidy -verify_arch arm64 && lipo $(APP)/Contents/MacOS/MacTidy -verify_arch x86_64; } || { echo "$(APP) is not universal (arm64 + x86_64) — not releasing."; exit 1; }
	@V=$$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" Support/Info.plist); \
	TAG="v$$V"; \
	echo "Releasing $$TAG to $(GH_REPO)…"; \
	rm -f $(ZIP); \
	ditto -c -k --keepParent dist/MacTidy.app $(ZIP); \
	if [ -n "$(NOTES)" ] && [ -f "$(NOTES)" ]; then \
	  gh release create "$$TAG" $(ZIP) --repo $(GH_REPO) --title "MacTidy $$V" -F "$(NOTES)"; \
	else \
	  gh release create "$$TAG" $(ZIP) --repo $(GH_REPO) --title "MacTidy $$V" --generate-notes; \
	fi
	@echo "Released v$$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" Support/Info.plist). The in-app updater will pick it up on the next check."
