# Fitness RPG - Data Models Documentation

## Overview

This document provides comprehensive documentation for all data models in the Fitness RPG application. These models form the foundation of the entire application, handling everything from user safety data to RPG progression mechanics.

## Architecture Principles

### Safety First
User safety is the top priority. The models include extensive support for:
- Injury tracking with contraindicated movements
- Physical limitations affecting exercise selection
- Dietary restrictions and allergies
- Age-appropriate recommendations

### Personalization
Every workout is tailored to the individual user based on:
- Physical capabilities and limitations
- Available equipment
- Time constraints
- Fitness goals
- Experience level

### Gamification
Real workouts drive meaningful RPG progression:
- XP and leveling system
- Six core stats (STR, END, AGI, FLEX, VIT, FOC)
- Special attributes from specialized workouts
- Equipment rewards from milestones
- Achievement system

---

## Model Hierarchy

```
┌─────────────────────────────────────────────────────────────────────┐
│                         USER PROFILE                                 │
│  The central data structure containing all user information          │
├─────────────────────────────────────────────────────────────────────┤
│  ├── Basic Demographics (age, sex, height, weight)                  │
│  ├── Fitness Profile (goals, experience, activity level)            │
│  ├── Safety Data                                                    │
│  │   ├── Injuries[] ─────────────────────────────────────┐          │
│  │   ├── PhysicalLimitations[]                           │          │
│  │   └── DietaryRestrictions[]                           │          │
│  ├── Equipment & Location                                │          │
│  ├── Preferences                                         │          │
│  └── MeasurementHistory[]                                │          │
└─────────────────────────────────────────────────────────────────────┘
                                                           │
                    ┌──────────────────────────────────────┘
                    │ Filters
                    ▼
┌─────────────────────────────────────────────────────────────────────┐
│                         EXERCISE                                     │
│  Individual exercise definitions with comprehensive metadata         │
├─────────────────────────────────────────────────────────────────────┤
│  ├── Classification (category, type, difficulty)                    │
│  ├── Muscle Targeting (primary, secondary)                          │
│  ├── Equipment Requirements                                         │
│  ├── Safety Contraindications ◄──────────────────────────────────┐  │
│  │   ├── stressedBodyRegions[] ───────────────────────────────┐  │  │
│  │   ├── contraindicatedForMovements[]                        │  │  │
│  │   └── contraindicatedForLimitations[]                      │  │  │
│  ├── Instructions & Media                                     │  │  │
│  ├── Variations (easier/harder)                               │  │  │
│  └── RPG Integration (statGains, baseXp, unlocksAttribute)    │  │  │
└───────────────────────────────────────────────────────────────┼──┼──┘
                    │                                           │  │
                    │ Composed into                             │  │
                    ▼                                           │  │
┌─────────────────────────────────────────────────────────────────────┐
│                         WORKOUT                                      │
│  Complete workout session template                                   │
├─────────────────────────────────────────────────────────────────────┤
│  ├── Sections[]                                                     │
│  │   ├── Warmup                                                     │
│  │   ├── Main ─────────────────────────────────────────────────┐    │
│  │   │   └── WorkoutExercise[] (configured exercises)          │    │
│  │   └── Cooldown                                              │    │
│  ├── Requirements (equipment, space)                           │    │
│  ├── Timing (estimated duration)                               │    │
│  └── RPG Rewards (totalStatGains, baseXp)                      │    │
└────────────────────────────────────────────────────────────────┼────┘
                    │                                            │
                    │ Completed becomes                          │
                    ▼                                            │
┌─────────────────────────────────────────────────────────────────────┐
│                       WORKOUT LOG                                    │
│  Record of a completed workout session                               │
├─────────────────────────────────────────────────────────────────────┤
│  ├── Timing (started, completed, duration)                          │
│  ├── ExerciseLog[] ────────────────────────────────────────────┐    │
│  │   └── SetLog[] (individual set performance)                 │    │
│  ├── Completion Status                                         │    │
│  ├── RPG Rewards Earned                                        │    │
│  │   ├── XP (base + bonus)                                     │    │
│  │   ├── StatGains                                             │    │
│  │   └── AchievementsUnlocked[]                                │    │
│  └── Streak Data                                               │    │
└────────────────────────────────────────────────────────────────┼────┘
                    │                                            │
                    │ Updates                                    │
                    ▼                                            │
┌─────────────────────────────────────────────────────────────────────┐
│                      PLAYER STATS                                    │
│  RPG progression and avatar data                                     │
├─────────────────────────────────────────────────────────────────────┤
│  ├── Level & XP                                                     │
│  ├── Stats (Map<PlayerStat, StatValue>)                             │
│  │   ├── Strength                                                   │
│  │   ├── Endurance                                                  │
│  │   ├── Agility                                                    │
│  │   ├── Flexibility                                                │
│  │   ├── Vitality                                                   │
│  │   └── Focus                                                      │
│  ├── SpecialAttributes (Map<SpecialAttribute, Progress>)            │
│  ├── Streak Data                                                    │
│  ├── Avatar Configuration                                           │
│  │   └── Equipped Items (slot -> equipmentId)                       │
│  └── UnlockedEquipment[]                                            │
└─────────────────────────────────────────────────────────────────────┘
                    │
                    │ Tracked by
                    ▼
┌─────────────────────────────────────────────────────────────────────┐
│                       ACHIEVEMENT                                    │
│  Milestones and challenges                                           │
├─────────────────────────────────────────────────────────────────────┤
│  ├── Criteria (what needs to be done)                               │
│  ├── Reward (XP, equipment, titles)                                 │
│  ├── UserAchievementProgress (per-user tracking)                    │
│  └── Challenges (time-limited quests)                               │
└─────────────────────────────────────────────────────────────────────┘
```

