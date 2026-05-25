/// ============================================================================
/// FITNESS RPG - WORKOUT MODEL
/// ============================================================================
/// 
/// This file defines workout structures that combine exercises into
/// complete training sessions.
/// 
/// Key Components:
/// - WorkoutExercise: An exercise configured for a specific workout
/// - WorkoutSection: A group of exercises (warmup, main, cooldown)
/// - Workout: A complete workout session template
/// - WorkoutPlan: A weekly/periodic training plan
/// 
/// ============================================================================

import 'enums.dart';
import 'exercise.dart';

// =============================================================================
// WORKOUT EXERCISE MODEL
// =============================================================================

/// An exercise as configured within a workout.
/// Contains workout-specific settings like sets, reps, and rest times.
/// 
/// This is different from the Exercise model - Exercise defines the exercise
/// itself, while WorkoutExercise defines how it's used in a specific workout.
class WorkoutExercise {
  /// Unique identifier for this workout exercise instance
  final String id;
  
  /// Reference to the base exercise
  final String exerciseId;
  
  /// Cached exercise name (for display without lookup)
  final String exerciseName;
  
  /// Order within the workout section
  final int order;
  
  /// Number of sets to perform
  final int sets;
  
  /// Reps per set (null if time-based)
  final int? reps;
  
  /// Duration per set in seconds (null if rep-based)
  final int? durationSeconds;
  
  /// Rest time between sets in seconds
  final int restBetweenSetsSeconds;
  
  /// Rest time after completing all sets (before next exercise)
  final int restAfterExerciseSeconds;
  
  /// Weight/resistance to use (kg, null if bodyweight)
  final double? weightKg;
  
  /// Resistance band color/level (if applicable)
  final String? resistanceBandLevel;
  
  /// Notes specific to this workout configuration
  final String? notes;
  
  /// Is this a superset with the next exercise?
  final bool isSupersetWithNext;
  
  /// Target RPE (Rate of Perceived Exertion, 1-10 scale)
  final int? targetRpe;

  const WorkoutExercise({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.order,
    this.sets = 3,
    this.reps,
    this.durationSeconds,
    this.restBetweenSetsSeconds = 60,
    this.restAfterExerciseSeconds = 90,
    this.weightKg,
    this.resistanceBandLevel,
    this.notes,
    this.isSupersetWithNext = false,
    this.targetRpe,
  });

  /// Is this exercise time-based?
  bool get isTimeBased => durationSeconds != null;

  /// Is this exercise rep-based?
  bool get isRepBased => reps != null;

  /// Estimated total time for this exercise (seconds)
  int get estimatedTotalTimeSeconds {
    final setTime = durationSeconds ?? 30; // Assume 30 seconds per set if rep-based
    final restBetween = (sets - 1) * restBetweenSetsSeconds;
    return (sets * setTime) + restBetween + restAfterExerciseSeconds;
  }

  /// Creates a summary string (e.g., "3x10" or "3x30s")
  String get summary {
    if (isTimeBased) {
      return '${sets}x${durationSeconds}s';
    } else if (isRepBased) {
      return '${sets}x$reps';
    }
    return '${sets} sets';
  }

