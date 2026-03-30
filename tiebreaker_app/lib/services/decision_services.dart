import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/decisions_result.dart';

class DecisionServices extends ChangeNotifier {
  DecisionsResult? currentResult;
  bool isloading = false;
  String? errorMessage;

  // Use String.fromEnvironment to keep the API key out of source control.
  // Run with: flutter run --dart-define=GEMINI_API_KEY=your_key
  final String _apiKey = const String.fromEnvironment('GEMINI_API_KEY');

  Future<void> analyzeDecision (String decisionPrompt) async {
    isloading = true;
    errorMessage = null;
    notifyListeners();

  try {
    // Note: Ensure the model name is correct (e.g., 'gemini-1.5-flash')
    final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
    final prompt = '''
    You are an expert decision-maker assistant. The user is trying to make a decision "$decisionPrompt".
    Please provide exactly 3 sections of markdown:
    1. ### Provide Pros and Cons
    Provide a detailed pros and cons list.
    2. ### Comparison Table
    If applicable, provide a comparison table comparing the main alternatives
    3. ### SWOT Analysis
    Provide a SWOT (Strengths, Weaknesses, Opportunities, Threats) Analysis for the Decisions.

    Ensure the markdown is well-formatted and easy to read. Do not include extra text outside of these headers.
    ''';

    final response = await model.generateContent([Content.text(prompt)]);

    currentResult = _parceResponse(response.text ?? '', decisionPrompt);
  } catch (e) {
    errorMessage = 'Failed: $e';
  } finally {
    isloading = false;
    notifyListeners();
  }
}

DecisionsResult _parceResponse(String text, String decision) {
  final parts = text.split('###');
  return DecisionsResult(
      decisions: decision,
      prosAndCons: parts.length > 1 ? parts[1]: text,
      comparisonTable: parts.length > 2 ? parts[2]: "NO TABLE",
      swotAnalysis: parts.length > 3 ? parts[3]: "NO SWOT",
  );
  }
}