---

## File Structure

```
lib/data/models/
├── models.dart          # Barrel file - import everything from here
├── enums.dart           # All enumerated types
├── user_profile.dart    # User data and preferences
├── exercise.dart        # Exercise definitions
├── workout.dart         # Workout templates
├── workout_log.dart     # Completed workout records
├── player_stats.dart    # RPG progression
└── achievement.dart     # Achievements and challenges
```

---

## Detailed Model Documentation

### enums.dart

Contains all enumerated types used across the application. Organized into categories:

#### User-Related Enums
| Enum | Purpose |
|------|---------|
| `BiologicalSex` | For physiological calculations (BMR, body fat) |
| `FitnessGoal` | Primary user objectives |
| `ExperienceLevel` | Self-reported fitness experience |
| `ActivityLevel` | Daily activity outside workouts |

#### Health & Safety Enums
| Enum | Purpose |
|------|---------|
| `BodyRegion` | Body parts for injury tracking (28 regions) |
| `InjurySeverity` | How severe an injury is |
| `InjuryStatus` | Current state of injury |
| `PhysicalLimitation` | Constraints on exercise types |
| `DietaryRestriction` | Food allergies and preferences |
| `FoodAccessLimitation` | Access to nutrition |

#### Exercise Enums
| Enum | Purpose |
|------|---------|
| `ExerciseCategory` | Primary category (strength, cardio, etc.) |
| `ExerciseType` | Specific type (push, pull, running, etc.) |
| `DifficultyLevel` | Beginner through expert |
| `Equipment` | Required/optional equipment |
| `MuscleGroup` | Targeted muscles |
| `MovementPattern` | Movement classification |

#### RPG Enums
| Enum | Purpose |
|------|---------|
| `PlayerStat` | Core stats (STR, END, AGI, FLEX, VIT, FOC) |
| `SpecialAttribute` | Unique abilities from specialized workouts |
| `AchievementCategory` | Types of achievements |
| `ItemRarity` | Common through mythic |

---

### user_profile.dart

The central user data structure. **Safety-critical fields** must always be checked before generating workouts.

#### Key Classes

**`UserProfile`** - Main user data container
```dart
// Safety-critical fields (always check these):
final List<Injury> injuries;
final List<PhysicalLimitation> physicalLimitations;
final List<DietaryRestriction> dietaryRestrictions;
final int? age; // computed from dateOfBirth

// Computed safety helpers:
Set<BodyRegion> get injuredRegions;
Set<MovementPattern> get contraindicatedMovements;
```

**`Injury`** - Individual injury record
```dart
// Key fields:
final BodyRegion bodyRegion;
final InjurySeverity severity;
final InjuryStatus status;
final List<MovementPattern> contraindicatedMovements;
final List<String> contraindicatedExerciseIds;
```

**`BodyMeasurements`** - Physical measurements with calculations
```dart
// Computed properties:
double? get bmi;
double? estimateBodyFatNavy(BiologicalSex sex);
double? estimateLeanMassKg(BiologicalSex sex);
```

---

### exercise.dart

Defines individual exercises with comprehensive metadata.

#### Key Classes

**`Exercise`** - Main exercise definition
```dart
// Safety method - ALWAYS call before including in workout:
List<String> checkSafetyForUser({
  required List<Injury> injuries,
  required List<PhysicalLimitation> limitations,
  required int? userAge,
  required bool hasMedicalClearance,
  required List<Equipment> userEquipment,
});

// Returns empty list if safe, otherwise list of reasons why unsafe
```

