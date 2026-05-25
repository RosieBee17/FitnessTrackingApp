/// ============================================================================
/// FITNESS RPG - ACHIEVEMENT MODEL
/// ============================================================================
/// 
/// This file defines the achievement and milestone system including:
/// - Achievement definitions
/// - Progress tracking
/// - Reward structures (XP, equipment, titles)
/// - Challenge/quest system
/// 
/// DESIGN PHILOSOPHY:
/// - Achievements reward both effort and consistency
/// - Milestones unlock equipment (your "gear progression" idea)
/// - Hidden achievements encourage exploration
/// - Weekly challenges keep engagement fresh
/// 
/// ============================================================================

import 'enums.dart';
import 'player_stats.dart';

// =============================================================================
// ACHIEVEMENT REWARD MODEL
// =============================================================================

/// Defines what a player receives for completing an achievement.
class AchievementReward {
  /// XP awarded
  final int xp;
  
  /// Stat bonuses awarded
  final Map<PlayerStat, double> statBonuses;
  
  /// Equipment IDs unlocked
  final List<String> equipmentUnlocked;
  
  /// Title unlocked (if any)
  final String? titleUnlocked;
  
  /// Aura effect unlocked (if any)
  final String? auraUnlocked;
  
  /// Special attribute progress granted
  final Map<SpecialAttribute, int> attributeProgress;

  const AchievementReward({
    this.xp = 0,
    this.statBonuses = const {},
    this.equipmentUnlocked = const [],
    this.titleUnlocked,
    this.auraUnlocked,
    this.attributeProgress = const {},
  });

  /// Does this reward include any items?
  bool get hasEquipment => equipmentUnlocked.isNotEmpty;

  /// Does this reward include a title?
  bool get hasTitle => titleUnlocked != null;

  /// Total value of the reward (for sorting/display)
  int get totalValue {
    int value = xp;
    value += (statBonuses.values.fold(0.0, (sum, v) => sum + v) * 100).round();
    value += equipmentUnlocked.length * 200;
    value += titleUnlocked != null ? 500 : 0;
    value += auraUnlocked != null ? 300 : 0;
    return value;
  }

  AchievementReward copyWith({
    int? xp,
    Map<PlayerStat, double>? statBonuses,
    List<String>? equipmentUnlocked,
    String? titleUnlocked,
    String? auraUnlocked,
    Map<SpecialAttribute, int>? attributeProgress,
  }) {
    return AchievementReward(
      xp: xp ?? this.xp,
      statBonuses: statBonuses ?? this.statBonuses,
      equipmentUnlocked: equipmentUnlocked ?? this.equipmentUnlocked,
      titleUnlocked: titleUnlocked ?? this.titleUnlocked,
      auraUnlocked: auraUnlocked ?? this.auraUnlocked,
      attributeProgress: attributeProgress ?? this.attributeProgress,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'xp': xp,
      'statBonuses': statBonuses.map((k, v) => MapEntry(k.name, v)),
      'equipmentUnlocked': equipmentUnlocked,
      'titleUnlocked': titleUnlocked,
      'auraUnlocked': auraUnlocked,
      'attributeProgress': attributeProgress.map((k, v) => MapEntry(k.name, v)),
    };
  }