  WorkoutExercise copyWith({
    String? id,
    String? exerciseId,
    String? exerciseName,
    int? order,
    int? sets,
    int? reps,
    int? durationSeconds,
    int? restBetweenSetsSeconds,
    int? restAfterExerciseSeconds,
    double? weightKg,
    String? resistanceBandLevel,
    String? notes,
    bool? isSupersetWithNext,
    int? targetRpe,
  }) {
    return WorkoutExercise(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      order: order ?? this.order,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      restBetweenSetsSeconds: restBetweenSetsSeconds ?? this.restBetweenSetsSeconds,
      restAfterExerciseSeconds: restAfterExerciseSeconds ?? this.restAfterExerciseSeconds,
      weightKg: weightKg ?? this.weightKg,
      resistanceBandLevel: resistanceBandLevel ?? this.resistanceBandLevel,
      notes: notes ?? this.notes,
      isSupersetWithNext: isSupersetWithNext ?? this.isSupersetWithNext,
      targetRpe: targetRpe ?? this.targetRpe,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'order': order,
      'sets': sets,
      'reps': reps,
      'durationSeconds': durationSeconds,
      'restBetweenSetsSeconds': restBetweenSetsSeconds,
      'restAfterExerciseSeconds': restAfterExerciseSeconds,
      'weightKg': weightKg,
      'resistanceBandLevel': resistanceBandLevel,
      'notes': notes,
      'isSupersetWithNext': isSupersetWithNext,
      'targetRpe': targetRpe,
    };
  }

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      id: json['id'] as String,
      exerciseId: json['exerciseId'] as String,
      exerciseName: json['exerciseName'] as String,
      order: json['order'] as int,
      sets: json['sets'] as int? ?? 3,
      reps: json['reps'] as int?,
      durationSeconds: json['durationSeconds'] as int?,
      restBetweenSetsSeconds: json['restBetweenSetsSeconds'] as int? ?? 60,
      restAfterExerciseSeconds: json['restAfterExerciseSeconds'] as int? ?? 90,
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      resistanceBandLevel: json['resistanceBandLevel'] as String?,
      notes: json['notes'] as String?,
      isSupersetWithNext: json['isSupersetWithNext'] as bool? ?? false,
      targetRpe: json['targetRpe'] as int?,
    );
  }
}

// =============================================================================
// WORKOUT SECTION MODEL
// =============================================================================

/// A section within a workout (e.g., warmup, main workout, cooldown).
/// Helps organize exercises into logical groups.
class WorkoutSection {
  /// Section identifier
  final String id;
  
  /// Display name of the section
  final String name;
  
  /// Type of section
  final SectionType type;
  
  /// Exercises in this section
  final List<WorkoutExercise> exercises;
  
  /// Optional instructions for this section
  final String? instructions;
  
  /// Order within the workout
  final int order;

  const WorkoutSection({
    required this.id,
    required this.name,
    required this.type,
    required this.exercises,
    this.instructions,
    required this.order,
  });

  /// Total estimated time for this section
  int get estimatedTimeSeconds {
    return exercises.fold(0, (sum, ex) => sum + ex.estimatedTotalTimeSeconds);
  }

  /// Number of exercises in this section
  int get exerciseCount => exercises.length;

  WorkoutSection copyWith({
    String? id,
    String? name,
    SectionType? type,
    List<WorkoutExercise>? exercises,
    String? instructions,
    int? order,
  }) {
    return WorkoutSection(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      exercises: exercises ?? this.exercises,
      instructions: instructions ?? this.instructions,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'instructions': instructions,
      'order': order,
    };
  }

  factory WorkoutSection.fromJson(Map<String, dynamic> json) {
    return WorkoutSection(
      id: json['id'] as String,
      name: json['name'] as String,
      type: SectionType.values.firstWhere((e) => e.name == json['type']),
      exercises: (json['exercises'] as List<dynamic>)
          .map((e) => WorkoutExercise.fromJson(e as Map<String, dynamic>))
          .toList(),
      instructions: json['instructions'] as String?,
      order: json['order'] as int,
    );
  }
}

/// Types of workout sections
enum SectionType {
  /// Preparation and warmup exercises
  warmup,
  
  /// Dynamic stretching/mobility
  mobility,
  
  /// Main workout exercises
  main,
  
  /// High-intensity finisher
  finisher,
  
  /// Cool-down and static stretching
  cooldown,
  
  /// Optional bonus exercises
  bonus,
}

// =============================================================================
// MAIN WORKOUT MODEL
// =============================================================================

