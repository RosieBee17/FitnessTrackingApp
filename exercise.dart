/// ============================================================================
/// FITNESS RPG - EXERCISE MODEL
/// ============================================================================
/// 
/// This file defines the Exercise model and related structures.
/// Exercises are the building blocks of workouts.
/// 
/// Key Features:
/// - Comprehensive metadata for filtering and personalization
/// - Safety contraindications linked to injuries/limitations
/// - RPG stat associations for progression
/// - Support for variations and modifications
/// - Links to educational resources (pros/cons)
/// 
/// ============================================================================

import 'enums.dart';

// =============================================================================
// EXERCISE MEDIA MODEL
// =============================================================================

/// Media assets associated with an exercise.
/// Supports images, videos, and external resources.
class ExerciseMedia {
  /// URL or asset path to thumbnail image
  final String? thumbnailUrl;
  
  /// URLs or asset paths to instructional images
  /// Typically showing start position, mid position, end position
  final List<String> instructionImages;
  
  /// URL to demonstration video
  final String? videoUrl;
  
  /// Duration of the video in seconds (for UI display)
  final int? videoDurationSeconds;
  
  /// URL to animated GIF demonstration (lighter than video)
  final String? gifUrl;

  const ExerciseMedia({
    this.thumbnailUrl,
    this.instructionImages = const [],
    this.videoUrl,
    this.videoDurationSeconds,
    this.gifUrl,
  });

  ExerciseMedia copyWith({
    String? thumbnailUrl,
    List<String>? instructionImages,
    String? videoUrl,
    int? videoDurationSeconds,
    String? gifUrl,
  }) {
    return ExerciseMedia(
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      instructionImages: instructionImages ?? this.instructionImages,
      videoUrl: videoUrl ?? this.videoUrl,
      videoDurationSeconds: videoDurationSeconds ?? this.videoDurationSeconds,
      gifUrl: gifUrl ?? this.gifUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'thumbnailUrl': thumbnailUrl,
      'instructionImages': instructionImages,
      'videoUrl': videoUrl,
      'videoDurationSeconds': videoDurationSeconds,
      'gifUrl': gifUrl,
    };
  }

  factory ExerciseMedia.fromJson(Map<String, dynamic> json) {
    return ExerciseMedia(
      thumbnailUrl: json['thumbnailUrl'] as String?,
      instructionImages: List<String>.from(json['instructionImages'] as List? ?? []),
      videoUrl: json['videoUrl'] as String?,
      videoDurationSeconds: json['videoDurationSeconds'] as int?,
      gifUrl: json['gifUrl'] as String?,
    );
  }
}

// =============================================================================
// EXERCISE INSTRUCTIONS MODEL
// =============================================================================

/// Step-by-step instructions for performing an exercise.
class ExerciseInstructions {
  /// Brief overview of the exercise
  final String summary;
  
  /// Setup instructions before starting
  final List<String> setupSteps;
  
  /// Main execution steps
  final List<String> executionSteps;
  
  /// Key form cues to remember
  final List<String> formCues;
  
  /// Common mistakes to avoid
  final List<String> commonMistakes;
  
  /// Breathing pattern guidance
  final String? breathingPattern;
  
  /// Tips for maximizing effectiveness
  final List<String> tips;

  const ExerciseInstructions({
    required this.summary,
    this.setupSteps = const [],
    this.executionSteps = const [],
    this.formCues = const [],
    this.commonMistakes = const [],
    this.breathingPattern,
    this.tips = const [],
  });

  ExerciseInstructions copyWith({
    String? summary,
    List<String>? setupSteps,
    List<String>? executionSteps,
    List<String>? formCues,
    List<String>? commonMistakes,
    String? breathingPattern,
    List<String>? tips,
  }) {
    return ExerciseInstructions(
      summary: summary ?? this.summary,
      setupSteps: setupSteps ?? this.setupSteps,
      executionSteps: executionSteps ?? this.executionSteps,
      formCues: formCues ?? this.formCues,
      commonMistakes: commonMistakes ?? this.commonMistakes,
      breathingPattern: breathingPattern ?? this.breathingPattern,
      tips: tips ?? this.tips,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'summary': summary,
      'setupSteps': setupSteps,
      'executionSteps': executionSteps,
      'formCues': formCues,
      'commonMistakes': commonMistakes,
      'breathingPattern': breathingPattern,
      'tips': tips,
    };
  }

