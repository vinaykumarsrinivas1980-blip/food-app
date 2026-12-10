/// Central security utility for configuration access and input sanitization.
class SecurityUtils {
  SecurityUtils._();

  static String? _runtimeGeminiApiKeyOverride;

  /// Overrides the Gemini API key at runtime (useful for tests or bootstrap config).
  static void setRuntimeGeminiApiKey(String? apiKey) {
    final trimmed = apiKey?.trim();
    _runtimeGeminiApiKeyOverride = (trimmed == null || trimmed.isEmpty)
        ? null
        : trimmed;
  }

  /// Retrieves the Gemini API key from `--dart-define=GEMINI_API_KEY=...` or runtime override.
  ///
  /// Returns an empty string when unconfigured so callers can cleanly fall back
  /// without embedding static credentials in source code.
  static String get geminiApiKey {
    final override = _runtimeGeminiApiKeyOverride;
    if (override != null && override.isNotEmpty) {
      return override;
    }
    const envKey = String.fromEnvironment('GEMINI_API_KEY');
    return envKey.trim();
  }

  /// Whether a Gemini API key has been configured for the current environment.
  static bool get hasGeminiApiKey => geminiApiKey.isNotEmpty;

  /// Sanitizes text input to strip HTML angle brackets and control characters.
  static String sanitizeInput(String? input) {
    if (input == null || input.trim().isEmpty) {
      return '';
    }
    return input
        .replaceAll(RegExp(r'[<>]'), '')
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
        .trim();
  }

  /// Validates numeric values to prevent NaN, Infinity, or out-of-range values.
  static double sanitizeNumeric(double? value, {double max = 100000.0}) {
    if (value == null || value.isNaN || value.isInfinite || value < 0) {
      return 0.0;
    }
    return value > max ? max : value;
  }
}