**`StatGains`** - RPG stat contributions
```dart
// Predefined presets:
static const strengthFocused = StatGains(strength: 0.8, endurance: 0.2);
static const cardioFocused = StatGains(endurance: 0.7, agility: 0.2, vitality: 0.1);
static const hiitFocused = StatGains(endurance: 0.4, agility: 0.4, strength: 0.2);
static const flexibilityFocused = StatGains(flexibility: 0.8, focus: 0.2);
static const mindBodyFocused = StatGains(focus: 0.5, flexibility: 0.3, vitality: 0.2);
```

**`ExerciseInstructions`** - Step-by-step guidance
```dart
final String summary;
final List<String> setupSteps;
final List<String> executionSteps;
final List<String> formCues;
final List<String> commonMistakes;
final String? breathingPattern;
```

---

### workout.dart

Structures exercises into complete workout sessions.

#### Key Classes

**`Workout`** - Complete workout template
```dart
final List<WorkoutSection> sections;

// Computed helpers:
int get totalExerciseCount;
List<WorkoutExercise> get allExercises;
String get durationFormatted; // "30 min"
WorkoutSection? get warmupSection;
WorkoutSection? get mainSection;
WorkoutSection? get cooldownSection;
```

**`WorkoutExercise`** - Exercise configured for a workout
```dart
// Different from Exercise - this defines HOW an exercise is used:
final int sets;
final int? reps;           // null if time-based
final int? durationSeconds; // null if rep-based
final int restBetweenSetsSeconds;
final double? weightKg;
final int? targetRpe;       // 1-10 scale
```

**`WorkoutPlan`** - Weekly/periodic schedule
```dart
final int cycleDays; // Usually 7 for weekly
final List<ScheduledWorkout> schedule;

// Get workout for any day:
ScheduledWorkout? getWorkoutForDay(int dayInCycle);
```

---

### workout_log.dart

Records completed workout sessions for progress tracking.

#### Key Classes

**`WorkoutLog`** - Complete workout record
```dart
final WorkoutStatus status;
final double completionPercentage;
final bool isPerfectCompletion;

// RPG rewards:
final int baseXpEarned;
final int bonusXpEarned;
final int totalXpEarned;
final StatGains statGains;
final List<String> achievementsUnlocked;
final bool leveledUp;

// Streak tracking:
final bool extendsStreak;
final int currentStreak;
```

**`ExerciseLog`** - Individual exercise performance
```dart
final List<SetLog> sets;
final bool completed;
final bool skipped;

// Computed:
int get setsCompleted;
int get totalRepsCompleted;
double get totalVolume; // reps * weight
double get completionPercentage;
```

**`SetLog`** - Individual set performance
```dart
final int? repsCompleted;
final int? durationSeconds;
final double? weightKg;
final int? rpe; // perceived effort 1-10

// Computed:
bool get targetMet;
double get completionPercentage;
```

---

### player_stats.dart

Handles all RPG progression mechanics.

#### Key Classes

**`PlayerStats`** - Complete RPG state
```dart
final int level;
final int currentXp;
final Map<PlayerStat, StatValue> stats;
final Map<SpecialAttribute, SpecialAttributeProgress> specialAttributes;

// Leveling formula: XP for level N = 100 * N^1.5
int get xpForNextLevel;
static int xpForLevel(int targetLevel);

// Solo Leveling-inspired:
int get powerLevel; // Overall strength indicator
String get rank;    // "E-Rank" through "S-Rank"
```

**`SpecialAttributeProgress`** - Specialized workout unlocks
```dart
// Examples of what specialized workouts unlock:
// - Swimming → Aquatic Mastery
// - Skating → Glacial Glide
// - Running → Marathoner
// - Climbing → Mountain Scaler
// - 365-day streak → Undying Spirit
```

**`AvatarEquipment`** - Wearable gear with stat bonuses
```dart
final EquipmentSlot slot;
final ItemRarity rarity;
final Map<PlayerStat, double> statBonuses;
```

---

### achievement.dart

Milestone and challenge system.

#### Key Classes

**`Achievement`** - Achievement definition
```dart
final AchievementCriteria criteria;
final AchievementReward reward;
final bool isHidden;
final List<String> prerequisiteAchievementIds;
```

**`AchievementCriteria`** - Unlock requirements
```dart
// Criteria types:
// - workoutsCompleted: Total workouts
// - streakDays: Consecutive days
// - statLevel: Reach stat threshold
// - perfectWorkouts: Complete workouts perfectly
// - uniqueExercises: Try different exercises
// ... and more
```