/// A complete workout template.
/// 
/// Workouts are templates that define a training session. They can be:
/// - Generated dynamically based on user profile
/// - Pre-defined in the workout library
/// - Custom-created by the user
/// 
/// Example usage:
/// ```dart
/// final workout = Workout(
///   id: 'wk_001',
///   name: 'Full Body Beginner',
///   description: 'A gentle full-body workout for beginners',
///   category: ExerciseCategory.strength,
///   difficulty: DifficultyLevel.beginner,
///   sections: [warmupSection, mainSection, cooldownSection],
///   // ... other fields
/// );
/// ```
class Workout {
  // -------------------------------------------------------------------------
  // IDENTITY
  // -------------------------------------------------------------------------
  
  /// Unique identifier
  final String id;
  
  /// Display name
  final String name;
  
  /// Brief description
  final String description;
  
  /// Detailed overview shown before starting
  final String? overview;
  
  // -------------------------------------------------------------------------
  // CLASSIFICATION
  // -------------------------------------------------------------------------
  
  /// Primary category
  final ExerciseCategory category;
  
  /// Secondary categories (if hybrid workout)
  final List<ExerciseCategory> secondaryCategories;
  
  /// Difficulty level
  final DifficultyLevel difficulty;
  
  /// Target muscle groups (for strength workouts)
  final List<MuscleGroup> targetMuscles;
  
  // -------------------------------------------------------------------------
  // STRUCTURE
  // -------------------------------------------------------------------------
  
  /// Workout sections containing exercises
  final List<WorkoutSection> sections;
  
  // -------------------------------------------------------------------------
  // REQUIREMENTS
  // -------------------------------------------------------------------------
  
  /// Equipment needed for this workout
  final List<Equipment> requiredEquipment;
  
  /// Optional equipment that can enhance the workout
  final List<Equipment> optionalEquipment;
  
  /// Minimum space needed (square meters)
  final double minimumSpaceRequired;
  
  /// Can this workout be done outdoors?
  final bool outdoorFriendly;
  
  // -------------------------------------------------------------------------
  // TIMING
  // -------------------------------------------------------------------------
  
  /// Estimated total duration (seconds)
  final int estimatedDurationSeconds;
  
  // -------------------------------------------------------------------------
  // RPG INTEGRATION
  // -------------------------------------------------------------------------
  
  /// Aggregate stat gains for completing this workout
  final StatGains totalStatGains;
  
  /// Base XP for completing the workout
  final int baseXp;
  
  /// Bonus XP multiplier for perfect completion
  final double perfectCompletionMultiplier;
  
  // -------------------------------------------------------------------------
  // METADATA
  // -------------------------------------------------------------------------
  
  /// Tags for searchability
  final List<String> tags;
  
  /// Is this a system-generated workout?
  final bool isGenerated;
  
  /// Is this a custom user-created workout?
  final bool isCustom;
  
  /// Source library/pack
  final String? libraryId;
  
  /// Date created
  final DateTime? dateCreated;
  
  /// Creator (user ID or "system")
  final String? createdBy;
  
  /// Thumbnail image URL
  final String? thumbnailUrl;

  const Workout({
    required this.id,
    required this.name,
    required this.description,
    this.overview,
    required this.category,
    this.secondaryCategories = const [],
    required this.difficulty,
    this.targetMuscles = const [],
    required this.sections,
    this.requiredEquipment = const [],
    this.optionalEquipment = const [],
    this.minimumSpaceRequired = 2.0,
    this.outdoorFriendly = true,
    int? estimatedDurationSeconds,
    this.totalStatGains = const StatGains(),
    this.baseXp = 100,
    this.perfectCompletionMultiplier = 1.5,
    this.tags = const [],
    this.isGenerated = false,
    this.isCustom = false,
    this.libraryId,
    this.dateCreated,
    this.createdBy,
    this.thumbnailUrl,
  }) : estimatedDurationSeconds = estimatedDurationSeconds ?? 
           sections.fold(0, (sum, s) => sum + s.estimatedTimeSeconds);

  // -------------------------------------------------------------------------
  // COMPUTED PROPERTIES
  // -------------------------------------------------------------------------

  /// Total number of exercises across all sections
  int get totalExerciseCount =>
      sections.fold(0, (sum, s) => sum + s.exerciseCount);