  factory AchievementReward.fromJson(Map<String, dynamic> json) {
    return AchievementReward(
      xp: json['xp'] as int? ?? 0,
      statBonuses: (json['statBonuses'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(
          PlayerStat.values.firstWhere((e) => e.name == k),
          (v as num).toDouble(),
        ),
      ) ?? {},
      equipmentUnlocked: List<String>.from(json['equipmentUnlocked'] as List? ?? []),
      titleUnlocked: json['titleUnlocked'] as String?,
      auraUnlocked: json['auraUnlocked'] as String?,
      attributeProgress: (json['attributeProgress'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(
          SpecialAttribute.values.firstWhere((e) => e.name == k),
          v as int,
        ),
      ) ?? {},
    );
  }
}

// =============================================================================
// ACHIEVEMENT CRITERIA MODEL
// =============================================================================

/// Defines the conditions required to unlock an achievement.
class AchievementCriteria {
  /// Type of criteria
  final CriteriaType type;
  
  /// Target value to reach
  final int targetValue;
  
  /// Specific stat (if stat-based)
  final PlayerStat? targetStat;
  
  /// Specific exercise category (if category-based)
  final ExerciseCategory? targetCategory;
  
  /// Specific exercise ID (if exercise-specific)
  final String? targetExerciseId;
  
  /// Time constraint (must be achieved within X days)
  final int? withinDays;
  
  /// Must be consecutive (for streaks)
  final bool mustBeConsecutive;
  
  /// Additional conditions as key-value pairs
  final Map<String, dynamic> additionalConditions;

  const AchievementCriteria({
    required this.type,
    required this.targetValue,
    this.targetStat,
    this.targetCategory,
    this.targetExerciseId,
    this.withinDays,
    this.mustBeConsecutive = false,
    this.additionalConditions = const {},
  });

  /// Human-readable description of the criteria
  String get description {
    switch (type) {
      case CriteriaType.workoutsCompleted:
        return 'Complete $targetValue workouts';
      case CriteriaType.streakDays:
        return 'Maintain a $targetValue day streak';
      case CriteriaType.totalXp:
        return 'Earn $targetValue total XP';
      case CriteriaType.statLevel:
        return 'Reach level $targetValue in ${targetStat?.name ?? 'any stat'}';
      case CriteriaType.exerciseReps:
        return 'Complete $targetValue reps of ${targetExerciseId ?? 'any exercise'}';
      case CriteriaType.categoryWorkouts:
        return 'Complete $targetValue ${targetCategory?.name ?? ''} workouts';
      case CriteriaType.playerLevel:
        return 'Reach player level $targetValue';
      case CriteriaType.perfectWorkouts:
        return 'Complete $targetValue perfect workouts';
      case CriteriaType.totalVolume:
        return 'Lift $targetValue kg total volume';
      case CriteriaType.totalTime:
        return 'Exercise for $targetValue minutes total';
      case CriteriaType.uniqueExercises:
        return 'Try $targetValue different exercises';
      case CriteriaType.custom:
        return 'Complete the challenge';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'targetValue': targetValue,
      'targetStat': targetStat?.name,
      'targetCategory': targetCategory?.name,
      'targetExerciseId': targetExerciseId,
      'withinDays': withinDays,
      'mustBeConsecutive': mustBeConsecutive,
      'additionalConditions': additionalConditions,
    };
  }

  factory AchievementCriteria.fromJson(Map<String, dynamic> json) {
    return AchievementCriteria(
      type: CriteriaType.values.firstWhere((e) => e.name == json['type']),
      targetValue: json['targetValue'] as int,
      targetStat: json['targetStat'] != null
          ? PlayerStat.values.firstWhere((e) => e.name == json['targetStat'])
          : null,
      targetCategory: json['targetCategory'] != null
          ? ExerciseCategory.values.firstWhere((e) => e.name == json['targetCategory'])
          : null,
      targetExerciseId: json['targetExerciseId'] as String?,
      withinDays: json['withinDays'] as int?,
      mustBeConsecutive: json['mustBeConsecutive'] as bool? ?? false,
      additionalConditions: Map<String, dynamic>.from(
        json['additionalConditions'] as Map? ?? {},
      ),
    );
  }
}

/// Types of achievement criteria
enum CriteriaType {
  /// Total workouts completed
  workoutsCompleted,
  
  /// Consecutive day streak
  streakDays,
  
  /// Total XP earned
  totalXp,
  
  /// Reach a stat level
  statLevel,
  
  /// Total reps of a specific exercise
  exerciseReps,
  
  /// Workouts in a specific category
  categoryWorkouts,
  
  /// Reach a player level
  playerLevel,
  
  /// Perfect workout completions
  perfectWorkouts,
  
  /// Total weight volume lifted
  totalVolume,
  
  /// Total exercise time
  totalTime,
  
  /// Number of unique exercises tried
  uniqueExercises,
  
  /// Custom condition (checked manually)
  custom,
}

// =============================================================================
// MAIN ACHIEVEMENT MODEL
// =============================================================================

/// Defines an achievement that players can unlock.
/// 
/// Achievements are the primary reward mechanism outside of direct XP/stat gains.
/// They provide:
/// - Equipment unlocks (your milestone = gear idea)
/// - Titles and cosmetics
/// - Bonus XP and stats
/// - Sense of progression and accomplishment
/// 
/// Example usage:
/// ```dart
/// final firstWorkout = Achievement(
///   id: 'ach_first_workout',
///   name: 'First Steps',
///   description: 'Complete your first workout',
///   category: AchievementCategory.volume,
///   rarity: ItemRarity.common,
///   criteria: AchievementCriteria(
///     type: CriteriaType.workoutsCompleted,
///     targetValue: 1,
///   ),
///   reward: AchievementReward(
///     xp: 50,
///     equipmentUnlocked: ['eq_starter_gloves'],
///   ),
/// );
/// ```
class Achievement {
  // -------------------------------------------------------------------------
  // IDENTITY
  // -------------------------------------------------------------------------
  
  /// Unique identifier
  final String id;
  
  /// Display name
  final String name;
  
  /// Description shown before unlocking
  final String description;
  
  /// Description shown after unlocking (may reveal hidden details)
  final String? unlockedDescription;
  
  // -------------------------------------------------------------------------
  // CLASSIFICATION
  // -------------------------------------------------------------------------
  
  /// Achievement category
  final AchievementCategory category;
  
  /// Rarity/tier
  final ItemRarity rarity;
  
  /// Is this a hidden achievement?
  final bool isHidden;
  
  /// Is this a seasonal/limited time achievement?
  final bool isSeasonal;
  
  /// Season identifier (if seasonal)
  final String? seasonId;
  
  // -------------------------------------------------------------------------
  // REQUIREMENTS
  // -------------------------------------------------------------------------
  
  /// Criteria to unlock this achievement
  final AchievementCriteria criteria;
  
  /// Prerequisite achievements (must be unlocked first)
  final List<String> prerequisiteAchievementIds;
  
  // -------------------------------------------------------------------------
  // REWARDS
  // -------------------------------------------------------------------------
  
  /// Rewards for completing this achievement
  final AchievementReward reward;
  
  // -------------------------------------------------------------------------
  // DISPLAY
  // -------------------------------------------------------------------------
  
  /// Icon asset path
  final String iconPath;
  
  /// Badge/frame style
  final String? badgeStyle;
  
  /// Sort order within category
  final int sortOrder;
  
  // -------------------------------------------------------------------------
  // METADATA
  // -------------------------------------------------------------------------
  
  /// Tags for filtering/searching
  final List<String> tags;
  
  /// Is this part of the core achievement set?
  final bool isCore;
  
  /// Date added to the game
  final DateTime? dateAdded;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    this.unlockedDescription,
    required this.category,
    required this.rarity,
    this.isHidden = false,
    this.isSeasonal = false,
    this.seasonId,
    required this.criteria,
    this.prerequisiteAchievementIds = const [],
    required this.reward,
    this.iconPath = 'assets/achievements/default.png',
    this.badgeStyle,
    this.sortOrder = 0,
    this.tags = const [],
    this.isCore = true,
    this.dateAdded,
  });

