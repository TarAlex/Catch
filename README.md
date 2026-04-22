# DropToKnowledge — Flutter

An **offline-first universal knowledge inbox** for Android (primary) and iOS (secondary).

Share any URL, text, image, document, or audio from any app → it lands in a structured local database and can be synced to a Markdown vault in a folder of your choice.

---

## Architecture

```
lib/
├── core/               Pure utilities — no Flutter, no framework
│   ├── constants/      AppConstants, VaultConstants
│   ├── errors/         AppException hierarchy, Failure sealed class
│   ├── theme/          AppColors (design tokens), AppTheme (Material 3)
│   └── utils/          FileUtils, UuidGenerator
│
├── domain/             Business rules — pure Dart
│   ├── entities/       InboxItem (freezed), VaultConfig (freezed)
│   ├── enums/          ItemType (with MIME inference + vault routing)
│   └── repositories/   InboxRepository, VaultRepository (interfaces)
│
├── data/               Infrastructure — SQLite, SAF, SharedPrefs
│   ├── datasources/
│   │   ├── local/      DatabaseHelper (singleton), InboxLocalDatasource
│   │   └── storage/    VaultStorageDatasource (SAF / dart:io)
│   ├── models/         InboxItemModel (SQLite ↔ Entity)
│   └── repositories/   InboxRepositoryImpl, VaultRepositoryImpl
│
├── application/        State management — Riverpod
│   ├── providers/      core_providers, inbox_providers, vault_providers
│   └── controllers/    ShareHandlerController
│
└── presentation/       Flutter widgets
    ├── router/         GoRouter (shell route, adaptive nav)
    ├── pages/          InboxPage, ItemDetailPage, SettingsPage
    └── widgets/        TypeBadge, FilterBar, ItemCard, TagEditor, MediaPreviewWidget, …
```

**Dependency rule:** arrows point inward only.
`Presentation → Application → Domain ← Data`

---

## Getting started

### Prerequisites

| Tool | Minimum version |
|------|----------------|
| Flutter | 3.22+ (stable channel) |
| Dart | 3.3+ |
| Android SDK | API 24+ device or emulator |
| Xcode | 15+ (for iOS builds) |

### 1 — Clone and install dependencies

```bash
git clone https://github.com/your-org/drop_to_knowledge.git
cd drop_to_knowledge
flutter pub get
```

### 2 — Generate freezed + Riverpod code

The two domain entities (`InboxItem`, `VaultConfig`) use `freezed` for
immutability and value equality. Run the code generator once before building:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Re-run after any change to an `@freezed` class.

### 3 — Run on Android

```bash
flutter run -d <your-android-device-id>
```

The first launch will request permission to choose a vault folder via the
Android folder picker (Storage Access Framework). The permission is
persisted indefinitely — the app will not ask again unless the user
clears app data.

### 4 — Run on iOS

```bash
open ios/Runner.xcworkspace   # open in Xcode first to configure signing
flutter run -d <your-ios-device-id>
```

> On iOS, the vault is stored in the app's Documents directory
> (visible in the Files app under "On My iPhone / DropToKnowledge").
> The folder picker is not shown on iOS.

---

## Running tests

```bash
# All unit tests
flutter test

# With coverage report
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html

# Single test file
flutter test test/domain/inbox_item_test.dart
```

### Test structure

| File | What it tests |
|------|--------------|
| `test/domain/inbox_item_test.dart` | Entity derived getters, copyWith, equality |
| `test/domain/item_type_test.dart` | MIME inference, vault directory routing, serialisation |
| `test/data/inbox_item_model_test.dart` | SQLite row ↔ model ↔ entity roundtrips |
| `test/data/file_utils_test.dart` | Filename generation, MIME predicates, `buildFrontmatter` |
| `test/application/inbox_providers_test.dart` | Riverpod providers with a `FakeInboxRepository` |

---

## Key dependencies

| Package | Role |
|---------|------|
| `flutter_riverpod` | State management |
| `go_router` | Declarative navigation + shell route |
| `sqflite` | Local SQLite database (WAL mode) |
| `shared_storage` | Android SAF — persistent folder permission |
| `receive_sharing_intent` | System share sheet integration |
| `flutter_local_notifications` | "Item saved" feedback notification |
| `freezed` | Immutable domain entities with value equality |
| `path_provider` | Internal cache directory access |
| `url_launcher` | Open URLs in the default browser |
| `intl` | Date formatting |
| `mime` | MIME type inference from file extensions |

---

## Vault file format

Every saved item produces a Markdown file with YAML frontmatter:

```markdown
---
title: "Flutter — Build apps for any screen"
type: url
saved: 2024-06-15T14:30:05.000
tags: [flutter, mobile]
url: "https://flutter.dev"
comment: "Great intro for newcomers"
---

[Flutter — Build apps for any screen](https://flutter.dev)
```

Binary assets (images, PDFs, audio) are saved alongside their sidecar `.md`
file in the same vault subdirectory:

```
Vault/
  links/
    2024-06-15_14-30-05_<uuid>.md
  images/
    2024-06-15_15-00-00_<uuid>.jpg
    2024-06-15_15-00-00_<uuid>.md   ← metadata sidecar
  notes/
  documents/
  audio/
  video/
  misc/
```

---

## Next steps / roadmap

- [ ] **Background saves with WorkManager** — true zero-UI sharing when the app is fully closed
- [ ] **FTS5 full-text search** — replace LIKE-based search with SQLite FTS5 virtual table
- [ ] **Bulk operations** — multi-select in the inbox list (delete, tag, sync)
- [ ] **Vault browser** — read-back view of `.md` files directly from the vault folder
- [ ] **Widget / Quick-tile** — Android home-screen widget for one-tap capture
- [ ] **iOS Share Extension** — true background iOS sharing without launching the app
- [ ] **Export** — zip the vault folder from within the app
