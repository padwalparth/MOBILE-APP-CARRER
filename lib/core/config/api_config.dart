class ApiConfig {
  static const String openRouterApiKey = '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';
  static const String openRouterBaseUrl = 'https://openrouter.ai/api/v1';
  
  // Model A (Stable - Gemini)
  static const String modelStable = 'google/gemini-2.0-flash-exp:free';
  
  // Model B (Experimental - GPT-4o-mini / Claude)
  static const String modelExperimental = 'openai/gpt-4o-mini';

  static const String defaultModel = modelStable;
  
  // A/B Test Configuration (e.g., 0.5 for 50/50 split)
  static const double experimentalTrafficRatio = 0.2; 
}