  /// Get all exercises in order
  List<WorkoutExercise> get allExercises {
    final sorted = List<WorkoutSection>.from(sections)
      ..sort((a, b) => a.order.compareTo(b.order));
    return sorted.expand((s) => s.exercises).toList();
  }

  /// Estimated duration formatted as string (e.g., "30 min")
  String get durationFormatted {
    final minutes = (estimatedDurationSeconds / 60).round();
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes == 0) {
      return '$hours hr';
    }
    return '$hours hr $remainingMinutes min';
  }

  /// Is this a bodyweight-only workout?
  bool get isBodyweight =>
      requiredEquipment.isEmpty ||
      (requiredEquipment.length == 1 && requiredEquipment.contains(Equipment.none));

  /// Get warmup section (if exists)
  WorkoutSection? get warmupSection =>
      sections.where((s) => s.type == SectionType.warmup).firstOrNull;

  /// Get main workout section
  WorkoutSection? get mainSection =>
      sections.where((s) => s.type == SectionType.main).firstOrNull;

  /// Get cooldown section (if exists)
  WorkoutSection? get cooldownSection =>
      sections.where((s) => s.type == SectionType.cooldown).firstOrNull;

  // -------------------------------------------------------------------------
  // COPY WITH
  // -------------------------------------------------------------------------

  Workout copyWith({
    String? id,
    String? name,
    String? description,
    String? overview,
    ExerciseCategory? category,
    List<ExerciseCategory>? secondaryCategories,
    DifficultyLevel? difficulty,
    List<MuscleGroup>? targetMuscles,
    List<WorkoutSection>? sections,
    List<Equipment>? requiredEquipment,
    List<Equipment>? optionalEquipment,
    double? minimumSpaceRequired,
    bool? outdoorFriendly,
    int? estimatedDurationSeconds,
    StatGains? totalStatGains,
    int? baseXp,
    double? perfectCompletionMultiplier,
    List<String>? tags,
    bool? isGenerated,
    bool? isCustom,
    String? libraryId,
    DateTime? dateCreated,
    String? createdBy,
    String? thumbnailUrl,
  }) {
    return Workout(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      overview: overview ?? this.overview,
      category: category ?? this.category,
      secondaryCategories: secondaryCategories ?? this.secondaryCategories,
      difficulty: difficulty ?? this.difficulty,
      targetMuscles: targetMuscles ?? this.targetMuscles,
      sections: sections ?? this.sections,
      requiredEquipment: requiredEquipment ?? this.requiredEquipment,
      optionalEquipment: optionalEquipment ?? this.optionalEquipment,
      minimumSpaceRequired: minimumSpaceRequired ?? this.minimumSpaceRequired,
      outdoorFriendly: outdoorFriendly ?? this.outdoorFriendly,
      estimatedDurationSeconds: estimatedDurationSeconds ?? this.estimatedDurationSeconds,
      totalStatGains: totalStatGains ?? this.totalStatGains,
      baseXp: baseXp ?? this.baseXp,
      perfectCompletionMultiplier: perfectCompletionMultiplier ?? this.perfectCompletionMultiplier,
      tags: tags ?? this.tags,
      isGenerated: isGenerated ?? this.isGenerated,
      isCustom: isCustom ?? this.isCustom,
      libraryId: libraryId ?? this.libraryId,
      dateCreated: dateCreated ?? this.dateCreated,
      createdBy: createdBy ?? this.createdBy,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
    );
  }

  // -------------------------------------------------------------------------
  // JSON SERIALIZATION
  // -------------------------------------------------------------------------

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'overview': overview,
      'category': category.name,
      'secondaryCategories': secondaryCategories.map((c) => c.name).toList(),
      'difficulty': difficulty.name,
      'targetMuscles': targetMuscles.map((m) => m.name).toList(),
      'sections': sections.map((s) => s.toJson()).toList(),
      'requiredEquipment': requiredEquipment.map((e) => e.name).toList(),
      'optionalEquipment': optionalEquipment.map((e) => e.name).toList(),
      'minimumSpaceRequired': minimumSpaceRequired,
      'outdoorFriendly': outdoorFriendly,
      'estimatedDurationSeconds': estimatedDurationSeconds,
      'totalStatGains': totalStatGains.toJson(),
      'baseXp': baseXp,
      'perfectCompletionMultiplier': perfectCompletionMultiplier,
      'tags': tags,
      'isGenerated': isGenerated,
      'isCustom': isCustom,
      'libraryId': libraryId,
      'dateCreated': dateCreated?.toIso8601String(),
      'createdBy': createdBy,
      'thumbnailUrl': thumbnailUrl,
    };
  }

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      overview: json['overview'] as String?,
      category: ExerciseCategory.values.firstWhere((e) => e.name == json['category']),
      secondaryCategories: (json['secondaryCategories'] as List<dynamic>?)
          ?.map((c) => ExerciseCategory.values.firstWhere((e) => e.name == c))
          .toList() ?? [],
      difficulty: DifficultyLevel.values.firstWhere((e) => e.name == json['difficulty']),
      targetMuscles: (json['targetMuscles'] as List<dynamic>?)
          ?.map((m) => MuscleGroup.values.firstWhere((g) => g.name == m))
          .toList() ?? [],
      sections: (json['sections'] as List<dynamic>)
          .map((s) => WorkoutSection.fromJson(s as Map<String, dynamic>))
          .toList(),
      requiredEquipment: (json['requiredEquipment'] as List<dynamic>?)
          ?.map((e) => Equipment.values.firstWhere((eq) => eq.name == e))
          .toList() ?? [],
      optionalEquipment: (json['optionalEquipment'] as List<dynamic>?)
          ?.map((e) => Equipment.values.firstWhere((eq) => eq.name == e))
          .toList() ?? [],
      minimumSpaceRequired: (json['minimumSpaceRequired'] as num?)?.toDouble() ?? 2.0,
      outdoorFriendly: json['outdoorFriendly'] as bool? ?? true,
      estimatedDurationSeconds: json['estimatedDurationSeconds'] as int?,
      totalStatGains: json['totalStatGains'] != null
          ? StatGains.fromJson(json['totalStatGains'] as Map<String, dynamic>)
          : const StatGains(),
      baseXp: json['baseXp'] as int? ?? 100,
      perfectCompletionMultiplier: (json['perfectCompletionMultiplier'] as num?)?.toDouble() ?? 1.5,
      tags: List<String>.from(json['tags'] as List? ?? []),
      isGenerated: json['isGenerated'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
      libraryId: json['libraryId'] as String?,
      dateCreated: json['dateCreated'] != null 
          ? DateTime.parse(json['dateCreated'] as String)
          : null,
      createdBy: json['createdBy'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
    );
  }
}

