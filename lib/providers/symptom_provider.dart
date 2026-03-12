import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/symptom_model.dart';

/// AI Symptom Checker provider — lightweight inference engine
/// Designed for low-bandwidth environments; no large model downloads.
class SymptomProvider extends ChangeNotifier {
  final List<String> _selectedSymptoms = [];
  SymptomCheckResult? _result;
  bool _isAnalyzing = false;
  bool _isListening = false;
  String _voiceText = '';
  String? _error;

  List<String> get selectedSymptoms => List.unmodifiable(_selectedSymptoms);
  SymptomCheckResult? get result => _result;
  bool get isAnalyzing => _isAnalyzing;
  bool get isListening => _isListening;
  String get voiceText => _voiceText;
  String? get error => _error;
  bool get hasSymptoms => _selectedSymptoms.isNotEmpty;

  /// Toggle a symptom in selection
  void toggleSymptom(String symptom) {
    if (_selectedSymptoms.contains(symptom)) {
      _selectedSymptoms.remove(symptom);
    } else {
      _selectedSymptoms.add(symptom);
    }
    notifyListeners();
  }

  /// Add a free-text symptom
  void addTextSymptom(String text) {
    final trimmed = text.trim();
    if (trimmed.isNotEmpty && !_selectedSymptoms.contains(trimmed)) {
      _selectedSymptoms.add(trimmed);
      notifyListeners();
    }
  }

  /// Remove a symptom from list
  void removeSymptom(String symptom) {
    _selectedSymptoms.remove(symptom);
    notifyListeners();
  }

  /// Clear all selections and previous result
  void clearAll() {
    _selectedSymptoms.clear();
    _result = null;
    _error = null;
    notifyListeners();
  }

  /// Toggle voice listening state
  void toggleVoiceListening() {
    _isListening = !_isListening;
    if (!_isListening) _voiceText = '';
    notifyListeners();
  }

  /// Set voice listening state (controlled externally by speech_to_text)
  void setListening(bool value) {
    _isListening = value;
    notifyListeners();
  }

  /// Alias for addTextSymptom — more descriptive name used by UI
  void addFreeTextSymptom(String text) => addTextSymptom(text);

