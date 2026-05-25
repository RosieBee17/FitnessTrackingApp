/// ============================================================================
/// FITNESS RPG - WORKOUT LOG MODEL
/// ============================================================================
/// 
/// This file defines models for tracking completed workouts.
/// Workout logs are the source of truth for:
/// - Progress tracking
/// - RPG stat progression
/// - Achievement unlocking
/// - Streak calculation
/// 
/// Key Components:
/// - ExerciseLog: Record of a single exercise performance
/// - SetLog: Record of a single set within an exercise
/// - WorkoutLog: Complete record of a workout session
/// 
/// ============================================================================

import 'enums.dart';
import 'exercise.dart';
import 'workout.dart';

// =============================================================================
// SET LOG MODEL
// =============================================================================

/// Record of a single set performed within an exercise.
class SetLog {
  /// Set number (1-indexed)
  final int setNumber;
  
  /// Was this set completed?
  final bool completed;
  
  /// Reps performed (null if time-based)
  final int? repsCompleted;
  
  /// Target reps (for comparison)
  final int? targetReps;
  
  /// Duration in seconds (null if rep-based)
  final int? durationSeconds;
  
  /// Target duration (for comparison)
  final int? targetDurationSeconds;
  
  /// Weight used in kg (null if bodyweight)
  final double? weightKg;
  
  /// User's perceived effort (1-10 scale)
  final int? rpe;
  
  /// Notes for this specific set
  final String? notes;
  
  /// Timestamp when set was completed
  final DateTime? completedAt;

  const SetLog({
    required this.setNumber,
    required this.completed,
    this.repsCompleted,
    this.targetReps,
    this.durationSeconds,
    this.targetDurationSeconds,
    this.weightKg,
    this.rpe,
    this.notes,
    this.completedAt,
  });

  /// Was the target met or exceeded?
  bool get targetMet {
    if (!completed) return false;
    if (targetReps != null && repsCompleted != null) {
      return repsCompleted! >= targetReps!;
    }
    if (targetDurationSeconds != null && durationSeconds != null) {
      return durationSeconds! >= targetDurationSeconds!;
    }
    return completed;
  }

  /// Calculate completion percentage
  double get completionPercentage {
    if (!completed) return 0.0;
    if (targetReps != null && repsCompleted != null && targetReps! > 0) {
      return (repsCompleted! / targetReps!).clamp(0.0, 2.0);
    }
    if (targetDurationSeconds != null && durationSeconds != null && targetDurationSeconds! > 0) {
      return (durationSeconds! / targetDurationSeconds!).clamp(0.0, 2.0);
    }
    return 1.0;
  }

