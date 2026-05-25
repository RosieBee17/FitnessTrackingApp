/// ============================================================================
/// FITNESS RPG - PLAYER STATS MODEL
/// ============================================================================
/// 
/// This file defines the RPG progression system including:
/// - Player stats (STR, END, AGI, etc.)
/// - Leveling and XP calculations
/// - Character avatar data
/// - Special attributes from specialized workouts
/// 
/// DESIGN PHILOSOPHY:
/// - Real workouts = real stat growth
/// - Consistency is rewarded (Vitality stat)
/// - Specialized workouts unlock unique abilities
/// - Solo Leveling-inspired aesthetic and progression feel
/// 
/// ============================================================================

import 'enums.dart';
import 'exercise.dart';

// =============================================================================
// STAT VALUE MODEL
// =============================================================================

/// Represents a single stat with its current value and growth history.
class StatValue {
  /// The stat type
  final PlayerStat stat;
  
  /// Current stat value (starts at 1)
  final double currentValue;
  
  /// Total XP accumulated for this stat
  final int totalXp;
  
  /// Base value before any bonuses
  final double baseValue;
  
  /// Bonus from equipment/achievements
  final double equipmentBonus;
  
  /// Temporary bonus (from buffs, etc.)
  final double temporaryBonus;

  const StatValue({
    required this.stat,
    this.currentValue = 1.0,
    this.totalXp = 0,
    this.baseValue = 1.0,
    this.equipmentBonus = 0.0,
    this.temporaryBonus = 0.0,
  });

  /// Effective stat value including all bonuses
  double get effectiveValue => baseValue + equipmentBonus + temporaryBonus;

  /// Display value (rounded for UI)
  int get displayValue => effectiveValue.floor();

  /// Progress to next whole stat point (0.0 to 1.0)
  double get progressToNext => currentValue - currentValue.floor();

  StatValue copyWith({
    PlayerStat? stat,
    double? currentValue,
    int? totalXp,
    double? baseValue,
    double? equipmentBonus,
    double? temporaryBonus,
  }) {
    return StatValue(
      stat: stat ?? this.stat,
      currentValue: currentValue ?? this.currentValue,
      totalXp: totalXp ?? this.totalXp,
      baseValue: baseValue ?? this.baseValue,
      equipmentBonus: equipmentBonus ?? this.equipmentBonus,
      temporaryBonus: temporaryBonus ?? this.temporaryBonus,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stat': stat.name,
      'currentValue': currentValue,
      'totalXp': totalXp,
      'baseValue': baseValue,
      'equipmentBonus': equipmentBonus,
      'temporaryBonus': temporaryBonus,
    };
  }

