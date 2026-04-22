# ── Flutter ──────────────────────────────────────────────────────────────────
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.embedding.**

# ── SQLite / sqflite ─────────────────────────────────────────────────────────
-keep class net.sqlcipher.** { *; }
-keep class org.sqlite.** { *; }

# ── Kotlin Coroutines / Serialisation ────────────────────────────────────────
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep class kotlin.** { *; }
-keep class kotlinx.** { *; }
-dontwarn kotlinx.coroutines.**

# ── WorkManager (uncomment when used) ────────────────────────────────────────
# -keep class androidx.work.** { *; }

# ── shared_storage / SAF ─────────────────────────────────────────────────────
-keep class com.anggrayudi.storage.** { *; }

# ── receive_sharing_intent ────────────────────────────────────────────────────
-keep class com.kasem.** { *; }

# ── flutter_local_notifications ───────────────────────────────────────────────
-keep class com.dexterous.** { *; }

# ── General Android ──────────────────────────────────────────────────────────
-keepattributes Exceptions
-keepattributes InnerClasses
-keepattributes Signature
