class ApiConfig {
  static const String baseUrl = 'https://api.api-ninjas.com/v1';
  static const String _embeddedApiKey = '5ftY6Cy4XezZq0YU403A09fYshlSiSmUe3ivLkWp';
  static const String apiKey = String.fromEnvironment(
    'API_NINJAS_KEY',
    defaultValue: _embeddedApiKey,
  );

  static bool get hasApiKey => apiKey.trim().isNotEmpty;
}