  factory ExerciseInstructions.fromJson(Map<String, dynamic> json) {
    return ExerciseInstructions(
      summary: json['summary'] as String,
      setupSteps: List<String>.from(json['setupSteps'] as List? ?? []),
      executionSteps: List<String>.from(json['executionSteps'] as List? ?? []),
      formCues: List<String>.from(json['formCues'] as List? ?? []),
      commonMistakes: List<String>.from(json['commonMistakes'] as List? ?? []),
      breathingPattern: json['breathingPattern'] as String?,
      tips: List<String>.from(json['tips'] as List? ?? []),
    );
  }
}

// =============================================================================
// EDUCATIONAL RESOURCE MODEL
// =============================================================================

/// Link to educational content about the exercise.
/// Provides sources for pros, cons, and scientific backing.
class EducationalResource {
  /// Title of the resource
  final String title;
  
  /// URL to the resource
  final String url;
  
  /// Type of resource
  final ResourceType type;
  
  /// Brief description of what this resource covers
  final String? description;
  
  /// Is this from a peer-reviewed or authoritative source?
  final bool isAuthoritative;

  const EducationalResource({
    required this.title,
    required this.url,
    required this.type,
    this.description,
    this.isAuthoritative = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'url': url,
      'type': type.name,
      'description': description,
      'isAuthoritative': isAuthoritative,
    };
  }

  factory EducationalResource.fromJson(Map<String, dynamic> json) {
    return EducationalResource(
      title: json['title'] as String,
      url: json['url'] as String,
      type: ResourceType.values.firstWhere((e) => e.name == json['type']),
      description: json['description'] as String?,
      isAuthoritative: json['isAuthoritative'] as bool? ?? false,
    );
  }
}

/// Types of educational resources
enum ResourceType {
  /// Scientific study or research paper
  research,
  
  /// Article explaining the exercise
  article,
  
  /// Video tutorial
  video,
  
  /// Discussion of benefits
  benefits,
  
  /// Discussion of risks/drawbacks
  risks,
  
  /// Form correction guide
  formGuide,
  
  /// Medical/physical therapy perspective
  medical,
}

// =============================================================================
// EXERCISE VARIATION MODEL
// =============================================================================

/// A modification or variation of the base exercise.
/// Used for progressions, regressions, and accessibility modifications.
class ExerciseVariation {
  /// ID of the variation exercise (references another Exercise)
  final String exerciseId;
  
  /// Name of the variation
  final String name;
  
  /// Relationship to the base exercise
  final VariationType type;
  
  /// Brief description of how it differs
  final String description;

  const ExerciseVariation({
    required this.exerciseId,
    required this.name,
    required this.type,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'name': name,
      'type': type.name,
      'description': description,
    };
  }

  factory ExerciseVariation.fromJson(Map<String, dynamic> json) {
    return ExerciseVariation(
      exerciseId: json['exerciseId'] as String,
      name: json['name'] as String,
      type: VariationType.values.firstWhere((e) => e.name == json['type']),
      description: json['description'] as String,
    );
  }
}

/// Types of variations
enum VariationType {
  /// Easier version (regression)
  easier,
  
  /// Harder version (progression)
  harder,
  
  /// Modified for specific limitation
  modified,
  
  /// Equipment substitution
  equipmentAlternative,
  
  /// Unilateral version (single arm/leg)
  unilateral,
  
  /// Bilateral version (both arms/legs)
  bilateral,
}

// =============================================================================
// RPG STAT GAINS MODEL
// =============================================================================

/// Defines how an exercise contributes to RPG stats.
/// Values represent relative contribution (0.0 to 1.0 scale).
class StatGains {
  /// Contribution to Strength stat
  final double strength;
  