  /// Display description (hidden achievements show "???" until unlocked)
  String displayDescription(bool isUnlocked) {
    if (isHidden && !isUnlocked) {
      return '???';
    }
    return isUnlocked ? (unlockedDescription ?? description) : description;
  }

  /// Display name (hidden achievements may have hidden names)
  String displayName(bool isUnlocked) {
    if (isHidden && !isUnlocked) {
      return 'Hidden Achievement';
    }
    return name;
  }

  Achievement copyWith({
    String? id,
    String? name,
    String? description,
    String? unlockedDescription,
    AchievementCategory? category,
    ItemRarity? rarity,
    bool? isHidden,
    bool? isSeasonal,
    String? seasonId,
    AchievementCriteria? criteria,
    List<String>? prerequisiteAchievementIds,
    AchievementReward? reward,
    String? iconPath,
    String? badgeStyle,
    int? sortOrder,
    List<String>? tags,
    bool? isCore,
    DateTime? dateAdded,
  }) {
    return Achievement(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      unlockedDescription: unlockedDescription ?? this.unlockedDescription,
      category: category ?? this.category,
      rarity: rarity ?? this.rarity,
      isHidden: isHidden ?? this.isHidden,
      isSeasonal: isSeasonal ?? this.isSeasonal,
      seasonId: seasonId ?? this.seasonId,
      criteria: criteria ?? this.criteria,
      prerequisiteAchievementIds: prerequisiteAchievementIds ?? this.prerequisiteAchievementIds,
      reward: reward ?? this.reward,
      iconPath: iconPath ?? this.iconPath,
      badgeStyle: badgeStyle ?? this.badgeStyle,
      sortOrder: sortOrder ?? this.sortOrder,
      tags: tags ?? this.tags,
      isCore: isCore ?? this.isCore,
      dateAdded: dateAdded ?? this.dateAdded,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'unlockedDescription': unlockedDescription,
      'category': category.name,
      'rarity': rarity.name,
      'isHidden': isHidden,
      'isSeasonal': isSeasonal,
      'seasonId': seasonId,
      'criteria': criteria.toJson(),
      'prerequisiteAchievementIds': prerequisiteAchievementIds,
      'reward': reward.toJson(),
      'iconPath': iconPath,
      'badgeStyle': badgeStyle,
      'sortOrder': sortOrder,
      'tags': tags,
      'isCore': isCore,
      'dateAdded': dateAdded?.toIso8601String(),
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      unlockedDescription: json['unlockedDescription'] as String?,
      category: AchievementCategory.values.firstWhere((e) => e.name == json['category']),
      rarity: ItemRarity.values.firstWhere((e) => e.name == json['rarity']),
      isHidden: json['isHidden'] as bool? ?? false,
      isSeasonal: json['isSeasonal'] as bool? ?? false,
      seasonId: json['seasonId'] as String?,
      criteria: AchievementCriteria.fromJson(json['criteria'] as Map<String, dynamic>),
      prerequisiteAchievementIds: List<String>.from(
        json['prerequisiteAchievementIds'] as List? ?? [],
      ),
      reward: AchievementReward.fromJson(json['reward'] as Map<String, dynamic>),
      iconPath: json['iconPath'] as String? ?? 'assets/achievements/default.png',
      badgeStyle: json['badgeStyle'] as String?,
      sortOrder: json['sortOrder'] as int? ?? 0,
      tags: List<String>.from(json['tags'] as List? ?? []),
      isCore: json['isCore'] as bool? ?? true,
      dateAdded: json['dateAdded'] != null
          ? DateTime.parse(json['dateAdded'] as String)
          : null,
    );
  }
}