  SetLog copyWith({
    int? setNumber,
    bool? completed,
    int? repsCompleted,
    int? targetReps,
    int? durationSeconds,
    int? targetDurationSeconds,
    double? weightKg,
    int? rpe,
    String? notes,
    DateTime? completedAt,
  }) {
    return SetLog(
      setNumber: setNumber ?? this.setNumber,
      completed: completed ?? this.completed,
      repsCompleted: repsCompleted ?? this.repsCompleted,
      targetReps: targetReps ?? this.targetReps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      targetDurationSeconds: targetDurationSeconds ?? this.targetDurationSeconds,
      weightKg: weightKg ?? this.weightKg,
      rpe: rpe ?? this.rpe,
      notes: notes ?? this.notes,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'setNumber': setNumber,
      'completed': completed,
      'repsCompleted': repsCompleted,
      'targetReps': targetReps,
      'durationSeconds': durationSeconds,
      'targetDurationSeconds': targetDurationSeconds,
      'weightKg': weightKg,
      'rpe': rpe,
      'notes': notes,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory SetLog.fromJson(Map<String, dynamic> json) {
    return SetLog(
      setNumber: json['setNumber'] as int,
      completed: json['completed'] as bool,
      repsCompleted: json['repsCompleted'] as int?,
      targetReps: json['targetReps'] as int?,
      durationSeconds: json['durationSeconds'] as int?,
      targetDurationSeconds: json['targetDurationSeconds'] as int?,
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      rpe: json['rpe'] as int?,
      notes: json['notes'] as String?,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }
}

// =============================================================================
// EXERCISE LOG MODEL
// =============================================================================

/// Record of a single exercise performance within a workout.
class ExerciseLog {
  /// Unique identifier for this log entry
  final String id;
  
  /// Reference to the exercise
  final String exerciseId;
  
  /// Cached exercise name
  final String exerciseName;
  
  /// Order in the workout
  final int order;
  
  /// Individual set logs
  final List<SetLog> sets;
  
  /// Was this exercise fully completed?
  final bool completed;
  
  /// Was this exercise skipped?
  final bool skipped;
  
  /// Reason for skipping (if skipped)
  final String? skipReason;
  
  /// Total time spent on this exercise (seconds)
  final int? totalTimeSeconds;
  
  /// Notes for the exercise
  final String? notes;
  
  /// XP earned from this exercise
  final int xpEarned;
  
  /// Stat gains from this exercise
  final StatGains statGains;

  const ExerciseLog({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.order,
    required this.sets,
    required this.completed,
    this.skipped = false,
    this.skipReason,
    this.totalTimeSeconds,
    this.notes,
    this.xpEarned = 0,
    this.statGains = const StatGains(),
  });

  /// Number of sets completed
  int get setsCompleted => sets.where((s) => s.completed).length;

  /// Number of sets total
  int get setsTotal => sets.length;

  /// Total reps completed across all sets
  int get totalRepsCompleted => 
      sets.fold(0, (sum, s) => sum + (s.repsCompleted ?? 0));

  /// Total volume (reps * weight) for strength exercises
  double get totalVolume =>
      sets.fold(0.0, (sum, s) => 
          sum + ((s.repsCompleted ?? 0) * (s.weightKg ?? 0)));

  /// Average RPE across sets
  double? get averageRpe {
    final setsWithRpe = sets.where((s) => s.rpe != null);
    if (setsWithRpe.isEmpty) return null;
    return setsWithRpe.fold(0, (sum, s) => sum + s.rpe!) / setsWithRpe.length;
  }

  /// Completion percentage (0.0 to 1.0)
  double get completionPercentage {
    if (skipped) return 0.0;
    if (sets.isEmpty) return completed ? 1.0 : 0.0;
    return sets.fold(0.0, (sum, s) => sum + s.completionPercentage) / sets.length;
  }

  /// Was this a personal record for this exercise?
  /// (This would be calculated by comparing to historical data)
  bool isPRFor(List<ExerciseLog> history) {
    if (history.isEmpty) return true;
    
    // Check for volume PR
    final maxHistoricalVolume = history
        .map((e) => e.totalVolume)
        .reduce((a, b) => a > b ? a : b);
    if (totalVolume > maxHistoricalVolume) return true;
    
    // Check for rep PR on any set
    final historicalMaxReps = history
        .expand((e) => e.sets)
        .where((s) => s.repsCompleted != null)
        .map((s) => s.repsCompleted!)
        .fold(0, (a, b) => a > b ? a : b);
    final currentMaxReps = sets
        .where((s) => s.repsCompleted != null)
        .map((s) => s.repsCompleted!)
        .fold(0, (a, b) => a > b ? a : b);
    if (currentMaxReps > historicalMaxReps) return true;
    
    return false;
  }

  ExerciseLog copyWith({
    String? id,
    String? exerciseId,
    String? exerciseName,
    int? order,
    List<SetLog>? sets,
    bool? completed,
    bool? skipped,
    String? skipReason,
    int? totalTimeSeconds,
    String? notes,
    int? xpEarned,
    StatGains? statGains,
  }) {
    return ExerciseLog(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      order: order ?? this.order,
      sets: sets ?? this.sets,
      completed: completed ?? this.completed,
      skipped: skipped ?? this.skipped,
      skipReason: skipReason ?? this.skipReason,
      totalTimeSeconds: totalTimeSeconds ?? this.totalTimeSeconds,
      notes: notes ?? this.notes,
      xpEarned: xpEarned ?? this.xpEarned,
      statGains: statGains ?? this.statGains,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'order': order,
      'sets': sets.map((s) => s.toJson()).toList(),
      'completed': completed,
      'skipped': skipped,
      'skipReason': skipReason,
      'totalTimeSeconds': totalTimeSeconds,
      'notes': notes,
      'xpEarned': xpEarned,
      'statGains': statGains.toJson(),
    };
  }

  factory ExerciseLog.fromJson(Map<String, dynamic> json) {
    return ExerciseLog(
      id: json['id'] as String,
      exerciseId: json['exerciseId'] as String,
      exerciseName: json['exerciseName'] as String,
      order: json['order'] as int,
      sets: (json['sets'] as List<dynamic>)
          .map((s) => SetLog.fromJson(s as Map<String, dynamic>))
          .toList(),
      completed: json['completed'] as bool,
      skipped: json['skipped'] as bool? ?? false,
      skipReason: json['skipReason'] as String?,
      totalTimeSeconds: json['totalTimeSeconds'] as int?,
      notes: json['notes'] as String?,
      xpEarned: json['xpEarned'] as int? ?? 0,
      statGains: json['statGains'] != null
          ? StatGains.fromJson(json['statGains'] as Map<String, dynamic>)
          : const StatGains(),
    );
  }
}

// =============================================================================
// WORKOUT LOG MODEL
// =============================================================================

/// Status of a workout in progress or completed.
enum WorkoutStatus {
  /// Workout is scheduled but not started
  scheduled,
  
  /// Workout is currently in progress
  inProgress,
  
  /// Workout was completed
  completed,
  
  /// Workout was partially completed
  partiallyCompleted,
  
  /// Workout was abandoned/cancelled
  abandoned,
  
  /// Workout was skipped entirely
  skipped,
}

/// Complete record of a workout session.
/// 
/// This is the primary data structure for tracking user progress.
/// Every completed workout creates a WorkoutLog that feeds into:
/// - RPG progression (XP, stats)
/// - Achievement tracking
/// - Streak calculation
/// - Progress analytics
/// 
/// Example usage:
/// ```dart
/// final log = WorkoutLog(
///   id: 'log_001',
///   workoutId: 'wk_001',
///   workoutName: 'Full Body Beginner',
///   userId: 'user_001',
///   startedAt: DateTime.now(),
///   exercises: exerciseLogs,
///   status: WorkoutStatus.completed,
/// );
/// ```
class WorkoutLog {
  // -------------------------------------------------------------------------
  // IDENTITY
  // -------------------------------------------------------------------------
  
  /// Unique identifier for this log
  final String id;
  
  /// Reference to the workout template
  final String workoutId;
  
  /// Cached workout name
  final String workoutName;
  
  /// User who completed this workout
  final String userId;
  
  // -------------------------------------------------------------------------
  // TIMING
  // -------------------------------------------------------------------------
  
  /// When the workout was started
  final DateTime startedAt;
  
  /// When the workout was completed (null if in progress)
  final DateTime? completedAt;
  
  /// Total duration in seconds
  final int? totalDurationSeconds;
  
  /// Active workout time (excluding long rests/pauses)
  final int? activeTimeSeconds;
  
  // -------------------------------------------------------------------------
  // EXERCISE DATA
  // -------------------------------------------------------------------------
  
  /// Logs for each exercise in the workout
  final List<ExerciseLog> exercises;
  
  // -------------------------------------------------------------------------
  // STATUS & COMPLETION
  // -------------------------------------------------------------------------
  
  /// Current status of the workout
  final WorkoutStatus status;
  
  /// Overall completion percentage (0.0 to 1.0)
  final double completionPercentage;
  
  /// Was this a "perfect" completion (all exercises, all sets, all targets met)?
  final bool isPerfectCompletion;
  
  // -------------------------------------------------------------------------
  // RPG REWARDS
  // -------------------------------------------------------------------------
  
  /// Base XP earned
  final int baseXpEarned;
  
  /// Bonus XP (from streaks, perfect completion, etc.)
  final int bonusXpEarned;
  
  /// Total XP earned
  final int totalXpEarned;
  
  /// Aggregate stat gains
  final StatGains statGains;
  
  /// Achievements unlocked during this workout
  final List<String> achievementsUnlocked;
  
  /// Did user level up during this workout?
  final bool leveledUp;
  
  /// New level (if leveled up)
  final int? newLevel;
  
  // -------------------------------------------------------------------------
  // STREAK DATA
  // -------------------------------------------------------------------------
  
  /// Did this workout extend the streak?
  final bool extendsStreak;
  
  /// Current streak after this workout
  final int currentStreak;
  
  // -------------------------------------------------------------------------
  // USER FEEDBACK
  // -------------------------------------------------------------------------
  
  /// User's overall rating (1-5 stars)
  final int? userRating;
  
  /// How the user felt after the workout
  final PostWorkoutFeeling? postWorkoutFeeling;
  
  /// User notes about the workout
  final String? notes;
  
  // -------------------------------------------------------------------------
  // METADATA
  // -------------------------------------------------------------------------
  
  /// Location where workout was performed
  final WorkoutLocation? location;
  
  /// Date this log was created (for sync purposes)
  final DateTime dateCreated;

  const WorkoutLog({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.userId,
    required this.startedAt,
    this.completedAt,
    this.totalDurationSeconds,
    this.activeTimeSeconds,
    required this.exercises,
    required this.status,
    this.completionPercentage = 0.0,
    this.isPerfectCompletion = false,
    this.baseXpEarned = 0,
    this.bonusXpEarned = 0,
    this.totalXpEarned = 0,
    this.statGains = const StatGains(),
    this.achievementsUnlocked = const [],
    this.leveledUp = false,
    this.newLevel,
    this.extendsStreak = false,
    this.currentStreak = 0,
    this.userRating,
    this.postWorkoutFeeling,
    this.notes,
    this.location,
    required this.dateCreated,
  });

  // -------------------------------------------------------------------------
  // COMPUTED PROPERTIES
  // -------------------------------------------------------------------------

  /// Is the workout currently in progress?
  bool get isInProgress => status == WorkoutStatus.inProgress;

  /// Is the workout completed?
  bool get isCompleted => 
      status == WorkoutStatus.completed || 
      status == WorkoutStatus.partiallyCompleted;

  /// Number of exercises completed
  int get exercisesCompleted => 
      exercises.where((e) => e.completed && !e.skipped).length;

  /// Number of exercises skipped
  int get exercisesSkipped => exercises.where((e) => e.skipped).length;

  /// Total exercises in the workout
  int get totalExercises => exercises.length;

  /// Duration formatted as string
  String get durationFormatted {
    final seconds = totalDurationSeconds ?? 0;
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes < 60) {
      return '${minutes}m ${remainingSeconds}s';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}m';
  }

  /// Total volume across all exercises
  double get totalVolume =>
      exercises.fold(0.0, (sum, e) => sum + e.totalVolume);

  /// Total reps across all exercises
  int get totalReps =>
      exercises.fold(0, (sum, e) => sum + e.totalRepsCompleted);

  /// Average RPE across all exercises
  double? get averageRpe {
    final exercisesWithRpe = exercises.where((e) => e.averageRpe != null);
    if (exercisesWithRpe.isEmpty) return null;
    return exercisesWithRpe.fold(0.0, (sum, e) => sum + e.averageRpe!) / 
           exercisesWithRpe.length;
  }

  // -------------------------------------------------------------------------
  // COPY WITH
  // -------------------------------------------------------------------------

  WorkoutLog copyWith({
    String? id,
    String? workoutId,
    String? workoutName,
    String? userId,
    DateTime? startedAt,
    DateTime? completedAt,
    int? totalDurationSeconds,
    int? activeTimeSeconds,
    List<ExerciseLog>? exercises,
    WorkoutStatus? status,
    double? completionPercentage,
    bool? isPerfectCompletion,
    int? baseXpEarned,
    int? bonusXpEarned,
    int? totalXpEarned,
    StatGains? statGains,
    List<String>? achievementsUnlocked,
    bool? leveledUp,
    int? newLevel,
    bool? extendsStreak,
    int? currentStreak,
    int? userRating,
    PostWorkoutFeeling? postWorkoutFeeling,
    String? notes,
    WorkoutLocation? location,
    DateTime? dateCreated,
  }) {
    return WorkoutLog(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      workoutName: workoutName ?? this.workoutName,
      userId: userId ?? this.userId,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      totalDurationSeconds: totalDurationSeconds ?? this.totalDurationSeconds,
      activeTimeSeconds: activeTimeSeconds ?? this.activeTimeSeconds,
      exercises: exercises ?? this.exercises,
      status: status ?? this.status,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      isPerfectCompletion: isPerfectCompletion ?? this.isPerfectCompletion,
      baseXpEarned: baseXpEarned ?? this.baseXpEarned,
      bonusXpEarned: bonusXpEarned ?? this.bonusXpEarned,
      totalXpEarned: totalXpEarned ?? this.totalXpEarned,
      statGains: statGains ?? this.statGains,
      achievementsUnlocked: achievementsUnlocked ?? this.achievementsUnlocked,
      leveledUp: leveledUp ?? this.leveledUp,
      newLevel: newLevel ?? this.newLevel,
      extendsStreak: extendsStreak ?? this.extendsStreak,
      currentStreak: currentStreak ?? this.currentStreak,
      userRating: userRating ?? this.userRating,
      postWorkoutFeeling: postWorkoutFeeling ?? this.postWorkoutFeeling,
      notes: notes ?? this.notes,
      location: location ?? this.location,
      dateCreated: dateCreated ?? this.dateCreated,
    );
  }

  // -------------------------------------------------------------------------
  // JSON SERIALIZATION
  // -------------------------------------------------------------------------

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workoutId': workoutId,
      'workoutName': workoutName,
      'userId': userId,
      'startedAt': startedAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'totalDurationSeconds': totalDurationSeconds,
      'activeTimeSeconds': activeTimeSeconds,
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'status': status.name,
      'completionPercentage': completionPercentage,
      'isPerfectCompletion': isPerfectCompletion,
      'baseXpEarned': baseXpEarned,
      'bonusXpEarned': bonusXpEarned,
      'totalXpEarned': totalXpEarned,
      'statGains': statGains.toJson(),
      'achievementsUnlocked': achievementsUnlocked,
      'leveledUp': leveledUp,
      'newLevel': newLevel,
      'extendsStreak': extendsStreak,
      'currentStreak': currentStreak,
      'userRating': userRating,
      'postWorkoutFeeling': postWorkoutFeeling?.name,
      'notes': notes,
      'location': location?.name,
      'dateCreated': dateCreated.toIso8601String(),
    };
  }