// =============================================================================
// WORKOUT PLAN MODEL
// =============================================================================

/// A scheduled workout within a plan.
class ScheduledWorkout {
  /// Reference to the workout
  final String workoutId;
  
  /// Cached workout name
  final String workoutName;
  
  /// Day of the week (or day number in plan)
  final int dayNumber;
  
  /// Specific date (if calendar-based)
  final DateTime? scheduledDate;
  
  /// Is this a rest day instead of a workout?
  final bool isRestDay;
  
  /// Notes for this scheduled workout
  final String? notes;

  const ScheduledWorkout({
    required this.workoutId,
    required this.workoutName,
    required this.dayNumber,
    this.scheduledDate,
    this.isRestDay = false,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'workoutId': workoutId,
      'workoutName': workoutName,
      'dayNumber': dayNumber,
      'scheduledDate': scheduledDate?.toIso8601String(),
      'isRestDay': isRestDay,
      'notes': notes,
    };
  }

  factory ScheduledWorkout.fromJson(Map<String, dynamic> json) {
    return ScheduledWorkout(
      workoutId: json['workoutId'] as String,
      workoutName: json['workoutName'] as String,
      dayNumber: json['dayNumber'] as int,
      scheduledDate: json['scheduledDate'] != null
          ? DateTime.parse(json['scheduledDate'] as String)
          : null,
      isRestDay: json['isRestDay'] as bool? ?? false,
      notes: json['notes'] as String?,
    );
  }
}

