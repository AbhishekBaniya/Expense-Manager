import 'dart:ui' as ui;

import 'package:flutter/material.dart' as flutter;

import 'colors.dart';
import 'dims.dart';

class AppTheme {
  AppTheme._();

  // ==================================================
  // LIGHT / DARK THEMES
  // ==================================================

  static flutter.ThemeData get light =>
      _buildTheme(ColorManager.light, flutter.Brightness.light);

  static flutter.ThemeData get dark =>
      _buildTheme(ColorManager.dark, flutter.Brightness.dark);

  // ==================================================
  // CENTRAL THEME BUILDER
  // ==================================================

  static flutter.ThemeData _buildTheme(
    AppPalette colors,
    flutter.Brightness brightness,
  ) {
    final scheme =
        flutter.ColorScheme.fromSeed(
          seedColor: colors.primary,
          brightness: brightness,
        ).copyWith(
          primary: colors.primary,
          onPrimary: colors.onPrimary,
          secondary: colors.secondary,
          onSecondary: colors.onPrimary,
          surface: colors.surface,
          onSurface: colors.textPrimary,
          error: colors.error,
          onError: colors.onPrimary,
          outline: colors.border,
          outlineVariant: colors.divider,
          primaryContainer: colors.elevated,
          onPrimaryContainer: colors.textPrimary,
          secondaryContainer: colors.card,
          onSecondaryContainer: colors.textPrimary,
          surfaceContainerHighest: colors.card,
        );

    return flutter.ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,

      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      cardColor: colors.card,
      dividerColor: colors.divider,

      fontFamily: 'Roboto',
      textTheme: _textTheme(colors),

      // APP BAR
      appBarTheme: flutter.AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: colors.background,
        elevation: Dim.elevationNone,
        centerTitle: false,
        titleTextStyle: _textStyle(
          colors.textPrimary,
          Dim.fontLarge,
          flutter.FontWeight.w700,
        ),
        iconTheme: flutter.IconThemeData(
          color: colors.textPrimary,
          size: Dim.iconMedium,
        ),
      ),

      // ICONS
      iconTheme: flutter.IconThemeData(
        color: colors.textSecondary,
        size: Dim.iconMedium,
      ),

      // CARDS
      cardTheme: flutter.CardThemeData(
        color: colors.card,
        surfaceTintColor: colors.card,
        elevation: Dim.elevationNone,
        margin: flutter.EdgeInsets.zero,
        shape: flutter.RoundedRectangleBorder(
          borderRadius: flutter.BorderRadius.circular(Dim.radiusLarge),
          side: flutter.BorderSide(color: colors.border, width: Dim.borderThin),
        ),
      ),

      // ELEVATED BUTTONS
      elevatedButtonTheme: flutter.ElevatedButtonThemeData(
        style: flutter.ButtonStyle(
          backgroundColor: flutter.WidgetStatePropertyAll(colors.primary),
          foregroundColor: flutter.WidgetStatePropertyAll(colors.onPrimary),
          elevation: flutter.WidgetStatePropertyAll(Dim.elevationNone),
          padding: flutter.WidgetStatePropertyAll(
            flutter.EdgeInsets.symmetric(
              horizontal: Dim.paddingLarge,
              vertical: Dim.paddingMedium,
            ),
          ),
          shape: flutter.WidgetStatePropertyAll(
            flutter.RoundedRectangleBorder(
              borderRadius: flutter.BorderRadius.circular(Dim.radiusMedium),
            ),
          ),
          textStyle: flutter.WidgetStatePropertyAll(
            _textStyle(
              colors.onPrimary,
              Dim.fontSmall,
              flutter.FontWeight.w600,
            ),
          ),
        ),
      ),

      // OUTLINED BUTTONS
      outlinedButtonTheme: flutter.OutlinedButtonThemeData(
        style: flutter.ButtonStyle(
          foregroundColor: flutter.WidgetStatePropertyAll(colors.primary),
          side: flutter.WidgetStatePropertyAll(
            flutter.BorderSide(color: colors.border),
          ),
          padding: flutter.WidgetStatePropertyAll(
            flutter.EdgeInsets.symmetric(
              horizontal: Dim.paddingLarge,
              vertical: Dim.paddingMedium,
            ),
          ),
          shape: flutter.WidgetStatePropertyAll(
            flutter.RoundedRectangleBorder(
              borderRadius: flutter.BorderRadius.circular(Dim.radiusMedium),
            ),
          ),
        ),
      ),

