import 'package:equatable/equatable.dart';

/// Symptom severity level
enum SymptomSeverity { mild, moderate, severe, emergency }

/// AI symptom analysis result
class SymptomCheckResult extends Equatable {
  final String id;
  final List<String> symptoms;       // Input symptoms
  final List<PossibleCondition> conditions;
  final SymptomSeverity overallSeverity;
  final String recommendation;       // Main recommendation
  final bool shouldSeeDoctor;        // Should consult immediately?
  final bool isEmergency;            // Needs emergency care?
  final List<String> homeRemedies;   // Simple home care tips
  final String disclaimer;
  final DateTime analyzedAt;

  const SymptomCheckResult({
    required this.id,
    required this.symptoms,
    required this.conditions,
    required this.overallSeverity,
    required this.recommendation,
    this.shouldSeeDoctor = false,
    this.isEmergency = false,
    this.homeRemedies = const [],
    this.disclaimer =
        'This is AI-assisted guidance only. Always consult a qualified doctor.',
    required this.analyzedAt,
  });

  @override
  List<Object?> get props => [id];
}

/// A possible medical condition from symptom analysis
class PossibleCondition extends Equatable {
  final String name;
  final double confidence;        // 0.0 – 1.0
  final String description;
  final SymptomSeverity severity;
  final List<String> matchedSymptoms;
  final String? whenToSeeDoctor;

  const PossibleCondition({
    required this.name,
    required this.confidence,
    required this.description,
    required this.severity,
    this.matchedSymptoms = const [],
    this.whenToSeeDoctor,
  });

  String get confidenceLabel {
    if (confidence >= 0.75) return 'High Match';
    if (confidence >= 0.5) return 'Possible';
    return 'Low Match';
  }

  int get confidencePercent => (confidence * 100).toInt();

  @override
  List<Object?> get props => [name, confidence];
}

/// Common symptom tags for quick selection
class CommonSymptom extends Equatable {
  final String id;
  final String label;
  final String labelHi; // Hindi translation
  final String emoji;
  final String category; // e.g. "Head", "Chest", "Abdomen"

  const CommonSymptom({
    required this.id,
    required this.label,
    required this.labelHi,
    required this.emoji,
    required this.category,
  });

  @override
  List<Object?> get props => [id];
}

/// Predefined common symptoms for quick selection
const List<CommonSymptom> kCommonSymptoms = [
  CommonSymptom(id: 's1',  label: 'Fever',          labelHi: 'बुखार',        emoji: '🤒', category: 'General'),
  CommonSymptom(id: 's2',  label: 'Headache',        labelHi: 'सिरदर्द',      emoji: '🤕', category: 'Head'),
  CommonSymptom(id: 's3',  label: 'Cough',           labelHi: 'खाँसी',        emoji: '😷', category: 'Chest'),
  CommonSymptom(id: 's4',  label: 'Cold',            labelHi: 'जुकाम',        emoji: '🤧', category: 'Head'),
  CommonSymptom(id: 's5',  label: 'Sore Throat',     labelHi: 'गले में दर्द', emoji: '😮', category: 'Head'),
  CommonSymptom(id: 's6',  label: 'Stomach Pain',    labelHi: 'पेट दर्द',     emoji: '🤢', category: 'Abdomen'),
  CommonSymptom(id: 's7',  label: 'Vomiting',        labelHi: 'उल्टी',        emoji: '🤮', category: 'Abdomen'),
  CommonSymptom(id: 's8',  label: 'Diarrhea',        labelHi: 'दस्त',         emoji: '🚽', category: 'Abdomen'),
  CommonSymptom(id: 's9',  label: 'Body Ache',       labelHi: 'बदन दर्द',     emoji: '💪', category: 'General'),
  CommonSymptom(id: 's10', label: 'Chest Pain',      labelHi: 'सीने में दर्द',emoji: '❤️', category: 'Chest'),
  CommonSymptom(id: 's11', label: 'Breathlessness',  labelHi: 'सांस फूलना',   emoji: '😮‍💨', category: 'Chest'),
  CommonSymptom(id: 's12', label: 'Dizziness',       labelHi: 'चक्कर आना',    emoji: '😵', category: 'Head'),
  CommonSymptom(id: 's13', label: 'Weakness',        labelHi: 'कमजोरी',       emoji: '😪', category: 'General'),
  CommonSymptom(id: 's14', label: 'Loss of Appetite',labelHi: 'भूख न लगना',  emoji: '🍽️', category: 'General'),
  CommonSymptom(id: 's15', label: 'Rash/Itching',    labelHi: 'खुजली / दाने', emoji: '🔴', category: 'Skin'),
  CommonSymptom(id: 's16', label: 'Eye Pain',        labelHi: 'आँखों में दर्द', emoji: '👁️', category: 'Head'),
  CommonSymptom(id: 's17', label: 'Back Pain',       labelHi: 'पीठ दर्द',     emoji: '🦴', category: 'Back'),
  CommonSymptom(id: 's18', label: 'Joint Pain',      labelHi: 'जोड़ों में दर्द',emoji: '🦵', category: 'Joints'),
];