**`AchievementReward`** - What you get
```dart
final int xp;
final Map<PlayerStat, double> statBonuses;
final List<String> equipmentUnlocked;  // Your milestone = gear idea
final String? titleUnlocked;
final String? auraUnlocked;
```

**`Challenge`** - Time-limited quests
```dart
final ChallengeType type; // daily, weekly, event, monthly
final DateTime startDate;
final DateTime endDate;

bool get isCurrentlyAvailable;
String get timeRemainingFormatted;
```

---

## Usage Examples

### Creating a New User Profile

```dart
import 'package:fitness_rpg/data/models/models.dart';

final user = UserProfile(
  id: 'user_001',
  displayName: 'Hero',
  dateCreated: DateTime.now(),
  dateOfBirth: DateTime(1995, 6, 15),
  biologicalSex: BiologicalSex.male,
  heightCm: 175,
  currentWeightKg: 80,
  fitnessGoals: [FitnessGoal.buildConsistency, FitnessGoal.buildMuscle],
  experienceLevel: ExperienceLevel.beginner,
  activityLevel: ActivityLevel.sedentary,
  injuries: [
    Injury(
      id: 'inj_001',
      bodyRegion: BodyRegion.kneeLeft,
      description: 'Old soccer injury',
      severity: InjurySeverity.mild,
      status: InjuryStatus.chronic,
      dateReported: DateTime.now(),
      contraindicatedMovements: [MovementPattern.plyometric],
    ),
  ],
  availableEquipment: [Equipment.none, Equipment.yogaMat, Equipment.resistanceBands],
);
```

### Checking Exercise Safety

```dart
final exercise = getExerciseById('ex_box_jumps');

final safetyIssues = exercise.checkSafetyForUser(
  injuries: user.injuries,
  limitations: user.physicalLimitations,
  userAge: user.age,
  hasMedicalClearance: user.hasMedicalClearance,
  userEquipment: user.availableEquipment,
);

if (safetyIssues.isEmpty) {
  // Safe to include in workout
} else {
  // Find an alternative exercise
  print('Cannot include: ${safetyIssues.join(", ")}');
}
```

### Recording a Workout

```dart
final log = WorkoutLog(
  id: 'log_001',
  workoutId: workout.id,
  workoutName: workout.name,
  userId: user.id,
  startedAt: DateTime.now().subtract(Duration(minutes: 35)),
  completedAt: DateTime.now(),
  totalDurationSeconds: 35 * 60,
  exercises: exerciseLogs,
  status: WorkoutStatus.completed,
  completionPercentage: 0.95,
  baseXpEarned: 100,
  bonusXpEarned: 25, // Streak bonus
  totalXpEarned: 125,
  statGains: workout.totalStatGains,
  extendsStreak: true,
  currentStreak: 7,
  dateCreated: DateTime.now(),
);
```

### Checking Achievement Progress

```dart
final progress = UserAchievementProgress(
  achievementId: 'ach_first_week',
  currentProgress: 5,
  targetProgress: 7,
);

print('Progress: ${(progress.progressPercentage * 100).round()}%');
// Output: Progress: 71%

if (progress.isReadyToUnlock) {
  // Unlock achievement and grant rewards
}
```

---

## Best Practices

### 1. Always Check Safety First
Before including any exercise in a workout:
```dart
if (!exercise.isSafeForUser(...)) {
  // Find alternative
}
```

### 2. Use Barrel Import
Always import from the barrel file:
```dart
import 'package:fitness_rpg/data/models/models.dart';
```

### 3. Prefer copyWith Over Direct Mutation
All models are immutable. Use `copyWith()` to create modified versions:
```dart
final updatedUser = user.copyWith(
  currentWeightKg: 79.5,
  lastUpdated: DateTime.now(),
);
```

### 4. Validate User Input
When accepting user input (especially for injuries and limitations), validate before storing.

### 5. Handle Null Values Gracefully
Many computed properties return null when data is insufficient:
```dart
final bmi = user.currentBmi;
if (bmi != null) {
  // Display BMI
} else {
  // Prompt for height/weight
}
```

---

## Next Steps

With these models in place, the next components to build are:

1. **Onboarding Flow** - Questionnaire UI that populates UserProfile
2. **Exercise Library** - Base bodyweight exercises as JSON data
3. **Workout Generator** - Logic that creates safe, personalized workouts
4. **RPG Service** - XP/stat calculation and progression logic
5. **Achievement Service** - Progress tracking and unlock logic

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0.0 | 2026-01-21 | Initial data model architecture |