// =============================================================================
// USER ACHIEVEMENT PROGRESS MODEL
// =============================================================================

/// Tracks a user's progress toward a specific achievement.
class UserAchievementProgress {
  /// Achievement ID
  final String achievementId;
  
  /// Is this achievement unlocked?
  final bool isUnlocked;
  
  /// Date unlocked (if unlocked)
  final DateTime? dateUnlocked;
  
  /// Current progress value
  final int currentProgress;
  
  /// Target value (cached from achievement)
  final int targetProgress;
  
  /// Has the reward been claimed?
  final bool rewardClaimed;
  
  /// Date reward was claimed
  final DateTime? rewardClaimedDate;

  const UserAchievementProgress({
    required this.achievementId,
    this.isUnlocked = false,
    this.dateUnlocked,
    this.currentProgress = 0,
    required this.targetProgress,
    this.rewardClaimed = false,
    this.rewardClaimedDate,
  });

  /// Progress percentage (0.0 to 1.0)
  double get progressPercentage {
    if (targetProgress <= 0) return isUnlocked ? 1.0 : 0.0;
    return (currentProgress / targetProgress).clamp(0.0, 1.0);
  }

  /// Is progress complete but not yet unlocked?
  bool get isReadyToUnlock => 
      currentProgress >= targetProgress && !isUnlocked;

  UserAchievementProgress copyWith({
    String? achievementId,
    bool? isUnlocked,
    DateTime? dateUnlocked,
    int? currentProgress,
    int? targetProgress,
    bool? rewardClaimed,
    DateTime? rewardClaimedDate,
  }) {
    return UserAchievementProgress(
      achievementId: achievementId ?? this.achievementId,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      dateUnlocked: dateUnlocked ?? this.dateUnlocked,
      currentProgress: currentProgress ?? this.currentProgress,
      targetProgress: targetProgress ?? this.targetProgress,
      rewardClaimed: rewardClaimed ?? this.rewardClaimed,
      rewardClaimedDate: rewardClaimedDate ?? this.rewardClaimedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'achievementId': achievementId,
      'isUnlocked': isUnlocked,
      'dateUnlocked': dateUnlocked?.toIso8601String(),
      'currentProgress': currentProgress,
      'targetProgress': targetProgress,
      'rewardClaimed': rewardClaimed,
      'rewardClaimedDate': rewardClaimedDate?.toIso8601String(),
    };
  }

  factory UserAchievementProgress.fromJson(Map<String, dynamic> json) {
    return UserAchievementProgress(
      achievementId: json['achievementId'] as String,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      dateUnlocked: json['dateUnlocked'] != null
          ? DateTime.parse(json['dateUnlocked'] as String)
          : null,
      currentProgress: json['currentProgress'] as int? ?? 0,
      targetProgress: json['targetProgress'] as int,
      rewardClaimed: json['rewardClaimed'] as bool? ?? false,
      rewardClaimedDate: json['rewardClaimedDate'] != null
          ? DateTime.parse(json['rewardClaimedDate'] as String)
          : null,
    );
  }
}

// =============================================================================
// CHALLENGE/QUEST MODEL
// =============================================================================