  factory WorkoutLog.fromJson(Map<String, dynamic> json) {
    return WorkoutLog(
      id: json['id'] as String,
      workoutId: json['workoutId'] as String,
      workoutName: json['workoutName'] as String,
      userId: json['userId'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      totalDurationSeconds: json['totalDurationSeconds'] as int?,
      activeTimeSeconds: json['activeTimeSeconds'] as int?,
      exercises: (json['exercises'] as List<dynamic>)
          .map((e) => ExerciseLog.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: WorkoutStatus.values.firstWhere((e) => e.name == json['status']),
      completionPercentage: (json['completionPercentage'] as num?)?.toDouble() ?? 0.0,
      isPerfectCompletion: json['isPerfectCompletion'] as bool? ?? false,
      baseXpEarned: json['baseXpEarned'] as int? ?? 0,
      bonusXpEarned: json['bonusXpEarned'] as int? ?? 0,
      totalXpEarned: json['totalXpEarned'] as int? ?? 0,
      statGains: json['statGains'] != null
          ? StatGains.fromJson(json['statGains'] as Map<String, dynamic>)
          : const StatGains(),
      achievementsUnlocked: List<String>.from(json['achievementsUnlocked'] as List? ?? []),
      leveledUp: json['leveledUp'] as bool? ?? false,
      newLevel: json['newLevel'] as int?,
      extendsStreak: json['extendsStreak'] as bool? ?? false,
      currentStreak: json['currentStreak'] as int? ?? 0,
      userRating: json['userRating'] as int?,
      postWorkoutFeeling: json['postWorkoutFeeling'] != null
          ? PostWorkoutFeeling.values.firstWhere((e) => e.name == json['postWorkoutFeeling'])
          : null,
      notes: json['notes'] as String?,
      location: json['location'] != null
          ? WorkoutLocation.values.firstWhere((e) => e.name == json['location'])
          : null,
      dateCreated: DateTime.parse(json['dateCreated'] as String),
    );
  }
}

/// How the user felt after the workout
enum PostWorkoutFeeling {
  exhausted,
  tired,
  satisfied,
  energized,
  strong,
  couldDoMore,
}

/// Where the workout was performed
enum WorkoutLocation {
  home,
  gym,
  outdoors,
  office,
  hotel,
  other,
}