      // TEXT BUTTONS
      textButtonTheme: flutter.TextButtonThemeData(
        style: flutter.ButtonStyle(
          foregroundColor: flutter.WidgetStatePropertyAll(colors.primary),
          textStyle: flutter.WidgetStatePropertyAll(
            _textStyle(colors.primary, Dim.fontSmall, flutter.FontWeight.w600),
          ),
        ),
      ),

      // INPUT FIELDS
      inputDecorationTheme: flutter.InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: flutter.EdgeInsets.symmetric(
          horizontal: Dim.paddingMedium,
          vertical: Dim.paddingMedium,
        ),
        hintStyle: _textStyle(colors.textMuted, Dim.fontSmall),
        labelStyle: _textStyle(colors.textSecondary, Dim.fontSmall),
        prefixIconColor: colors.textSecondary,
        suffixIconColor: colors.textSecondary,
        border: _inputBorder(colors),
        enabledBorder: _inputBorder(colors),
        focusedBorder: _inputBorder(
          colors,
          color: colors.primary,
          width: Dim.borderThick,
        ),
        errorBorder: _inputBorder(colors, color: colors.error),
        focusedErrorBorder: _inputBorder(
          colors,
          color: colors.error,
          width: Dim.borderThick,
        ),
      ),

      // CHECKBOX
      checkboxTheme: flutter.CheckboxThemeData(
        fillColor: flutter.WidgetStateProperty.resolveWith(
          (states) => states.contains(flutter.WidgetState.selected)
              ? colors.primary
              : colors.surface,
        ),
        checkColor: flutter.WidgetStatePropertyAll(colors.onPrimary),
        side: flutter.BorderSide(color: colors.border),
        shape: flutter.RoundedRectangleBorder(
          borderRadius: flutter.BorderRadius.circular(
            Dim.radiusSmall / Dim.doubleTwo,
          ),
        ),
      ),

      // RADIO
      radioTheme: flutter.RadioThemeData(
        fillColor: flutter.WidgetStateProperty.resolveWith(
          (states) => states.contains(flutter.WidgetState.selected)
              ? colors.primary
              : colors.textMuted,
        ),
      ),

      // SWITCH
      switchTheme: flutter.SwitchThemeData(
        trackColor: flutter.WidgetStateProperty.resolveWith(
          (states) => states.contains(flutter.WidgetState.selected)
              ? colors.secondary
              : colors.divider,
        ),
        thumbColor: flutter.WidgetStatePropertyAll(colors.elevated),
      ),

      // CHIPS
      chipTheme: flutter.ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.primary,
        disabledColor: colors.disabled,
        secondarySelectedColor: colors.secondary,
        labelStyle: _textStyle(colors.textPrimary, Dim.fontSmall),
        side: flutter.BorderSide(color: colors.border),
        shape: flutter.RoundedRectangleBorder(
          borderRadius: flutter.BorderRadius.circular(Dim.radiusSmall),
        ),
      ),

      // DIVIDERS
      dividerTheme: flutter.DividerThemeData(
        color: colors.divider,
        thickness: Dim.borderThin,
        space: Dim.spacingSmall,
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBarTheme: flutter.BottomNavigationBarThemeData(
        backgroundColor: colors.surface,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.textMuted,
        elevation: Dim.elevationNone,
        type: flutter.BottomNavigationBarType.fixed,
        selectedLabelStyle: _textStyle(
          colors.primary,
          Dim.fontCaption,
          flutter.FontWeight.w600,
        ),
        unselectedLabelStyle: _textStyle(colors.textMuted, Dim.fontCaption),
      ),

      // MATERIAL 3 NAVIGATION
      navigationBarTheme: flutter.NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primary.withValues(alpha: Dim.opacitySoft),
        elevation: Dim.elevationNone,
        height: Dim.paddingLarge * Dim.doubleThree,
        labelTextStyle: flutter.WidgetStatePropertyAll(
          _textStyle(colors.textSecondary, Dim.fontCaption),
        ),
        iconTheme: flutter.WidgetStateProperty.resolveWith(
          (states) => flutter.IconThemeData(
            color: states.contains(flutter.WidgetState.selected)
                ? colors.primary
                : colors.textMuted,
          ),
        ),
      ),

      // FLOATING ACTION BUTTON
      floatingActionButtonTheme: flutter.FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: Dim.elevationMedium,
        shape: flutter.RoundedRectangleBorder(
          borderRadius: flutter.BorderRadius.circular(Dim.radiusMedium),
        ),
      ),

      // SNACKBAR
      snackBarTheme: flutter.SnackBarThemeData(
        backgroundColor: colors.elevated,
        contentTextStyle: _textStyle(colors.textPrimary),
        behavior: flutter.SnackBarBehavior.floating,
        elevation: Dim.elevationMedium,
        shape: flutter.RoundedRectangleBorder(
          borderRadius: flutter.BorderRadius.circular(Dim.radiusMedium),
        ),
      ),

      // DIALOG
      dialogTheme: flutter.DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: colors.surface,
        elevation: Dim.elevationNone,
        shape: flutter.RoundedRectangleBorder(
          borderRadius: flutter.BorderRadius.circular(Dim.radiusLarge),
        ),
        titleTextStyle: _textStyle(
          colors.textPrimary,
          Dim.fontLarge,
          flutter.FontWeight.w700,
        ),
        contentTextStyle: _textStyle(colors.textSecondary, Dim.fontSmall),
      ),

      // BOTTOM SHEET
      bottomSheetTheme: flutter.BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: colors.surface,
        elevation: Dim.elevationNone,
        shape: flutter.RoundedRectangleBorder(
          borderRadius: flutter.BorderRadius.vertical(
            top: flutter.Radius.circular(Dim.radiusXLarge),
          ),
        ),
      ),

      // POPUP MENU
      popupMenuTheme: flutter.PopupMenuThemeData(
        color: colors.elevated,
        elevation: Dim.elevationMedium,
        textStyle: _textStyle(colors.textPrimary),
        shape: flutter.RoundedRectangleBorder(
          borderRadius: flutter.BorderRadius.circular(Dim.radiusMedium),
        ),
      ),

      // DROPDOWN
      dropdownMenuTheme: flutter.DropdownMenuThemeData(
        textStyle: _textStyle(colors.textPrimary),
        inputDecorationTheme: flutter.InputDecorationTheme(
          filled: true,
          fillColor: colors.surface,
          border: _inputBorder(colors),
          enabledBorder: _inputBorder(colors),
          focusedBorder: _inputBorder(colors, color: colors.primary),
        ),
      ),

      // LIST TILE
      listTileTheme: flutter.ListTileThemeData(
        iconColor: colors.textSecondary,
        textColor: colors.textPrimary,
        tileColor: colors.surface,
        contentPadding: flutter.EdgeInsets.symmetric(
          horizontal: Dim.paddingMedium,
          vertical: Dim.paddingSmall,
        ),
      ),

      // PROGRESS INDICATORS
      progressIndicatorTheme: flutter.ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.divider,
      ),

      // SLIDER
      sliderTheme: flutter.SliderThemeData(
        activeTrackColor: colors.primary,
        inactiveTrackColor: colors.divider,
        thumbColor: colors.primary,
        overlayColor: colors.primary.withValues(alpha: Dim.opacitySoft),
      ),

      // TOOLTIP
      tooltipTheme: flutter.TooltipThemeData(
        decoration: flutter.BoxDecoration(
          color: colors.elevated,
          borderRadius: flutter.BorderRadius.circular(Dim.radiusSmall),
        ),
        textStyle: _textStyle(colors.textPrimary),
      ),

      // BADGES
      badgeTheme: flutter.BadgeThemeData(
        backgroundColor: colors.primary,
        textColor: colors.onPrimary,
        textStyle: _textStyle(
          colors.onPrimary,
          Dim.fontCaption,
          flutter.FontWeight.w600,
        ),
      ),

      // SELECTION
      textSelectionTheme: flutter.TextSelectionThemeData(
        cursorColor: colors.primary,
        selectionColor: colors.primary.withValues(alpha: Dim.opacityMedium),
        selectionHandleColor: colors.primary,
      ),

      // SEMANTIC FINANCIAL COLORS
      extensions: [
        AppSemanticColors(
          income: colors.income,
          expense: colors.expense,
          warning: colors.warning,
          info: colors.info,
          success: colors.success,
        ),
      ],
    );
  }

  // ==================================================
  // TYPOGRAPHY
  // ==================================================

  static flutter.TextStyle _textStyle(
    flutter.Color color, [
    double? size,
    flutter.FontWeight weight = flutter.FontWeight.w400,
  ]) {
    return flutter.TextStyle(
      color: color,
      fontSize: size ?? Dim.fontMedium,
      fontWeight: weight,
      fontFamily: 'Roboto',
    );
  }

  static flutter.TextTheme _textTheme(AppPalette colors) {
    return flutter.TextTheme(
      displayLarge: _textStyle(
        colors.textPrimary,
        Dim.fontDisplay,
        flutter.FontWeight.w700,
      ),
      displayMedium: _textStyle(
        colors.textPrimary,
        Dim.fontHeading,
        flutter.FontWeight.w700,
      ),
      displaySmall: _textStyle(
        colors.textPrimary,
        Dim.fontLarge * Dim.doubleOne + Dim.doubleTwo,
        flutter.FontWeight.w600,
      ),
      headlineLarge: _textStyle(
        colors.textPrimary,
        Dim.fontHeading,
        flutter.FontWeight.w700,
      ),
      headlineMedium: _textStyle(
        colors.textPrimary,
        Dim.fontLarge,
        flutter.FontWeight.w600,
      ),
      headlineSmall: _textStyle(
        colors.textPrimary,
        Dim.fontMedium,
        flutter.FontWeight.w600,
      ),
      titleLarge: _textStyle(
        colors.textPrimary,
        Dim.fontLarge,
        flutter.FontWeight.w600,
      ),
      titleMedium: _textStyle(
        colors.textPrimary,
        Dim.fontMedium,
        flutter.FontWeight.w600,
      ),
      titleSmall: _textStyle(
        colors.textSecondary,
        Dim.fontSmall,
        flutter.FontWeight.w600,
      ),
      bodyLarge: _textStyle(colors.textPrimary, Dim.fontMedium),
      bodyMedium: _textStyle(colors.textSecondary, Dim.fontSmall),
      bodySmall: _textStyle(colors.textMuted, Dim.fontCaption),
      labelLarge: _textStyle(
        colors.textPrimary,
        Dim.fontSmall,
        flutter.FontWeight.w600,
      ),
      labelMedium: _textStyle(colors.textSecondary, Dim.fontCaption),
      labelSmall: _textStyle(colors.textMuted, Dim.fontCaption),
    );
  }

  // ==================================================
  // INPUT BORDER
  // ==================================================

  static flutter.InputBorder _inputBorder(
    AppPalette colors, {
    flutter.Color? color,
    double? width,
  }) {
    return flutter.OutlineInputBorder(
      borderRadius: flutter.BorderRadius.circular(Dim.radiusMedium),
      borderSide: flutter.BorderSide(
        color: color ?? colors.border,
        width: width ?? Dim.borderNormal,
      ),
    );
  }

  // ==================================================
  // NEUMORPHISM / SOFT UI
  // ==================================================

  /// Raised Neumorphic card.
  static flutter.Widget neumorphicCard({
    required flutter.BuildContext context,
    required flutter.Widget child,
    flutter.EdgeInsetsGeometry? padding,
  }) {
    final colors = palette(context);

    return flutter.Container(
      padding: padding ?? flutter.EdgeInsets.all(Dim.paddingMedium),
      decoration: flutter.BoxDecoration(
        color: colors.card,
        borderRadius: flutter.BorderRadius.circular(Dim.radiusLarge),
        border: flutter.Border.all(
          color: colors.border.withValues(alpha: Dim.opacitySubtle),
          width: Dim.borderThin,
        ),
        boxShadow: [
          flutter.BoxShadow(
            color: colors.shadowDark,
            offset: flutter.Offset(
              Dim.shadowOffsetMedium,
              Dim.shadowOffsetMedium,
            ),
            blurRadius: Dim.shadowBlurMedium,
          ),
          flutter.BoxShadow(
            color: colors.shadowLight,
            offset: flutter.Offset(
              -Dim.shadowOffsetMedium,
              -Dim.shadowOffsetMedium,
            ),
            blurRadius: Dim.shadowBlurMedium,
          ),
        ],
      ),
      child: child,
    );
  }

  /// Pressed / inset Neumorphic surface.
  static flutter.BoxDecoration neumorphicPressed(flutter.BuildContext context) {
    final colors = palette(context);

    return flutter.BoxDecoration(
      color: colors.background,
      borderRadius: flutter.BorderRadius.circular(Dim.radiusLarge),
      border: flutter.Border.all(color: colors.border, width: Dim.borderThin),
      boxShadow: [
        flutter.BoxShadow(
          color: colors.shadowDark.withValues(alpha: Dim.opacityMedium),
          offset: flutter.Offset(Dim.shadowOffsetSmall, Dim.shadowOffsetSmall),
          blurRadius: Dim.shadowBlurSmall,
        ),
        flutter.BoxShadow(
          color: colors.shadowLight.withValues(alpha: Dim.opacityMedium),
          offset: flutter.Offset(
            -Dim.shadowOffsetSmall,
            -Dim.shadowOffsetSmall,
          ),
          blurRadius: Dim.shadowBlurSmall,
        ),
      ],
    );
  }

  // ==================================================
  // GLASSMORPHISM
  // ==================================================

  /// Translucent glass panel with backdrop blur.
  ///
  /// Works best when placed over a gradient, image,
  /// chart, or other visible background content.
  static flutter.Widget glassPanel({
    required flutter.BuildContext context,
    required flutter.Widget child,
    flutter.EdgeInsetsGeometry? padding,
    double? blur,
  }) {
    final colors = palette(context);

    return flutter.ClipRRect(
      borderRadius: flutter.BorderRadius.circular(Dim.radiusLarge),
      child: flutter.BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: blur ?? Dim.glassBlurMedium,
          sigmaY: blur ?? Dim.glassBlurMedium,
        ),
        child: flutter.Container(
          padding: padding ?? flutter.EdgeInsets.all(Dim.paddingMedium),
          decoration: flutter.BoxDecoration(
            color: colors.elevated.withValues(alpha: Dim.opacityGlass),
            borderRadius: flutter.BorderRadius.circular(Dim.radiusLarge),
            border: flutter.Border.all(
              color: colors.shadowLight.withValues(alpha: Dim.opacityMedium),
              width: Dim.borderNormal,
            ),
            boxShadow: [
              flutter.BoxShadow(
                color: colors.shadowDark.withValues(alpha: Dim.opacitySubtle),
                blurRadius: Dim.shadowBlurMedium,
                offset: flutter.Offset(
                  Dim.shadowOffsetSmall,
                  Dim.shadowOffsetSmall,
                ),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  // ==================================================
  // PALETTE ACCESS
  // ==================================================

  static AppPalette palette(flutter.BuildContext context) {
    return flutter.Theme.of(context).brightness == flutter.Brightness.dark
        ? ColorManager.dark
        : ColorManager.light;
  }

  static AppSemanticColors semantic(flutter.BuildContext context) {
    return flutter.Theme.of(context).extension<AppSemanticColors>()!;
  }
}

// ======================================================
// FINANCIAL SEMANTIC THEME EXTENSION
// ======================================================

class AppSemanticColors extends flutter.ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.income,
    required this.expense,
    required this.warning,
    required this.info,
    required this.success,
  });

  final flutter.Color income;
  final flutter.Color expense;
  final flutter.Color warning;
  final flutter.Color info;
  final flutter.Color success;

  @override
  AppSemanticColors copyWith({
    flutter.Color? income,
    flutter.Color? expense,
    flutter.Color? warning,
    flutter.Color? info,
    flutter.Color? success,
  }) {
    return AppSemanticColors(
      income: income ?? this.income,
      expense: expense ?? this.expense,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      success: success ?? this.success,
    );
  }

  @override
  AppSemanticColors lerp(
    flutter.ThemeExtension<AppSemanticColors>? other,
    double t,
  ) {
    if (other is! AppSemanticColors) return this;

    return AppSemanticColors(
      income: flutter.Color.lerp(income, other.income, t)!,
      expense: flutter.Color.lerp(expense, other.expense, t)!,
      warning: flutter.Color.lerp(warning, other.warning, t)!,
      info: flutter.Color.lerp(info, other.info, t)!,
      success: flutter.Color.lerp(success, other.success, t)!,
    );
  }
}
