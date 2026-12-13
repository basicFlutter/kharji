/// Supported multimodal AI providers capable of direct audio input.
enum AiProvider {
  geminiDirect('Gemini Direct', 'gemini-2.5-flash'),
  openRouter('OpenRouter', 'google/gemini-2.5-flash');

  final String displayName;
  final String defaultModel;

  const AiProvider(this.displayName, this.defaultModel);

  /// Resolves provider from stored string key.
  static AiProvider fromName(String? value) {
    for (final provider in AiProvider.values) {
      if (provider.name == value) {
        return provider;
      }
    }
    return AiProvider.geminiDirect;
  }
}

/// User-configured AI connection settings stored locally.
class AiSettings {
  final AiProvider provider;
  final String model;
  final String apiKey;

  const AiSettings({
    required this.provider,
    required this.model,
    required this.apiKey,
  });

  /// Default settings matching the PRD (`gemini-2.5-flash`).
  factory AiSettings.defaults() {
    return const AiSettings(
      provider: AiProvider.geminiDirect,
      model: 'gemini-2.5-flash',
      apiKey: '',
    );
  }

  bool get hasApiKey => apiKey.trim().isNotEmpty;

  AiSettings copyWith({
    AiProvider? provider,
    String? model,
    String? apiKey,
  }) {
    return AiSettings(
      provider: provider ?? this.provider,
      model: model ?? this.model,
      apiKey: apiKey ?? this.apiKey,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AiSettings &&
          runtimeType == other.runtimeType &&
          provider == other.provider &&
          model == other.model &&
          apiKey == other.apiKey;

  @override
  int get hashCode => Object.hash(provider, model, apiKey);
}