  factory StatValue.fromJson(Map<String, dynamic> json) {
    return StatValue(
      stat: PlayerStat.values.firstWhere((e) => e.name == json['stat']),
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 1.0,
      totalXp: json['totalXp'] as int? ?? 0,
      baseValue: (json['baseValue'] as num?)?.toDouble() ?? 1.0,
      equipmentBonus: (json['equipmentBonus'] as num?)?.toDouble() ?? 0.0,
      temporaryBonus: (json['temporaryBonus'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

// =============================================================================
// SPECIAL ATTRIBUTE STATUS MODEL
// =============================================================================

/// Tracks progress toward unlocking a special attribute.
class SpecialAttributeProgress {
  /// The attribute being tracked
  final SpecialAttribute attribute;
  
  /// Is this attribute unlocked?
  final bool isUnlocked;
  
  /// Date unlocked (if unlocked)
  final DateTime? dateUnlocked;
  
  /// Current progress count (e.g., swimming workouts completed)
  final int currentProgress;
  
  /// Required count to unlock
  final int requiredProgress;
  
  /// Current level of the attribute (if it has levels)
  final int level;
  
  /// Max level for this attribute
  final int maxLevel;

  const SpecialAttributeProgress({
    required this.attribute,
    this.isUnlocked = false,
    this.dateUnlocked,
    this.currentProgress = 0,
    required this.requiredProgress,
    this.level = 0,
    this.maxLevel = 5,
  });

  /// Progress percentage (0.0 to 1.0)
  double get progressPercentage {
    if (requiredProgress <= 0) return 1.0;
    return (currentProgress / requiredProgress).clamp(0.0, 1.0);
  }

  /// Is this attribute maxed out?
  bool get isMaxLevel => level >= maxLevel;

  /// Display name for the attribute
  String get displayName {
    switch (attribute) {
      case SpecialAttribute.aquaticMastery:
        return 'Aquatic Mastery';
      case SpecialAttribute.glacialGlide:
        return 'Glacial Glide';
      case SpecialAttribute.marathoner:
        return 'Marathoner';
      case SpecialAttribute.mountainScaler:
        return 'Mountain Scaler';
      case SpecialAttribute.ironRider:
        return 'Iron Rider';
      case SpecialAttribute.combatArts:
        return 'Combat Arts';
      case SpecialAttribute.serpentFlexibility:
        return 'Serpent Flexibility';
      case SpecialAttribute.titanStrength:
        return 'Titan Strength';
      case SpecialAttribute.rhythmMaster:
        return 'Rhythm Master';
      case SpecialAttribute.undyingSpirit:
        return 'Undying Spirit';
    }
  }

  /// Description of what this attribute does
  String get description {
    switch (attribute) {
      case SpecialAttribute.aquaticMastery:
        return 'Grants bonus XP for water-based workouts and unlocks aquatic-themed equipment.';
      case SpecialAttribute.glacialGlide:
        return 'Enhances agility gains and unlocks ice-themed cosmetics.';
      case SpecialAttribute.marathoner:
        return 'Increases endurance XP multiplier and unlocks distance runner achievements.';
      case SpecialAttribute.mountainScaler:
        return 'Boosts strength and agility from climbing workouts.';
      case SpecialAttribute.ironRider:
        return 'Grants cycling-specific bonuses and unlocks rider equipment.';
      case SpecialAttribute.combatArts:
        return 'Unlocks martial arts skill tree and combat-themed equipment.';
      case SpecialAttribute.serpentFlexibility:
        return 'Maximizes flexibility gains and reduces injury risk bonus.';
      case SpecialAttribute.titanStrength:
        return 'Significantly boosts strength XP and unlocks legendary equipment.';
      case SpecialAttribute.rhythmMaster:
        return 'Grants bonus XP for dance/rhythm workouts and unique cosmetics.';
      case SpecialAttribute.undyingSpirit:
        return 'The ultimate achievement. Grants permanent XP bonus to all activities.';
    }
  }

  SpecialAttributeProgress copyWith({
    SpecialAttribute? attribute,
    bool? isUnlocked,
    DateTime? dateUnlocked,
    int? currentProgress,
    int? requiredProgress,
    int? level,
    int? maxLevel,
  }) {
    return SpecialAttributeProgress(
      attribute: attribute ?? this.attribute,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      dateUnlocked: dateUnlocked ?? this.dateUnlocked,
      currentProgress: currentProgress ?? this.currentProgress,
      requiredProgress: requiredProgress ?? this.requiredProgress,
      level: level ?? this.level,
      maxLevel: maxLevel ?? this.maxLevel,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'attribute': attribute.name,
      'isUnlocked': isUnlocked,
      'dateUnlocked': dateUnlocked?.toIso8601String(),
      'currentProgress': currentProgress,
      'requiredProgress': requiredProgress,
      'level': level,
      'maxLevel': maxLevel,
    };
  }

  factory SpecialAttributeProgress.fromJson(Map<String, dynamic> json) {
    return SpecialAttributeProgress(
      attribute: SpecialAttribute.values.firstWhere((e) => e.name == json['attribute']),
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      dateUnlocked: json['dateUnlocked'] != null
          ? DateTime.parse(json['dateUnlocked'] as String)
          : null,
      currentProgress: json['currentProgress'] as int? ?? 0,
      requiredProgress: json['requiredProgress'] as int,
      level: json['level'] as int? ?? 0,
      maxLevel: json['maxLevel'] as int? ?? 5,
    );
  }
}

// =============================================================================
// AVATAR CUSTOMIZATION MODEL
// =============================================================================

/// Equipment slot types for avatar customization
enum EquipmentSlot {
  head,
  face,
  torso,
  legs,
  feet,
  hands,
  back, // Cape, wings, etc.
  accessory,
  aura, // Special effect around character
  title, // Display title
}

/// A piece of equipment the player can wear
class AvatarEquipment {
  /// Unique identifier
  final String id;
  
  /// Display name
  final String name;
  
  /// Description
  final String description;
  
  /// Which slot this equips to
  final EquipmentSlot slot;
  
  /// Rarity tier
  final ItemRarity rarity;
  
  /// Asset path for the equipment image/model
  final String assetPath;
  
  /// Stat bonuses granted by this equipment
  final Map<PlayerStat, double> statBonuses;
  
  /// Is this equipment unlocked?
  final bool isUnlocked;
  
  /// How was this equipment obtained?
  final String? obtainedFrom;
  
  /// Date obtained
  final DateTime? dateObtained;

  const AvatarEquipment({
    required this.id,
    required this.name,
    required this.description,
    required this.slot,
    required this.rarity,
    required this.assetPath,
    this.statBonuses = const {},
    this.isUnlocked = false,
    this.obtainedFrom,
    this.dateObtained,
  });

  /// Total stat bonus value (for sorting/comparison)
  double get totalStatBonus =>
      statBonuses.values.fold(0.0, (sum, v) => sum + v);

  AvatarEquipment copyWith({
    String? id,
    String? name,
    String? description,
    EquipmentSlot? slot,
    ItemRarity? rarity,
    String? assetPath,
    Map<PlayerStat, double>? statBonuses,
    bool? isUnlocked,
    String? obtainedFrom,
    DateTime? dateObtained,
  }) {
    return AvatarEquipment(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      slot: slot ?? this.slot,
      rarity: rarity ?? this.rarity,
      assetPath: assetPath ?? this.assetPath,
      statBonuses: statBonuses ?? this.statBonuses,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      obtainedFrom: obtainedFrom ?? this.obtainedFrom,
      dateObtained: dateObtained ?? this.dateObtained,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'slot': slot.name,
      'rarity': rarity.name,
      'assetPath': assetPath,
      'statBonuses': statBonuses.map((k, v) => MapEntry(k.name, v)),
      'isUnlocked': isUnlocked,
      'obtainedFrom': obtainedFrom,
      'dateObtained': dateObtained?.toIso8601String(),
    };
  }

  factory AvatarEquipment.fromJson(Map<String, dynamic> json) {
    return AvatarEquipment(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      slot: EquipmentSlot.values.firstWhere((e) => e.name == json['slot']),
      rarity: ItemRarity.values.firstWhere((e) => e.name == json['rarity']),
      assetPath: json['assetPath'] as String,
      statBonuses: (json['statBonuses'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(
          PlayerStat.values.firstWhere((e) => e.name == k),
          (v as num).toDouble(),
        ),
      ) ?? {},
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      obtainedFrom: json['obtainedFrom'] as String?,
      dateObtained: json['dateObtained'] != null
          ? DateTime.parse(json['dateObtained'] as String)
          : null,
    );
  }
}

/// Player's avatar configuration
class AvatarConfig {
  /// Base avatar style/character model
  final String baseAvatarId;
  
  /// Currently equipped items (slot -> equipment ID)
  final Map<EquipmentSlot, String?> equippedItems;
  
  /// Skin/color customization
  final String skinTone;
  
  /// Hair style ID
  final String? hairStyleId;
  
  /// Hair color
  final String? hairColor;
  
  /// Eye color
  final String? eyeColor;
  
  /// Active title to display
  final String? activeTitle;
  
  /// Active aura effect
  final String? activeAura;

  const AvatarConfig({
    this.baseAvatarId = 'default',
    this.equippedItems = const {},
    this.skinTone = 'medium',
    this.hairStyleId,
    this.hairColor,
    this.eyeColor,
    this.activeTitle,
    this.activeAura,
  });

  AvatarConfig copyWith({
    String? baseAvatarId,
    Map<EquipmentSlot, String?>? equippedItems,
    String? skinTone,
    String? hairStyleId,
    String? hairColor,
    String? eyeColor,
    String? activeTitle,
    String? activeAura,
  }) {
    return AvatarConfig(
      baseAvatarId: baseAvatarId ?? this.baseAvatarId,
      equippedItems: equippedItems ?? this.equippedItems,
      skinTone: skinTone ?? this.skinTone,
      hairStyleId: hairStyleId ?? this.hairStyleId,
      hairColor: hairColor ?? this.hairColor,
      eyeColor: eyeColor ?? this.eyeColor,
      activeTitle: activeTitle ?? this.activeTitle,
      activeAura: activeAura ?? this.activeAura,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'baseAvatarId': baseAvatarId,
      'equippedItems': equippedItems.map((k, v) => MapEntry(k.name, v)),
      'skinTone': skinTone,
      'hairStyleId': hairStyleId,
      'hairColor': hairColor,
      'eyeColor': eyeColor,
      'activeTitle': activeTitle,
      'activeAura': activeAura,
    };
  }

  factory AvatarConfig.fromJson(Map<String, dynamic> json) {
    return AvatarConfig(
      baseAvatarId: json['baseAvatarId'] as String? ?? 'default',
      equippedItems: (json['equippedItems'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(
          EquipmentSlot.values.firstWhere((e) => e.name == k),
          v as String?,
        ),
      ) ?? {},
      skinTone: json['skinTone'] as String? ?? 'medium',
      hairStyleId: json['hairStyleId'] as String?,
      hairColor: json['hairColor'] as String?,
      eyeColor: json['eyeColor'] as String?,
      activeTitle: json['activeTitle'] as String?,
      activeAura: json['activeAura'] as String?,
    );
  }
}

// =============================================================================
// MAIN PLAYER STATS MODEL
// =============================================================================

/// Complete RPG progression data for a player.
/// 
/// This is the core of the gamification system. It tracks:
/// - Overall player level and XP
/// - Individual stat values (STR, END, AGI, etc.)
/// - Special attributes from specialized workouts
/// - Streak data for consistency rewards
/// - Avatar configuration
/// 
/// LEVELING FORMULA:
/// XP required for level N = 100 * N^1.5
/// This creates a curve that starts easy but requires more dedication at higher levels.
/// 
/// Example usage:
/// ```dart
/// final stats = PlayerStats(
///   id: 'stats_001',
///   level: 5,
///   currentXp: 450,
///   stats: {
///     PlayerStat.strength: StatValue(stat: PlayerStat.strength, currentValue: 8.5),
///     // ... other stats
///   },
/// );
/// ```
class PlayerStats {
  // -------------------------------------------------------------------------
  // IDENTITY
  // -------------------------------------------------------------------------
  
  /// Unique identifier
  final String id;
  
  /// Associated user ID
  final String userId;
  
  // -------------------------------------------------------------------------
  // LEVEL & XP
  // -------------------------------------------------------------------------
  
  /// Current player level
  final int level;
  
  /// Current XP within this level
  final int currentXp;
  
  /// Total lifetime XP earned
  final int totalLifetimeXp;
  
  // -------------------------------------------------------------------------
  // INDIVIDUAL STATS
  // -------------------------------------------------------------------------
  
  /// Map of all player stats
  final Map<PlayerStat, StatValue> stats;
  
  // -------------------------------------------------------------------------
  // SPECIAL ATTRIBUTES
  // -------------------------------------------------------------------------
  
  /// Progress toward special attributes
  final Map<SpecialAttribute, SpecialAttributeProgress> specialAttributes;
  
  // -------------------------------------------------------------------------
  // STREAK DATA
  // -------------------------------------------------------------------------
  
  /// Current workout streak (consecutive days)
  final int currentStreak;
  
  /// Longest streak ever achieved
  final int longestStreak;
  
  /// Date of last workout (for streak calculation)
  final DateTime? lastWorkoutDate;
  
  /// Total workouts completed all time
  final int totalWorkoutsCompleted;
  
  // -------------------------------------------------------------------------
  // AVATAR
  // -------------------------------------------------------------------------
  
  /// Avatar configuration
  final AvatarConfig avatarConfig;
  
  /// Unlocked equipment
  final List<AvatarEquipment> unlockedEquipment;
  
  // -------------------------------------------------------------------------
  // METADATA
  // -------------------------------------------------------------------------
  
  /// When this record was created
  final DateTime dateCreated;
  
  /// Last update time
  final DateTime lastUpdated;

  PlayerStats({
    required this.id,
    required this.userId,
    this.level = 1,
    this.currentXp = 0,
    this.totalLifetimeXp = 0,
    Map<PlayerStat, StatValue>? stats,
    Map<SpecialAttribute, SpecialAttributeProgress>? specialAttributes,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastWorkoutDate,
    this.totalWorkoutsCompleted = 0,
    this.avatarConfig = const AvatarConfig(),
    this.unlockedEquipment = const [],
    required this.dateCreated,
    DateTime? lastUpdated,
  }) : stats = stats ?? _defaultStats(),
       specialAttributes = specialAttributes ?? _defaultSpecialAttributes(),
       lastUpdated = lastUpdated ?? dateCreated;

  /// Creates default stats (all at level 1)
  static Map<PlayerStat, StatValue> _defaultStats() {
    return {
      for (final stat in PlayerStat.values)
        stat: StatValue(stat: stat, currentValue: 1.0, baseValue: 1.0),
    };
  }

  /// Creates default special attribute progress
  static Map<SpecialAttribute, SpecialAttributeProgress> _defaultSpecialAttributes() {
    return {
      SpecialAttribute.aquaticMastery: const SpecialAttributeProgress(
        attribute: SpecialAttribute.aquaticMastery,
        requiredProgress: 20, // 20 swimming workouts
      ),
      SpecialAttribute.glacialGlide: const SpecialAttributeProgress(
        attribute: SpecialAttribute.glacialGlide,
        requiredProgress: 15, // 15 skating sessions
      ),
      SpecialAttribute.marathoner: const SpecialAttributeProgress(
        attribute: SpecialAttribute.marathoner,
        requiredProgress: 100, // 100 km total running
      ),
      SpecialAttribute.mountainScaler: const SpecialAttributeProgress(
        attribute: SpecialAttribute.mountainScaler,
        requiredProgress: 25, // 25 climbing sessions
      ),
      SpecialAttribute.ironRider: const SpecialAttributeProgress(
        attribute: SpecialAttribute.ironRider,
        requiredProgress: 50, // 50 cycling workouts
      ),
      SpecialAttribute.combatArts: const SpecialAttributeProgress(
        attribute: SpecialAttribute.combatArts,
        requiredProgress: 30, // 30 martial arts sessions
      ),
      SpecialAttribute.serpentFlexibility: const SpecialAttributeProgress(
        attribute: SpecialAttribute.serpentFlexibility,
        requiredProgress: 50, // 50 yoga/flexibility sessions
      ),
      SpecialAttribute.titanStrength: const SpecialAttributeProgress(
        attribute: SpecialAttribute.titanStrength,
        requiredProgress: 100, // 100 heavy lifting sessions
      ),
      SpecialAttribute.rhythmMaster: const SpecialAttributeProgress(
        attribute: SpecialAttribute.rhythmMaster,
        requiredProgress: 30, // 30 dance workouts
      ),
      SpecialAttribute.undyingSpirit: const SpecialAttributeProgress(
        attribute: SpecialAttribute.undyingSpirit,
        requiredProgress: 365, // 365 day streak
      ),
    };
  }

  // -------------------------------------------------------------------------
  // COMPUTED PROPERTIES
  // -------------------------------------------------------------------------

  /// XP required to reach the next level
  /// Formula: 100 * level^1.5
  int get xpForNextLevel {
    return (100 * _pow(level, 1.5)).round();
  }

  /// XP required to reach a specific level from level 1
  static int xpForLevel(int targetLevel) {
    int total = 0;
    for (int i = 1; i < targetLevel; i++) {
      total += (100 * _pow(i, 1.5)).round();
    }
    return total;
  }

  /// Progress to next level (0.0 to 1.0)
  double get levelProgress {
    final required = xpForNextLevel;
    if (required <= 0) return 1.0;
    return (currentXp / required).clamp(0.0, 1.0);
  }

  /// Total stat points (sum of all stats)
  double get totalStatPoints {
    return stats.values.fold(0.0, (sum, s) => sum + s.effectiveValue);
  }

  /// Average stat level
  double get averageStatLevel {
    if (stats.isEmpty) return 1.0;
    return totalStatPoints / stats.length;
  }

  /// Highest stat
  StatValue get highestStat {
    return stats.values.reduce((a, b) => 
        a.effectiveValue > b.effectiveValue ? a : b);
  }

  /// Lowest stat
  StatValue get lowestStat {
    return stats.values.reduce((a, b) => 
        a.effectiveValue < b.effectiveValue ? a : b);
  }

  /// Number of special attributes unlocked
  int get unlockedAttributeCount {
    return specialAttributes.values.where((a) => a.isUnlocked).length;
  }

  /// Is the streak at risk of being lost today?
  bool get isStreakAtRisk {
    if (lastWorkoutDate == null) return false;
    final now = DateTime.now();
    final daysSinceLastWorkout = now.difference(lastWorkoutDate!).inDays;
    return daysSinceLastWorkout >= 1 && currentStreak > 0;
  }

  /// Get a specific stat value
  StatValue getStat(PlayerStat stat) {
    return stats[stat] ?? StatValue(stat: stat);
  }

  /// Calculate power level (overall strength indicator, Solo Leveling style)
  int get powerLevel {
    // Weighted combination of stats and level
    final basepower = level * 100;
    final statBonus = totalStatPoints * 10;
    final attributeBonus = unlockedAttributeCount * 50;
    final streakBonus = currentStreak * 2;
    return (basepower + statBonus + attributeBonus + streakBonus).round();
  }

  /// Get rank title based on power level (Solo Leveling inspired)
  String get rank {
    final power = powerLevel;
    if (power >= 10000) return 'S-Rank';
    if (power >= 7500) return 'A-Rank';
    if (power >= 5000) return 'B-Rank';
    if (power >= 3000) return 'C-Rank';
    if (power >= 1500) return 'D-Rank';
    if (power >= 500) return 'E-Rank';
    return 'Unranked';
  }

  /// Helper for power function
  static double _pow(num base, num exponent) {
    // Simple approximation for non-integer exponents
    if (exponent == 1.5) {
      return base * _sqrt(base.toDouble());
    }
    double result = 1.0;
    for (int i = 0; i < exponent.floor(); i++) {
      result *= base;
    }
    return result;
  }

  static double _sqrt(double x) {
    if (x <= 0) return 0;
    double guess = x / 2;
    for (int i = 0; i < 20; i++) {
      guess = (guess + x / guess) / 2;
    }
    return guess;
  }

  // -------------------------------------------------------------------------
  // COPY WITH
  // -------------------------------------------------------------------------

  PlayerStats copyWith({
    String? id,
    String? userId,
    int? level,
    int? currentXp,
    int? totalLifetimeXp,
    Map<PlayerStat, StatValue>? stats,
    Map<SpecialAttribute, SpecialAttributeProgress>? specialAttributes,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastWorkoutDate,
    int? totalWorkoutsCompleted,
    AvatarConfig? avatarConfig,
    List<AvatarEquipment>? unlockedEquipment,
    DateTime? dateCreated,
    DateTime? lastUpdated,
  }) {
    return PlayerStats(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      level: level ?? this.level,
      currentXp: currentXp ?? this.currentXp,
      totalLifetimeXp: totalLifetimeXp ?? this.totalLifetimeXp,
      stats: stats ?? this.stats,
      specialAttributes: specialAttributes ?? this.specialAttributes,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastWorkoutDate: lastWorkoutDate ?? this.lastWorkoutDate,
      totalWorkoutsCompleted: totalWorkoutsCompleted ?? this.totalWorkoutsCompleted,
      avatarConfig: avatarConfig ?? this.avatarConfig,
      unlockedEquipment: unlockedEquipment ?? this.unlockedEquipment,
      dateCreated: dateCreated ?? this.dateCreated,
      lastUpdated: lastUpdated ?? DateTime.now(),
    );
  }

  // -------------------------------------------------------------------------
  // JSON SERIALIZATION
  // -------------------------------------------------------------------------

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'level': level,
      'currentXp': currentXp,
      'totalLifetimeXp': totalLifetimeXp,
      'stats': stats.map((k, v) => MapEntry(k.name, v.toJson())),
      'specialAttributes': specialAttributes.map((k, v) => MapEntry(k.name, v.toJson())),
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastWorkoutDate': lastWorkoutDate?.toIso8601String(),
      'totalWorkoutsCompleted': totalWorkoutsCompleted,
      'avatarConfig': avatarConfig.toJson(),
      'unlockedEquipment': unlockedEquipment.map((e) => e.toJson()).toList(),
      'dateCreated': dateCreated.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory PlayerStats.fromJson(Map<String, dynamic> json) {
    return PlayerStats(
      id: json['id'] as String,
      userId: json['userId'] as String,
      level: json['level'] as int? ?? 1,
      currentXp: json['currentXp'] as int? ?? 0,
      totalLifetimeXp: json['totalLifetimeXp'] as int? ?? 0,
      stats: (json['stats'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(
          PlayerStat.values.firstWhere((e) => e.name == k),
          StatValue.fromJson(v as Map<String, dynamic>),
        ),
      ),
      specialAttributes: (json['specialAttributes'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(
          SpecialAttribute.values.firstWhere((e) => e.name == k),
          SpecialAttributeProgress.fromJson(v as Map<String, dynamic>),
        ),
      ),
      currentStreak: json['currentStreak'] as int? ?? 0,
      longestStreak: json['longestStreak'] as int? ?? 0,
      lastWorkoutDate: json['lastWorkoutDate'] != null
          ? DateTime.parse(json['lastWorkoutDate'] as String)
          : null,
      totalWorkoutsCompleted: json['totalWorkoutsCompleted'] as int? ?? 0,
      avatarConfig: json['avatarConfig'] != null
          ? AvatarConfig.fromJson(json['avatarConfig'] as Map<String, dynamic>)
          : const AvatarConfig(),
      unlockedEquipment: (json['unlockedEquipment'] as List<dynamic>?)
          ?.map((e) => AvatarEquipment.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      dateCreated: DateTime.parse(json['dateCreated'] as String),
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : null,
    );
  }
}