  /// Run symptom analysis — lightweight local rule-based + optional API call
  Future<void> analyzeSymptoms() async {
    if (_selectedSymptoms.isEmpty) return;

    _isAnalyzing = true;
    _error = null;
    notifyListeners();

    try {
      // Low-bandwidth: use local rule engine first; API call only if online
      await Future.delayed(const Duration(milliseconds: 1500));
      _result = _localSymptomInference(_selectedSymptoms);
    } catch (e) {
      _error = 'Analysis failed. Please try again.';
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  /// ── LOCAL RULE-BASED INFERENCE ENGINE ────────────────────────
  /// Lightweight decision tree for common rural India conditions.
  /// Production upgrade: Replace with a quantized on-device model
  /// or a batched API call when online.
  SymptomCheckResult _localSymptomInference(List<String> symptoms) {
    final normalizedSymptoms = symptoms.map((s) => s.toLowerCase()).toList();
    final conditions = <PossibleCondition>[];
    var overallSeverity = SymptomSeverity.mild;
    var shouldSeeDoctor = false;
    var isEmergency = false;

    // ── EMERGENCY CHECK (always first) ───────────────────────
    final emergencyKeywords = ['chest pain', 'breathlessness', 'difficulty breathing',
      'unconscious', 'paralysis', 'severe bleeding', 'seizure'];
    if (normalizedSymptoms.any((s) =>
        emergencyKeywords.any((k) => s.contains(k)))) {
      isEmergency = true;
      overallSeverity = SymptomSeverity.emergency;
      shouldSeeDoctor = true;
    }

    // ── COMMON COLD / VIRAL ───────────────────────────────────
    final coldSymptoms = ['cold', 'running nose', 'sneezing', 'sore throat',
      'mild fever', 'body ache'];
    final coldMatch = _matchScore(normalizedSymptoms, coldSymptoms);
    if (coldMatch > 0.3) {
      conditions.add(PossibleCondition(
        name: 'Common Cold / Viral Infection',
        confidence: coldMatch.clamp(0.0, 0.9),
        description: 'A common viral infection of the upper respiratory tract.',
        severity: SymptomSeverity.mild,
        matchedSymptoms: _matchedList(normalizedSymptoms, coldSymptoms),
        whenToSeeDoctor: 'If symptoms persist beyond 7 days or fever above 103°F.',
      ));
    }

    // ── FEVER / DENGUE / MALARIA ──────────────────────────────
    final feverSymptoms = ['fever', 'high fever', 'chills', 'body pain',
      'weakness', 'loss of appetite', 'headache'];
    final feverMatch = _matchScore(normalizedSymptoms, feverSymptoms);
    if (feverMatch > 0.4) {
      final isSevere = normalizedSymptoms.any((s) => s.contains('chills') ||
          s.contains('high fever') || s.contains('rash'));
      conditions.add(PossibleCondition(
        name: isSevere ? 'Dengue / Malaria (Possible)' : 'Viral Fever',
        confidence: feverMatch.clamp(0.0, 0.85),
        description: isSevere
            ? 'Persistent high fever with chills may indicate malaria or dengue. Seek medical testing urgently.'
            : 'Fever possibly due to viral or bacterial infection.',
        severity: isSevere ? SymptomSeverity.severe : SymptomSeverity.moderate,
        matchedSymptoms: _matchedList(normalizedSymptoms, feverSymptoms),
        whenToSeeDoctor: 'If fever exceeds 102°F for more than 2 days.',
      ));
      if (isSevere) {
        overallSeverity = SymptomSeverity.severe;
        shouldSeeDoctor = true;
      } else if (overallSeverity == SymptomSeverity.mild) {
        overallSeverity = SymptomSeverity.moderate;
      }
    }

    // ── GASTROENTERITIS / DIARRHEA ────────────────────────────
    final gastroSymptoms = ['stomach pain', 'diarrhea', 'vomiting', 'nausea',
      'loose stools', 'stomach ache', 'abdominal pain'];
    final gastroMatch = _matchScore(normalizedSymptoms, gastroSymptoms);
    if (gastroMatch > 0.3) {
      conditions.add(PossibleCondition(
        name: 'Acute Gastroenteritis',
        confidence: gastroMatch.clamp(0.0, 0.85),
        description:
            'Inflammation of the stomach and intestines, often caused by contaminated water/food.',
        severity: SymptomSeverity.moderate,
        matchedSymptoms: _matchedList(normalizedSymptoms, gastroSymptoms),
        whenToSeeDoctor:
            'If vomiting/diarrhea persists beyond 24 hours, or if there are signs of dehydration.',
      ));
      if (overallSeverity == SymptomSeverity.mild) {
        overallSeverity = SymptomSeverity.moderate;
      }
    }

    // ── RESPIRATORY / CHEST ───────────────────────────────────
    final respSymptoms = ['cough', 'chest pain', 'breathlessness',
      'wheezing', 'difficulty breathing'];
    final respMatch = _matchScore(normalizedSymptoms, respSymptoms);
    if (respMatch > 0.4) {
      conditions.add(PossibleCondition(
        name: 'Respiratory Infection / Possible Pneumonia',
        confidence: respMatch.clamp(0.0, 0.85),
        description:
            'Infections of the lung and airways. May range from bronchitis to pneumonia.',
        severity: SymptomSeverity.moderate,
        matchedSymptoms: _matchedList(normalizedSymptoms, respSymptoms),
        whenToSeeDoctor:
            'If cough persists beyond 2 weeks, or breathlessness worsens.',
      ));
      shouldSeeDoctor = true;
    }

    // ── ANAEMIA ───────────────────────────────────────────────
    if (normalizedSymptoms.any((s) =>
        s.contains('weakness') || s.contains('fatigue') || s.contains('pale'))) {
      conditions.add(PossibleCondition(
        name: 'Possible Anaemia',
        confidence: 0.55,
        description: 'Low haemoglobin — common in rural India, especially among women and children.',
        severity: SymptomSeverity.mild,
        matchedSymptoms: _matchedList(normalizedSymptoms,
            ['weakness', 'fatigue', 'pale', 'dizziness']),
        whenToSeeDoctor: 'Get a CBC blood test done at nearest lab.',
      ));
    }

    // Sort by confidence
    conditions.sort((a, b) => b.confidence.compareTo(a.confidence));

    final homeRemedies = _getHomeRemedies(normalizedSymptoms);
    final recommendation = _getRecommendation(
        overallSeverity, shouldSeeDoctor, isEmergency, conditions);

    return SymptomCheckResult(
      id: const Uuid().v4(),
      symptoms: symptoms,
      conditions: conditions.isEmpty
          ? [
              PossibleCondition(
                name: 'General Discomfort',
                confidence: 0.4,
                description:
                    'Symptoms match general fatigue or mild illness. Monitor for 24 hours.',
                severity: SymptomSeverity.mild,
                whenToSeeDoctor: 'If symptoms worsen or do not improve in 2 days.',
              )
            ]
          : conditions,
      overallSeverity: overallSeverity,
      recommendation: recommendation,
      shouldSeeDoctor: shouldSeeDoctor,
      isEmergency: isEmergency,
      homeRemedies: homeRemedies,
      analyzedAt: DateTime.now(),
    );
  }

  double _matchScore(List<String> symptoms, List<String> keywords) {
    if (keywords.isEmpty) return 0;
    int matches = 0;
    for (final s in symptoms) {
      for (final k in keywords) {
        if (s.contains(k) || k.contains(s)) {
          matches++;
          break;
        }
      }
    }
    return matches / keywords.length;
  }

  List<String> _matchedList(List<String> symptoms, List<String> keywords) {
    return symptoms
        .where((s) => keywords.any((k) => s.contains(k) || k.contains(s)))
        .toList();
  }

  List<String> _getHomeRemedies(List<String> symptoms) {
    final remedies = <String>[];
    if (symptoms.any((s) => s.contains('fever'))) {
      remedies.add('Drink plenty of water and rest.');
      remedies.add('Sponge body with lukewarm water to reduce fever.');
      remedies.add('Take paracetamol 500mg if temperature above 100°F.');
    }
    if (symptoms.any((s) => s.contains('cough') || s.contains('cold'))) {
      remedies.add('Inhale steam to relieve nasal congestion.');
      remedies.add('Drink warm turmeric milk at night.');
      remedies.add('Ginger and honey tea helps soothe throat.');
    }
    if (symptoms.any((s) =>
        s.contains('stomach') || s.contains('diarrhea') || s.contains('vomit'))) {
      remedies.add('Drink ORS (Oral Rehydration Solution) to prevent dehydration.');
      remedies.add('Eat light foods like khichdi and banana.');
      remedies.add('Avoid oily, spicy food until fully recovered.');
    }
    if (remedies.isEmpty) {
      remedies.add('Rest and drink enough water.');
      remedies.add('Eat light, nutritious meals.');
      remedies.add('Monitor your symptoms for 24-48 hours.');
    }
    return remedies;
  }

  String _getRecommendation(SymptomSeverity severity, bool shouldSeeDoctor,
      bool isEmergency, List<PossibleCondition> conditions) {
    if (isEmergency) {
      return 'URGENT: Call 108 (Emergency) or go to the nearest hospital immediately.';
    }
    if (severity == SymptomSeverity.severe || shouldSeeDoctor) {
      return 'Please consult a doctor today. Click "Consult a Doctor" below to book a video consultation.';
    }
    if (severity == SymptomSeverity.moderate) {
      return 'Your symptoms suggest a moderate condition. Rest and hydrate, and consult a doctor if symptoms do not improve in 2 days.';
    }
    return 'Your symptoms appear mild. Home remedies may help. Watch for 24–48 hours. Consult a doctor if worsening.';
  }
}
