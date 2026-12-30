import 'package:flutter/material.dart';

/// Design System "Posyandu Kader+" (Modern Soft-Pastel Clean UI)
/// Mengacu pada `posyandu_kader_design_system.md`:
/// - Kanvas bersih: Pure White (#FFFFFF) & Ultra-Light Cool Grey (#F7F8FC)
/// - Teks & CTA Utama: Deep Charcoal Ink (#1A1D26)
/// - Aksen Pastel: Blush Pink (#FFD6EA–#FFBFE0), Periwinkle Blue (#B8D0FF–#D9E6FF),
///   Fresh Pastel Lime (#D9F7A6–#EAFBD0)
class AppColors {
  // === Canonical Stitch Design System Tokens ===
  static const Color primary = Color(0xFF1A1D26);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFFFFD6EA);
  static const Color onSecondary = Color(0xFF1A1D26);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1A1D26);
  static const Color surfaceSubtle = Color(0xFFF7F8FC);
  static const Color onSurfaceSubtle = Color(0xFF1A1D26);
  static const Color surfaceInput = Color(0xFFF5F6FA);
  static const Color onSurfaceInput = Color(0xFF1A1D26);
  static const Color surfaceCard = Color(0xFFF8F9FC);
  static const Color onSurfaceCard = Color(0xFF1A1D26);
  static const Color onSurfaceMuted = Color(0xFF5A6072);
  static const Color slateMuted = Color(0xFF7D8496);

  // Pastel Brand & Category Gradients
  static const Color blushPink = Color(0xFFFFD6EA);
  static const Color blushPinkDeep = Color(0xFFFFBFE0);
  static const Color blushPinkSoft = Color(0xFFFFF0F7);
  static const Color onBlush = Color(0xFF1A1D26);

  static const Color periwinkleStart = Color(0xFFB8D0FF);
  static const Color periwinkleEnd = Color(0xFFD9E6FF);
  static const Color onPeriwinkle = Color(0xFF1A1D26);

  static const Color limeStart = Color(0xFFD9F7A6);
  static const Color limeEnd = Color(0xFFEAFBD0);
  static const Color onLime = Color(0xFF1A1D26);

  // Borders & Outlines
  static const Color outline = Color(0xFFE5E8F0);
  static const Color outlineSubtle = Color(0xFFEEF0F6);

  // Semantic Status Tokens
  static const Color success = Color(0xFF1F7A4C);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFE2F7EC);
  static const Color onSuccessContainer = Color(0xFF0F4D2E);

  static const Color warning = Color(0xFF9A5B00);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFFF3D6);
  static const Color onWarningContainer = Color(0xFF663C00);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF410002);

  // === Shared Gradients & Shadows ===
  static const LinearGradient blushGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [blushPink, blushPinkDeep],
  );

  static const LinearGradient blushHeaderGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [blushPink, blushPinkDeep],
  );

  static const LinearGradient periwinkleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [periwinkleStart, periwinkleEnd],
  );

  static const LinearGradient limeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [limeStart, limeEnd],
  );

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.06),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  // === Mapped Legacy Tokens (untuk kompatibilitas bertahap antar fase) ===
  static const Color softPink = blushPinkSoft;
  static const Color softPinkDark = Color(0xFFC2185B);
  static const Color softPinkBorder = blushPink;

  static const Color softYellow = warningContainer;
  static const Color softYellowVanilla = Color(0xFFFFF8E1);
  static const Color softYellowDark = warning;
  static const Color softYellowBorder = Color(0xFFFFE6A7);

  static const Color softPurple = Color(0xFFF1EBFF);
  static const Color softPurpleDark = Color(0xFF5E35B1);
  static const Color softPurpleBorder = Color(0xFFDFD2FF);

  static const Color softBlue = periwinkleEnd;
  static const Color softBlueDark = Color(0xFF1E56A0);
  static const Color softBlueBorder = periwinkleStart;

  static const Color limePastel = limeEnd;
  static const Color limePastelDark = success;
  static const Color limePastelBorder = limeStart;

  static const Color background = surface;
  static const Color scaffoldBg = surface;
  static const Color surfaceWhite = surface;
  static const Color inputFill = surfaceInput;
  static const Color borderSubtle = outlineSubtle;
  static const Color borderCard = outline;

  static const Color badgePendingBg = errorContainer;
  static const Color badgePendingText = error;

  static const Color sesiPagiBg = successContainer;
  static const Color sesiPagiText = onSuccessContainer;

  static const Color cardHadirSoftBg = periwinkleEnd;
  static const Color cardHadirSoftText = onPeriwinkle;

  static const Color cardRisikoSoftBg = blushPinkSoft;
  static const Color cardRisikoSoftText = onBlush;

  static const Color progressTargetFill = blushPinkDeep;
  static const Color progressTargetTrack = outlineSubtle;

  static const Color btnScanQrBg = blushPinkSoft;
  static const Color btnScanQrText = primary;

  static const Color btnDaftarTamuBg = periwinkleEnd;
  static const Color btnDaftarTamuText = primary;

  static const Color navActiveBg = blushPinkSoft;
  static const Color navActiveIcon = primary;
  static const Color navInactive = slateMuted;

  static const Color textPrimary = onSurface;
  static const Color darkSlate = onSurface;
  static const Color textSecondary = onSurfaceMuted;
  static const Color textMuted = slateMuted;
  static const Color darkTeal = success;
  static const Color darkTealDeep = onSuccessContainer;

  static const Color statusNormal = successContainer;
  static const Color statusNormalDark = success;
  static const Color statusWaspada = warningContainer;
  static const Color statusWaspadaDark = warning;
  static const Color statusBahaya = errorContainer;
  static const Color statusBahayaDark = error;
  static const Color statusInfo = periwinkleEnd;
  static const Color statusInfoDark = Color(0xFF1E56A0);
  static const Color alertRed = Color(0xFFE57373);
  static const Color alertBg = errorContainer;
  static const Color alertBorder = Color(0xFFFFB4AB);
  static const Color redAccent = error;

  // Aliases & Kompatibilitas Sistem
  static const Color butterYellow = softYellow;
  static const Color butterYellowDark = softYellowDark;
  static const Color butterYellowBorder = softYellowBorder;
  static const Color babyYellow = softYellow;
  static const Color babyYellowDark = softYellowDark;
  static const Color babyYellowBorder = softYellowBorder;
  static const Color babyYellowLight = softYellow;
  static const Color kuningHangat = softYellow;
  static const Color kuningDark = softYellowDark;

  static const Color softLavender = softPurple;
  static const Color softLavenderDark = softPurpleDark;
  static const Color softLavenderBorder = softPurpleBorder;
  static const Color babyLavender = softPurple;
  static const Color babyLavenderDark = softPurpleDark;
  static const Color babyLavenderBorder = softPurpleBorder;
  static const Color babyLavenderLight = softPurple;
  static const Color unguLavender = softPurple;
  static const Color lavenderDark = softPurpleDark;

  static const Color babyBlue = softBlue;
  static const Color babyBlueDark = softBlueDark;
  static const Color babyBlueBorder = softBlueBorder;
  static const Color cyanPastel = softBlue;
  static const Color pastelCyan = softBlue;
  static const Color softCyan = softBlue;
  static const Color cyanDark = softBlueDark;

  static const Color babyPink = softPink;
  static const Color babyPinkDark = softPinkDark;
  static const Color babyPinkBorder = softPinkBorder;
  static const Color babyPinkLight = softPink;
  static const Color pinkUtama = softPinkDark;
  static const Color pinkMuda = softPink;
  static const Color pinkPrimary = softPinkDark;
  static const Color pinkPastel = softPink;
  static const Color pinkDark = softPinkDark;
  static const Color pinkPucat = surfaceSubtle;

  static const Color babyMint = limePastel;
  static const Color babyMintDark = limePastelDark;
  static const Color babyMintBorder = limePastelBorder;
  static const Color babyMintLight = limePastel;
  static const Color mintLembut = limePastel;
  static const Color softMint = limePastel;
  static const Color softSlate = surfaceInput;
  static const Color limeLight = limePastel;
  static const Color limeDark = limePastelDark;
  static const Color peach = Color(0xFFFFE0B2);
  static const Color primaryTealLight = limePastel;
  static const Color primaryTeal = limePastelDark;

  // Getters Semantik
  static Color get cardRisiko => surface;
  static Color get cardHadir => surface;
  static Color get cardLintasWilayah => surface;
  static Color get cardPencarianNik => surface;
  static Color get cardPesan => surface;
  static Color get cardJadwal => surface;
  static Color get cardBinaan => surface;
  static Color get cardApresiasi => surface;
  static Color get cardDefault => surface;
  static Color get cardBorder => outlineSubtle;
  static Color get qrButton => primary;

  // Ikon Pasien
  static Color get iconBalitaBg => blushPinkSoft;
  static Color get iconBalitaFg => primary;
  static Color get iconBumilBg => periwinkleEnd;
  static Color get iconBumilFg => primary;
  static Color get iconLansiaBg => limeEnd;
  static Color get iconLansiaFg => primary;

  static Color get pinkShade50 => softPink;
  static Color get cyanShade50 => softBlue;
  static Color get greenShade50 => limePastel;
  static Color get greyShade50 => surfaceSubtle;
  static Color get pinkShade100 => softPinkBorder;
  static Color get amberShade50 => softYellow;
  static Color get purpleShade50 => softPurple;
  static Color get orangeShade50 => peach;
  static Color get tealShade50 => limePastel;
}

typedef AppThemeColors = AppColors;
