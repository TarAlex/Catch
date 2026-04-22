import 'package:flutter/material.dart';

/// Design-token color palette.
///
/// Mirrors the existing PWA dark theme (#0F0F1A base).
/// All semantic roles are defined here so the rest of the codebase
/// only references [AppColors], never raw hex strings.
abstract final class AppColors {
  AppColors._();

  // ── Background ───────────────────────────────────────────────────────────
  static const Color backgroundPrimary = Color(0xFF0F0F1A);
  static const Color backgroundSecondary = Color(0xFF171727);
  static const Color backgroundElevated = Color(0xFF1F1F33);
  static const Color backgroundCard = Color(0xFF1A1A2E);

  // ── Surface / border ────────────────────────────────────────────────────
  static const Color surfaceBorder = Color(0xFF2A2A45);
  static const Color surfaceBorderSubtle = Color(0xFF1E1E36);
  static const Color divider = Color(0xFF252540);

  // ── Text ────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF0F0FF);
  static const Color textSecondary = Color(0xFFAAABCC);
  static const Color textTertiary = Color(0xFF666888);
  static const Color textDisabled = Color(0xFF404060);

  // ── Accent / brand ───────────────────────────────────────────────────────
  static const Color accent = Color(0xFF6C63FF);
  static const Color accentMuted = Color(0xFF3D3870);
  static const Color accentContainer = Color(0xFF1E1B4B);

  // ── Semantic states ──────────────────────────────────────────────────────
  static const Color success = Color(0xFF4CAF82);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFEF5350);

  // ── Item-type badge colors ───────────────────────────────────────────────
  static const Color typeUrl = Color(0xFF4FC3F7);
  static const Color typeNote = Color(0xFFA5D6A7);
  static const Color typeImage = Color(0xFFCE93D8);
  static const Color typeDocument = Color(0xFFFFCC80);
  static const Color typeAudio = Color(0xFFF48FB1);
  static const Color typeVideo = Color(0xFF80DEEA);
  static const Color typeUnknown = Color(0xFF90A4AE);
}
