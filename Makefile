# Makefile — DropToKnowledge
#
# Usage:
#   make get        Install / refresh packages
#   make gen        Run build_runner (freezed + Riverpod codegen)
#   make analyze    Static analysis + format check
#   make fmt        Auto-format all Dart source files
#   make test       Run the full test suite with coverage
#   make build-apk  Build a debug APK
#   make build-ios  Build an iOS debug app (macOS only)
#   make clean      Remove all build artefacts
#   make setup      Full first-time project setup (get + gen)

.PHONY: get gen analyze fmt test build-apk build-ios clean setup

FLUTTER ?= flutter
DART    ?= dart

# ── Dependency management ─────────────────────────────────────────────────────

get:
	$(FLUTTER) pub get

# ── Code generation ───────────────────────────────────────────────────────────

gen:
	$(DART) run build_runner build --delete-conflicting-outputs

gen-watch:
	$(DART) run build_runner watch --delete-conflicting-outputs

# ── Code quality ──────────────────────────────────────────────────────────────

analyze:
	$(FLUTTER) analyze --fatal-infos --fatal-warnings

fmt:
	$(DART) format .

fmt-check:
	$(DART) format --output=none --set-exit-if-changed .

# ── Testing ───────────────────────────────────────────────────────────────────

test:
	$(FLUTTER) test --coverage

test-watch:
	$(FLUTTER) test --coverage --reporter expanded

# Generate an HTML coverage report (requires lcov: `brew install lcov` / `apt install lcov`)
coverage-html: test
	genhtml coverage/lcov.info -o coverage/html
	@echo "Report generated at coverage/html/index.html"

# Run only unit tests (domain + data layers — no Flutter engine needed)
test-unit:
	$(FLUTTER) test test/domain/ test/data/ test/application/ --coverage

# Run only widget tests
test-widget:
	$(FLUTTER) test test/widget/ --coverage

# ── Build ─────────────────────────────────────────────────────────────────────

build-apk:
	$(FLUTTER) build apk --debug

build-apk-release:
	$(FLUTTER) build apk --release

build-aab:
	$(FLUTTER) build appbundle --release

build-ios:
	$(FLUTTER) build ios --debug --no-codesign

build-ios-release:
	$(FLUTTER) build ios --release

# ── Housekeeping ──────────────────────────────────────────────────────────────

clean:
	$(FLUTTER) clean
	rm -rf coverage/

# Remove only the generated freezed / build_runner files.
clean-gen:
	find lib -name '*.freezed.dart' -delete
	find lib -name '*.g.dart' -delete
	find lib -name '*.gr.dart' -delete

# ── First-time setup ──────────────────────────────────────────────────────────

setup: get gen
	@echo "\n✓ DropToKnowledge is ready. Run 'flutter run' to start."