  /// Contribution to Endurance stat
  final double endurance;
  
  /// Contribution to Agility stat
  final double agility;
  
  /// Contribution to Flexibility stat
  final double flexibility;
  
  /// Contribution to Vitality stat (consistency bonus, not exercise-specific)
  final double vitality;
  
  /// Contribution to Focus stat
  final double focus;

  const StatGains({
    this.strength = 0.0,
    this.endurance = 0.0,
    this.agility = 0.0,
    this.flexibility = 0.0,
    this.vitality = 0.0,
    this.focus = 0.0,
  });

  /// Total stat contribution (for XP calculations)
  double get total => strength + endurance + agility + flexibility + vitality + focus;

  /// Returns the primary stat this exercise builds
  PlayerStat get primaryStat {
    final stats = {
      PlayerStat.strength: strength,
      PlayerStat.endurance: endurance,
      PlayerStat.agility: agility,
      PlayerStat.flexibility: flexibility,
      PlayerStat.vitality: vitality,
      PlayerStat.focus: focus,
    };
    return stats.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  Map<String, dynamic> toJson() {
    return {
      'strength': strength,
      'endurance': endurance,
      'agility': agility,
      'flexibility': flexibility,
      'vitality': vitality,
      'focus': focus,
    };
  }

  factory StatGains.fromJson(Map<String, dynamic> json) {
    return StatGains(
      strength: (json['strength'] as num?)?.toDouble() ?? 0.0,
      endurance: (json['endurance'] as num?)?.toDouble() ?? 0.0,
      agility: (json['agility'] as num?)?.toDouble() ?? 0.0,
      flexibility: (json['flexibility'] as num?)?.toDouble() ?? 0.0,
      vitality: (json['vitality'] as num?)?.toDouble() ?? 0.0,
      focus: (json['focus'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Preset for strength-focused exercises
  static const strengthFocused = StatGains(strength: 0.8, endurance: 0.2);
  
  /// Preset for cardio exercises
  static const cardioFocused = StatGains(endurance: 0.7, agility: 0.2, vitality: 0.1);
  
  /// Preset for HIIT exercises
  static const hiitFocused = StatGains(endurance: 0.4, agility: 0.4, strength: 0.2);
  
  /// Preset for flexibility exercises
  static const flexibilityFocused = StatGains(flexibility: 0.8, focus: 0.2);
  
  /// Preset for mind-body exercises
  static const mindBodyFocused = StatGains(focus: 0.5, flexibility: 0.3, vitality: 0.2);
  
  /// Preset for balanced full-body exercises
  static const balanced = StatGains(
    strength: 0.2,
    endurance: 0.2,
    agility: 0.2,
    flexibility: 0.2,
    focus: 0.1,
    vitality: 0.1,
  );
}

// =============================================================================
// MAIN EXERCISE MODEL
// =============================================================================

/// Represents a single exercise in the library.
/// 
/// This is the core unit of the workout system. Exercises are combined
/// into workouts, and workout completion drives RPG progression.
/// 
/// SAFETY: The contraindications fields are critical for user safety.
/// Always check these against the user's profile before including
/// an exercise in a workout.
/// 
/// Example usage:
/// ```dart
/// final pushup = Exercise(
///   id: 'ex_pushup_001',
///   name: 'Push-Up',
///   description: 'Classic bodyweight pushing exercise',
///   category: ExerciseCategory.strength,
///   exerciseTypes: [ExerciseType.push],
///   difficulty: DifficultyLevel.beginner,
///   primaryMuscles: [MuscleGroup.chest, MuscleGroup.triceps],
///   // ... other fields
/// );
/// ```
class Exercise {
  // -------------------------------------------------------------------------
  // IDENTITY
  // -------------------------------------------------------------------------
  
  /// Unique identifier for this exercise
  final String id;
  
  /// Display name of the exercise
  final String name;
  
  /// Alternative names (for search)
  final List<String> aliases;
  
  /// Brief description of the exercise
  final String description;
  
  // -------------------------------------------------------------------------
  // CLASSIFICATION
  // -------------------------------------------------------------------------
  
  /// Primary category (strength, cardio, etc.)
  final ExerciseCategory category;
  
  /// Specific exercise types (push, pull, etc.)
  final List<ExerciseType> exerciseTypes;
  
  /// Movement patterns involved
  final List<MovementPattern> movementPatterns;
  
  /// Difficulty level
  final DifficultyLevel difficulty;
  
  // -------------------------------------------------------------------------
  // MUSCLE TARGETING
  // -------------------------------------------------------------------------
  
  /// Primary muscles worked
  final List<MuscleGroup> primaryMuscles;
  
  /// Secondary/supporting muscles
  final List<MuscleGroup> secondaryMuscles;
  
  // -------------------------------------------------------------------------
  // EQUIPMENT & REQUIREMENTS
  // -------------------------------------------------------------------------
  
  /// Required equipment (empty = bodyweight only)
  final List<Equipment> requiredEquipment;
  
  /// Optional equipment that can enhance the exercise
  final List<Equipment> optionalEquipment;
  
  /// Minimum space needed (in square meters)
  final double minimumSpaceRequired;
  
  /// Is this suitable for outdoor performance?
  final bool outdoorFriendly;
  
  // -------------------------------------------------------------------------
  // SAFETY & CONTRAINDICATIONS
  // -------------------------------------------------------------------------
  
  /// Body regions that are stressed by this exercise
  /// Used to filter out exercises for users with injuries in these areas
  final List<BodyRegion> stressedBodyRegions;
  
  /// Movement patterns that make this unsafe for certain conditions
  final List<MovementPattern> contraindicatedForMovements;
  
  /// Physical limitations that make this exercise unsafe
  final List<PhysicalLimitation> contraindicatedForLimitations;
  
  /// Minimum recommended age (null = no minimum)
  final int? minimumAge;
  
  /// Maximum recommended age (null = no maximum)
  final int? maximumAge;
  
  /// Is medical clearance recommended before attempting?
  final bool requiresMedicalClearance;
  
  /// Risk level for injury if performed incorrectly
  final RiskLevel formRiskLevel;
  
  // -------------------------------------------------------------------------
  // INSTRUCTIONS & MEDIA
  // -------------------------------------------------------------------------
  
  /// Detailed instructions
  final ExerciseInstructions instructions;
  
  /// Media assets (images, videos)
  final ExerciseMedia media;
  
  /// Links to educational resources
  final List<EducationalResource> educationalResources;
  
  // -------------------------------------------------------------------------
  // VARIATIONS
  // -------------------------------------------------------------------------
  
  /// Available variations (easier, harder, modified)
  final List<ExerciseVariation> variations;
  
  // -------------------------------------------------------------------------
  // RPG INTEGRATION
  // -------------------------------------------------------------------------
  
  /// How this exercise contributes to RPG stats
  final StatGains statGains;
  
  /// Base XP awarded for completing this exercise (per set or per minute)
  final int baseXp;
  
  /// Does this unlock a special attribute when mastered?
  final SpecialAttribute? unlocksAttribute;
  
  /// Number of completions needed to unlock the attribute
  final int? attributeUnlockThreshold;
  
  // -------------------------------------------------------------------------
  // DEFAULTS & TIMING
  // -------------------------------------------------------------------------
  
  /// Is this rep-based or time-based?
  final bool isTimeBased;
  
  /// Default number of reps (if rep-based)
  final int? defaultReps;
  
  /// Default duration in seconds (if time-based)
  final int? defaultDurationSeconds;
  
  /// Default number of sets
  final int defaultSets;
  
  /// Recommended rest between sets (seconds)
  final int restBetweenSetsSeconds;
  
  /// Estimated time per set including rest (seconds)
  final int estimatedTimePerSetSeconds;
  
  // -------------------------------------------------------------------------
  // METADATA
  // -------------------------------------------------------------------------
  
  /// Tags for enhanced searchability
  final List<String> tags;
  
  /// Source library/pack this exercise belongs to
  final String? libraryId;
  
  /// When this exercise was added to the library
  final DateTime? dateAdded;
  
  /// Is this exercise part of the core (built-in) library?
  final bool isCore;

  const Exercise({
    required this.id,
    required this.name,
    this.aliases = const [],
    required this.description,
    required this.category,
    this.exerciseTypes = const [],
    this.movementPatterns = const [],
    required this.difficulty,
    required this.primaryMuscles,
    this.secondaryMuscles = const [],
    this.requiredEquipment = const [],
    this.optionalEquipment = const [],
    this.minimumSpaceRequired = 2.0, // Default 2 square meters
    this.outdoorFriendly = true,
    this.stressedBodyRegions = const [],
    this.contraindicatedForMovements = const [],
    this.contraindicatedForLimitations = const [],
    this.minimumAge,
    this.maximumAge,
    this.requiresMedicalClearance = false,
    this.formRiskLevel = RiskLevel.low,
    required this.instructions,
    this.media = const ExerciseMedia(),
    this.educationalResources = const [],
    this.variations = const [],
    this.statGains = const StatGains(),
    this.baseXp = 10,
    this.unlocksAttribute,
    this.attributeUnlockThreshold,
    this.isTimeBased = false,
    this.defaultReps,
    this.defaultDurationSeconds,
    this.defaultSets = 3,
    this.restBetweenSetsSeconds = 60,
    this.estimatedTimePerSetSeconds = 45,
    this.tags = const [],
    this.libraryId,
    this.dateAdded,
    this.isCore = true,
  });

  // -------------------------------------------------------------------------
  // COMPUTED PROPERTIES
  // -------------------------------------------------------------------------

  /// Total estimated time to complete all sets (seconds)
  int get totalEstimatedTimeSeconds {
    final setTime = estimatedTimePerSetSeconds;
    final restTime = (defaultSets - 1) * restBetweenSetsSeconds;
    return (defaultSets * setTime) + restTime;
  }

  /// Is this a bodyweight exercise?
  bool get isBodyweight => 
      requiredEquipment.isEmpty || 
      (requiredEquipment.length == 1 && requiredEquipment.contains(Equipment.none));

  /// Can this exercise be done at home with no equipment?
  bool get isHomeWorkoutFriendly => isBodyweight && minimumSpaceRequired <= 4.0;

  /// Primary stat this exercise builds
  PlayerStat get primaryStat => statGains.primaryStat;

  // -------------------------------------------------------------------------
  // SAFETY CHECKS
  // -------------------------------------------------------------------------

  /// Checks if this exercise is safe for a user given their profile.
  /// Returns a list of reasons if unsafe, empty list if safe.
  /// 
  /// IMPORTANT: This is a critical safety function. Always call this
  /// before including an exercise in a workout.
  List<String> checkSafetyForUser({
    required List<Injury> injuries,
    required List<PhysicalLimitation> limitations,
    required int? userAge,
    required bool hasMedicalClearance,
    required List<Equipment> userEquipment,
  }) {
    final issues = <String>[];

    // Check age restrictions
    if (userAge != null) {
      if (minimumAge != null && userAge < minimumAge!) {
        issues.add('Minimum age requirement not met (${minimumAge} years)');
      }
      if (maximumAge != null && userAge > maximumAge!) {
        issues.add('Maximum age exceeded (${maximumAge} years)');
      }
    }

    // Check medical clearance
    if (requiresMedicalClearance && !hasMedicalClearance) {
      issues.add('Medical clearance recommended before attempting');
    }

    // Check injuries
    for (final injury in injuries) {
      if (injury.status == InjuryStatus.active || 
          injury.status == InjuryStatus.recovering) {
        // Check body regions
        if (stressedBodyRegions.contains(injury.bodyRegion)) {
          issues.add('Stresses injured area: ${injury.bodyRegion.name}');
        }
        // Check contraindicated movements
        for (final movement in injury.contraindicatedMovements) {
          if (movementPatterns.contains(movement)) {
            issues.add('Uses contraindicated movement: ${movement.name}');
          }
        }
        // Check specific exercise contraindications
        if (injury.contraindicatedExerciseIds.contains(id)) {
          issues.add('Specifically contraindicated for injury: ${injury.description}');
        }
      }
    }

    // Check physical limitations
    for (final limitation in limitations) {
      if (contraindicatedForLimitations.contains(limitation)) {
        issues.add('Contraindicated for: ${limitation.name}');
      }
    }

    // Check equipment
    for (final required in requiredEquipment) {
      if (required != Equipment.none && !userEquipment.contains(required)) {
        issues.add('Missing required equipment: ${required.name}');
      }
    }

    return issues;
  }

  /// Quick check if exercise is safe (no detailed reasons)
  bool isSafeForUser({
    required List<Injury> injuries,
    required List<PhysicalLimitation> limitations,
    required int? userAge,
    required bool hasMedicalClearance,
    required List<Equipment> userEquipment,
  }) {
    return checkSafetyForUser(
      injuries: injuries,
      limitations: limitations,
      userAge: userAge,
      hasMedicalClearance: hasMedicalClearance,
      userEquipment: userEquipment,
    ).isEmpty;
  }

  // -------------------------------------------------------------------------
  // COPY WITH
  // -------------------------------------------------------------------------

  Exercise copyWith({
    String? id,
    String? name,
    List<String>? aliases,
    String? description,
    ExerciseCategory? category,
    List<ExerciseType>? exerciseTypes,
    List<MovementPattern>? movementPatterns,
    DifficultyLevel? difficulty,
    List<MuscleGroup>? primaryMuscles,
    List<MuscleGroup>? secondaryMuscles,
    List<Equipment>? requiredEquipment,
    List<Equipment>? optionalEquipment,
    double? minimumSpaceRequired,
    bool? outdoorFriendly,
    List<BodyRegion>? stressedBodyRegions,
    List<MovementPattern>? contraindicatedForMovements,
    List<PhysicalLimitation>? contraindicatedForLimitations,
    int? minimumAge,
    int? maximumAge,
    bool? requiresMedicalClearance,
    RiskLevel? formRiskLevel,
    ExerciseInstructions? instructions,
    ExerciseMedia? media,
    List<EducationalResource>? educationalResources,
    List<ExerciseVariation>? variations,
    StatGains? statGains,
    int? baseXp,
    SpecialAttribute? unlocksAttribute,
    int? attributeUnlockThreshold,
    bool? isTimeBased,
    int? defaultReps,
    int? defaultDurationSeconds,
    int? defaultSets,
    int? restBetweenSetsSeconds,
    int? estimatedTimePerSetSeconds,
    List<String>? tags,
    String? libraryId,
    DateTime? dateAdded,
    bool? isCore,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      aliases: aliases ?? this.aliases,
      description: description ?? this.description,
      category: category ?? this.category,
      exerciseTypes: exerciseTypes ?? this.exerciseTypes,
      movementPatterns: movementPatterns ?? this.movementPatterns,
      difficulty: difficulty ?? this.difficulty,
      primaryMuscles: primaryMuscles ?? this.primaryMuscles,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      requiredEquipment: requiredEquipment ?? this.requiredEquipment,
      optionalEquipment: optionalEquipment ?? this.optionalEquipment,
      minimumSpaceRequired: minimumSpaceRequired ?? this.minimumSpaceRequired,
      outdoorFriendly: outdoorFriendly ?? this.outdoorFriendly,
      stressedBodyRegions: stressedBodyRegions ?? this.stressedBodyRegions,
      contraindicatedForMovements: contraindicatedForMovements ?? this.contraindicatedForMovements,
      contraindicatedForLimitations: contraindicatedForLimitations ?? this.contraindicatedForLimitations,
      minimumAge: minimumAge ?? this.minimumAge,
      maximumAge: maximumAge ?? this.maximumAge,
      requiresMedicalClearance: requiresMedicalClearance ?? this.requiresMedicalClearance,
      formRiskLevel: formRiskLevel ?? this.formRiskLevel,
      instructions: instructions ?? this.instructions,
      media: media ?? this.media,
      educationalResources: educationalResources ?? this.educationalResources,
      variations: variations ?? this.variations,
      statGains: statGains ?? this.statGains,
      baseXp: baseXp ?? this.baseXp,
      unlocksAttribute: unlocksAttribute ?? this.unlocksAttribute,
      attributeUnlockThreshold: attributeUnlockThreshold ?? this.attributeUnlockThreshold,
      isTimeBased: isTimeBased ?? this.isTimeBased,
      defaultReps: defaultReps ?? this.defaultReps,
      defaultDurationSeconds: defaultDurationSeconds ?? this.defaultDurationSeconds,
      defaultSets: defaultSets ?? this.defaultSets,
      restBetweenSetsSeconds: restBetweenSetsSeconds ?? this.restBetweenSetsSeconds,
      estimatedTimePerSetSeconds: estimatedTimePerSetSeconds ?? this.estimatedTimePerSetSeconds,
      tags: tags ?? this.tags,
      libraryId: libraryId ?? this.libraryId,
      dateAdded: dateAdded ?? this.dateAdded,
      isCore: isCore ?? this.isCore,
    );
  }

  // -------------------------------------------------------------------------
  // JSON SERIALIZATION
  // -------------------------------------------------------------------------

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'aliases': aliases,
      'description': description,
      'category': category.name,
      'exerciseTypes': exerciseTypes.map((e) => e.name).toList(),
      'movementPatterns': movementPatterns.map((m) => m.name).toList(),
      'difficulty': difficulty.name,
      'primaryMuscles': primaryMuscles.map((m) => m.name).toList(),
      'secondaryMuscles': secondaryMuscles.map((m) => m.name).toList(),
      'requiredEquipment': requiredEquipment.map((e) => e.name).toList(),
      'optionalEquipment': optionalEquipment.map((e) => e.name).toList(),
      'minimumSpaceRequired': minimumSpaceRequired,
      'outdoorFriendly': outdoorFriendly,
      'stressedBodyRegions': stressedBodyRegions.map((b) => b.name).toList(),
      'contraindicatedForMovements': contraindicatedForMovements.map((m) => m.name).toList(),
      'contraindicatedForLimitations': contraindicatedForLimitations.map((l) => l.name).toList(),
      'minimumAge': minimumAge,
      'maximumAge': maximumAge,
      'requiresMedicalClearance': requiresMedicalClearance,
      'formRiskLevel': formRiskLevel.name,
      'instructions': instructions.toJson(),
      'media': media.toJson(),
      'educationalResources': educationalResources.map((r) => r.toJson()).toList(),
      'variations': variations.map((v) => v.toJson()).toList(),
      'statGains': statGains.toJson(),
      'baseXp': baseXp,
      'unlocksAttribute': unlocksAttribute?.name,
      'attributeUnlockThreshold': attributeUnlockThreshold,
      'isTimeBased': isTimeBased,
      'defaultReps': defaultReps,
      'defaultDurationSeconds': defaultDurationSeconds,
      'defaultSets': defaultSets,
      'restBetweenSetsSeconds': restBetweenSetsSeconds,
      'estimatedTimePerSetSeconds': estimatedTimePerSetSeconds,
      'tags': tags,
      'libraryId': libraryId,
      'dateAdded': dateAdded?.toIso8601String(),
      'isCore': isCore,
    };
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      aliases: List<String>.from(json['aliases'] as List? ?? []),
      description: json['description'] as String,
      category: ExerciseCategory.values.firstWhere((e) => e.name == json['category']),
      exerciseTypes: (json['exerciseTypes'] as List<dynamic>?)
          ?.map((e) => ExerciseType.values.firstWhere((t) => t.name == e))
          .toList() ?? [],
      movementPatterns: (json['movementPatterns'] as List<dynamic>?)
          ?.map((m) => MovementPattern.values.firstWhere((p) => p.name == m))
          .toList() ?? [],
      difficulty: DifficultyLevel.values.firstWhere((e) => e.name == json['difficulty']),
      primaryMuscles: (json['primaryMuscles'] as List<dynamic>)
          .map((m) => MuscleGroup.values.firstWhere((g) => g.name == m))
          .toList(),
      secondaryMuscles: (json['secondaryMuscles'] as List<dynamic>?)
          ?.map((m) => MuscleGroup.values.firstWhere((g) => g.name == m))
          .toList() ?? [],
      requiredEquipment: (json['requiredEquipment'] as List<dynamic>?)
          ?.map((e) => Equipment.values.firstWhere((eq) => eq.name == e))
          .toList() ?? [],
      optionalEquipment: (json['optionalEquipment'] as List<dynamic>?)
          ?.map((e) => Equipment.values.firstWhere((eq) => eq.name == e))
          .toList() ?? [],
      minimumSpaceRequired: (json['minimumSpaceRequired'] as num?)?.toDouble() ?? 2.0,
      outdoorFriendly: json['outdoorFriendly'] as bool? ?? true,
      stressedBodyRegions: (json['stressedBodyRegions'] as List<dynamic>?)
          ?.map((b) => BodyRegion.values.firstWhere((r) => r.name == b))
          .toList() ?? [],
      contraindicatedForMovements: (json['contraindicatedForMovements'] as List<dynamic>?)
          ?.map((m) => MovementPattern.values.firstWhere((p) => p.name == m))
          .toList() ?? [],
      contraindicatedForLimitations: (json['contraindicatedForLimitations'] as List<dynamic>?)
          ?.map((l) => PhysicalLimitation.values.firstWhere((p) => p.name == l))
          .toList() ?? [],
      minimumAge: json['minimumAge'] as int?,
      maximumAge: json['maximumAge'] as int?,
      requiresMedicalClearance: json['requiresMedicalClearance'] as bool? ?? false,
      formRiskLevel: RiskLevel.values.firstWhere(
        (e) => e.name == json['formRiskLevel'],
        orElse: () => RiskLevel.low,
      ),
      instructions: ExerciseInstructions.fromJson(json['instructions'] as Map<String, dynamic>),
      media: json['media'] != null 
          ? ExerciseMedia.fromJson(json['media'] as Map<String, dynamic>)
          : const ExerciseMedia(),
      educationalResources: (json['educationalResources'] as List<dynamic>?)
          ?.map((r) => EducationalResource.fromJson(r as Map<String, dynamic>))
          .toList() ?? [],
      variations: (json['variations'] as List<dynamic>?)
          ?.map((v) => ExerciseVariation.fromJson(v as Map<String, dynamic>))
          .toList() ?? [],
      statGains: json['statGains'] != null
          ? StatGains.fromJson(json['statGains'] as Map<String, dynamic>)
          : const StatGains(),
      baseXp: json['baseXp'] as int? ?? 10,
      unlocksAttribute: json['unlocksAttribute'] != null
          ? SpecialAttribute.values.firstWhere((e) => e.name == json['unlocksAttribute'])
          : null,
      attributeUnlockThreshold: json['attributeUnlockThreshold'] as int?,
      isTimeBased: json['isTimeBased'] as bool? ?? false,
      defaultReps: json['defaultReps'] as int?,
      defaultDurationSeconds: json['defaultDurationSeconds'] as int?,
      defaultSets: json['defaultSets'] as int? ?? 3,
      restBetweenSetsSeconds: json['restBetweenSetsSeconds'] as int? ?? 60,
      estimatedTimePerSetSeconds: json['estimatedTimePerSetSeconds'] as int? ?? 45,
      tags: List<String>.from(json['tags'] as List? ?? []),
      libraryId: json['libraryId'] as String?,
      dateAdded: json['dateAdded'] != null 
          ? DateTime.parse(json['dateAdded'] as String)
          : null,
      isCore: json['isCore'] as bool? ?? true,
    );
  }
}

/// Risk level for exercise form
enum RiskLevel {
  /// Low risk of injury even with imperfect form
  low,
  
  /// Moderate risk, proper form important
  moderate,
  
  /// High risk, excellent form essential
  high,
  
  /// Very high risk, professional guidance recommended
  veryHigh,
}