/// A weekly or periodic workout plan.
/// 
/// Workout plans organize multiple workouts into a structured program.
/// They can be used for:
/// - Weekly recurring schedules
/// - Multi-week programs (e.g., 8-week transformation)
/// - Daily workout suggestions
class WorkoutPlan {
  /// Unique identifier
  final String id;
  
  /// Plan name
  final String name;
  
  /// Description of the plan
  final String description;
  
  /// Number of days in the plan cycle
  final int cycleDays;
  
  /// Scheduled workouts
  final List<ScheduledWorkout> schedule;
  
  /// Target fitness goals
  final List<FitnessGoal> targetGoals;
  
  /// Difficulty level
  final DifficultyLevel difficulty;
  
  /// Is this plan active?
  final bool isActive;
  
  /// When the plan started
  final DateTime? startDate;
  
  /// When the plan ends (null = ongoing)
  final DateTime? endDate;
  
  /// Is this a system-generated plan?
  final bool isGenerated;
  
  /// Date created
  final DateTime dateCreated;

  const WorkoutPlan({
    required this.id,
    required this.name,
    required this.description,
    this.cycleDays = 7, // Default to weekly
    required this.schedule,
    this.targetGoals = const [],
    required this.difficulty,
    this.isActive = true,
    this.startDate,
    this.endDate,
    this.isGenerated = false,
    required this.dateCreated,
  });

  /// Number of workout days (non-rest days)
  int get workoutDaysCount => 
      schedule.where((s) => !s.isRestDay).length;

  /// Number of rest days
  int get restDaysCount => 
      schedule.where((s) => s.isRestDay).length;

  /// Get today's workout (based on cycle)
  ScheduledWorkout? getWorkoutForDay(int dayInCycle) {
    final normalizedDay = dayInCycle % cycleDays;
    return schedule.where((s) => s.dayNumber == normalizedDay).firstOrNull;
  }

  WorkoutPlan copyWith({
    String? id,
    String? name,
    String? description,
    int? cycleDays,
    List<ScheduledWorkout>? schedule,
    List<FitnessGoal>? targetGoals,
    DifficultyLevel? difficulty,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
    bool? isGenerated,
    DateTime? dateCreated,
  }) {
    return WorkoutPlan(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      cycleDays: cycleDays ?? this.cycleDays,
      schedule: schedule ?? this.schedule,
      targetGoals: targetGoals ?? this.targetGoals,
      difficulty: difficulty ?? this.difficulty,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isGenerated: isGenerated ?? this.isGenerated,
      dateCreated: dateCreated ?? this.dateCreated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'cycleDays': cycleDays,
      'schedule': schedule.map((s) => s.toJson()).toList(),
      'targetGoals': targetGoals.map((g) => g.name).toList(),
      'difficulty': difficulty.name,
      'isActive': isActive,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'isGenerated': isGenerated,
      'dateCreated': dateCreated.toIso8601String(),
    };
  }

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    return WorkoutPlan(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      cycleDays: json['cycleDays'] as int? ?? 7,
      schedule: (json['schedule'] as List<dynamic>)
          .map((s) => ScheduledWorkout.fromJson(s as Map<String, dynamic>))
          .toList(),
      targetGoals: (json['targetGoals'] as List<dynamic>?)
          ?.map((g) => FitnessGoal.values.firstWhere((f) => f.name == g))
          .toList() ?? [],
      difficulty: DifficultyLevel.values.firstWhere((e) => e.name == json['difficulty']),
      isActive: json['isActive'] as bool? ?? true,
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : null,
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : null,
      isGenerated: json['isGenerated'] as bool? ?? false,
      dateCreated: DateTime.parse(json['dateCreated'] as String),
    );
  }
}
