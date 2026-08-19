/// Parsed result from Smart Health Organizer
class ParsedHealthNote {
  final String rawText;
  final String extractedSymptom;
  final String category;
  final int severity;
  final String onsetOrDuration;
  final String patternOrTrigger;
  final String? medicationMentioned;
  final List<String> suggestedQuestions;
  final String notes;

  ParsedHealthNote({
    required this.rawText,
    required this.extractedSymptom,
    required this.category,
    required this.severity,
    required this.onsetOrDuration,
    required this.patternOrTrigger,
    this.medicationMentioned,
    required this.suggestedQuestions,
    required this.notes,
  });
}

/// Offline Deterministic NLP engine for Smart Health Organizer
class SmartHealthOrganizerParser {
  static ParsedHealthNote parse(String text) {
    final lower = text.toLowerCase();

    // 1. Identify Symptom Name & Category
    String symptom = 'Unspecified Concern';
    String category = 'General';

    if (lower.contains('headache') || lower.contains('migraine') || lower.contains('head ache')) {
      symptom = 'Headache';
      category = 'Pain';
    } else if (lower.contains('cough') || lower.contains('sore throat') || lower.contains('congestion') || lower.contains('wheezing')) {
      symptom = lower.contains('cough') ? 'Cough' : 'Throat Irritation';
      category = 'Respiratory';
    } else if (lower.contains('stomach') || lower.contains('nausea') || lower.contains('acidity') || lower.contains('bloating') || lower.contains('diarrhea')) {
      symptom = lower.contains('nausea') ? 'Nausea' : (lower.contains('acidity') ? 'Acidity / Reflux' : 'Stomach Discomfort');
      category = 'Digestive';
    } else if (lower.contains('back pain') || lower.contains('joint') || lower.contains('neck') || lower.contains('shoulder') || lower.contains('knee')) {
      symptom = lower.contains('neck') ? 'Neck Strain' : (lower.contains('joint') ? 'Joint Pain' : 'Back Pain');
      category = 'Pain';
    } else if (lower.contains('fever') || lower.contains('chills') || lower.contains('temperature')) {
      symptom = 'Fever / Chills';
      category = 'General';
    } else if (lower.contains('fatigue') || lower.contains('tired') || lower.contains('exhaustion') || lower.contains('weakness')) {
      symptom = 'Fatigue / Weakness';
      category = 'General';
    } else if (lower.contains('rash') || lower.contains('itching') || lower.contains('skin') || lower.contains('allergy')) {
      symptom = 'Skin Irritation / Rash';
      category = 'Skin';
    } else if (lower.contains('insomnia') || lower.contains('sleep') || lower.contains('waking up')) {
      symptom = 'Sleep Disturbance';
      category = 'Sleep';
    } else if (lower.contains('anxiety') || lower.contains('stress') || lower.contains('panic')) {
      symptom = 'Stress / Anxiety';
      category = 'Mental wellbeing';
    } else {
      // Extract first meaningful noun phrase
      symptom = text.split('.').first.split(',').first.trim();
      if (symptom.length > 30) {
        symptom = '${symptom.substring(0, 30)}...';
      }
    }

    // 2. Extract Severity (1-10)
    int severity = 5; // default moderate
    final severityRegex = RegExp(r'(\d{1,2})\s*/\s*10');
    final match = severityRegex.firstMatch(lower);
    if (match != null) {
      final parsed = int.tryParse(match.group(1) ?? '');
      if (parsed != null && parsed >= 1 && parsed <= 10) {
        severity = parsed;
      }
    } else if (lower.contains('mild') || lower.contains('slight') || lower.contains('a little')) {
      severity = 3;
    } else if (lower.contains('severe') || lower.contains('intense') || lower.contains('unbearable') || lower.contains('excruciating')) {
      severity = 8;
    } else if (lower.contains('moderate') || lower.contains('medium')) {
      severity = 5;
    }

    // 3. Extract Duration / Onset
    String onset = 'Recently noted';
    if (lower.contains('since monday')) {
      onset = 'Since Monday';
    } else if (lower.contains('since tuesday')) {
      onset = 'Since Tuesday';
    } else if (lower.contains('since wednesday')) {
      onset = 'Since Wednesday';
    } else if (lower.contains('since yesterday') || lower.contains('yesterday')) {
      onset = 'Since yesterday';
    } else if (lower.contains('today') || lower.contains('this morning')) {
      onset = 'Started today';
    } else if (lower.contains('few days') || lower.contains('2-3 days') || lower.contains('3 days')) {
      onset = 'For ~3 days';
    } else if (lower.contains('week') || lower.contains('1 week')) {
      onset = 'For ~1 week';
    } else if (lower.contains('2 weeks')) {
      onset = 'For ~2 weeks';
    }

    // 4. Extract Pattern / Trigger
    String pattern = 'Noted by user';
    if (lower.contains('evening') || lower.contains('night')) {
      pattern = 'Worse in evening / night';
    } else if (lower.contains('morning')) {
      pattern = 'Worse in morning';
    } else if (lower.contains('after food') || lower.contains('after eating') || lower.contains('after meals')) {
      pattern = 'Triggers after eating';
    } else if (lower.contains('screen') || lower.contains('computer') || lower.contains('light')) {
      pattern = 'Exacerbated by screens / bright light';
    } else if (lower.contains('lifting') || lower.contains('bending') || lower.contains('exercise')) {
      pattern = 'Triggered by physical exertion';
    }

    // 5. Extract Medication Mentions
    String? medMention;
    if (lower.contains('paracetamol') || lower.contains('crocin') || lower.contains('tylenol')) {
      medMention = 'Paracetamol / Acetaminophen (User self-reported)';
    } else if (lower.contains('ibuprofen') || lower.contains('advil') || lower.contains('combiflam')) {
      medMention = 'Ibuprofen / NSAID (User self-reported)';
    } else if (lower.contains('antacid') || lower.contains('gelusil') || lower.contains('digene') || lower.contains('pantocid') || lower.contains('omeprazole')) {
      medMention = 'Antacid / Acid reducer (User self-reported)';
    } else if (lower.contains('prescribed medicine') || lower.contains('medicine') || lower.contains('tablet') || lower.contains('syrup')) {
      medMention = 'Medicine mentioned by user (Verify specific name & dosage)';
    }

    // 6. Suggested Questions for Doctor
    final questions = <String>[
      'What are the recommended steps or tests to understand this $symptom?',
      'Are there non-pharmacological habits or triggers I should monitor?',
    ];
    if (medMention != null) {
      questions.add('Is the currently taken medication appropriate for this symptom?');
    }
    if (severity >= 7) {
      questions.add('What warning signs should prompt immediate medical attention?');
    }

    return ParsedHealthNote(
      rawText: text,
      extractedSymptom: symptom,
      category: category,
      severity: severity,
      onsetOrDuration: onset,
      patternOrTrigger: pattern,
      medicationMentioned: medMention,
      suggestedQuestions: questions,
      notes: 'Extracted from user free-text note for review: "$text"',
    );
  }
}