/// A time-limited challenge (daily/weekly quests).
/// 
/// Challenges provide recurring engagement and bonus rewards.
/// They reset on a schedule and encourage varied workout patterns.
class Challenge {
  /// Unique identifier
  final String id;
  
  /// Display name
  final String name;
  
  /// Description
  final String description;
  
  /// Challenge type (daily, weekly, special event)
  final ChallengeType type;
  
  /// Criteria to complete
  final AchievementCriteria criteria;
  
  /// Reward for completion
  final AchievementReward reward;
  
  /// When the challenge starts
  final DateTime startDate;
  
  /// When the challenge ends
  final DateTime endDate;
  
  /// Is this challenge active?
  final bool isActive;
  
  /// Icon path
  final String iconPath;

  const Challenge({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.criteria,
    required this.reward,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.iconPath = 'assets/challenges/default.png',
  });

  /// Is this challenge currently available?
  bool get isCurrentlyAvailable {
    final now = DateTime.now();
    return isActive && now.isAfter(startDate) && now.isBefore(endDate);
  }

  /// Time remaining
  Duration get timeRemaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return Duration.zero;
    return endDate.difference(now);
  }

  /// Formatted time remaining string
  String get timeRemainingFormatted {
    final remaining = timeRemaining;
    if (remaining.inDays > 0) {
      return '${remaining.inDays}d ${remaining.inHours % 24}h';
    }
    if (remaining.inHours > 0) {
      return '${remaining.inHours}h ${remaining.inMinutes % 60}m';
    }
    return '${remaining.inMinutes}m';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.name,
      'criteria': criteria.toJson(),
      'reward': reward.toJson(),
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
      'iconPath': iconPath,
    };
  }

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      type: ChallengeType.values.firstWhere((e) => e.name == json['type']),
      criteria: AchievementCriteria.fromJson(json['criteria'] as Map<String, dynamic>),
      reward: AchievementReward.fromJson(json['reward'] as Map<String, dynamic>),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      isActive: json['isActive'] as bool? ?? true,
      iconPath: json['iconPath'] as String? ?? 'assets/challenges/default.png',
    );
  }
}

/// Types of challenges
enum ChallengeType {
  /// Resets daily
  daily,
  
  /// Resets weekly
  weekly,
  
  /// Special event (limited time)
  event,
  
  /// Monthly challenge
  monthly,
}

/// User's progress on a challenge
class UserChallengeProgress {
  /// Challenge ID
  final String challengeId;
  
  /// Current progress
  final int currentProgress;
  
  /// Target progress
  final int targetProgress;
  
  /// Is completed?
  final bool isCompleted;
  
  /// Date completed
  final DateTime? dateCompleted;
  
  /// Has reward been claimed?
  final bool rewardClaimed;

  const UserChallengeProgress({
    required this.challengeId,
    this.currentProgress = 0,
    required this.targetProgress,
    this.isCompleted = false,
    this.dateCompleted,
    this.rewardClaimed = false,
  });

  double get progressPercentage {
    if (targetProgress <= 0) return isCompleted ? 1.0 : 0.0;
    return (currentProgress / targetProgress).clamp(0.0, 1.0);
  }

  UserChallengeProgress copyWith({
    String? challengeId,
    int? currentProgress,
    int? targetProgress,
    bool? isCompleted,
    DateTime? dateCompleted,
    bool? rewardClaimed,
  }) {
    return UserChallengeProgress(
      challengeId: challengeId ?? this.challengeId,
      currentProgress: currentProgress ?? this.currentProgress,
      targetProgress: targetProgress ?? this.targetProgress,
      isCompleted: isCompleted ?? this.isCompleted,
      dateCompleted: dateCompleted ?? this.dateCompleted,
      rewardClaimed: rewardClaimed ?? this.rewardClaimed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'challengeId': challengeId,
      'currentProgress': currentProgress,
      'targetProgress': targetProgress,
      'isCompleted': isCompleted,
      'dateCompleted': dateCompleted?.toIso8601String(),
      'rewardClaimed': rewardClaimed,
    };
  }

  factory UserChallengeProgress.fromJson(Map<String, dynamic> json) {
    return UserChallengeProgress(
      challengeId: json['challengeId'] as String,
      currentProgress: json['currentProgress'] as int? ?? 0,
      targetProgress: json['targetProgress'] as int,
      isCompleted: json['isCompleted'] as bool? ?? false,
      dateCompleted: json['dateCompleted'] != null
          ? DateTime.parse(json['dateCompleted'] as String)
          : null,
      rewardClaimed: json['rewardClaimed'] as bool? ?? false,
    );
  }
}
