/// ============================================================================
/// FITNESS RPG - ENUMERATIONS
/// ============================================================================
/// 
/// This file contains all enumerated types used throughout the application.
/// Enums provide type-safe categorical data and improve code readability.
/// 
/// Organization:
/// - User-related enums (profile, preferences)
/// - Exercise-related enums (categories, difficulty, equipment)
/// - RPG-related enums (stats, achievement types)
/// - Body-related enums (muscle groups, body parts)
/// 
/// ============================================================================

// =============================================================================
// USER PROFILE ENUMS
// =============================================================================

/// Biological sex - used for physiological calculations (BMR, body composition)
/// Note: This is distinct from gender identity and is used purely for
/// accurate health/fitness calculations based on biological factors.
enum BiologicalSex {
  male,
  female,
  preferNotToSay,
}

/// User's primary fitness goal - influences workout generation and progression
enum FitnessGoal {
  /// Build muscle mass and strength
  buildMuscle,
  
  /// Reduce body fat while maintaining muscle
  loseWeight,
  
  /// Improve cardiovascular endurance
  improveEndurance,
  
  /// Increase flexibility and mobility
  improveFlexibility,
  
  /// General health and wellness maintenance
  maintainHealth,
  
  /// Train for a specific sport or activity
  athleticPerformance,
  
  /// Rehabilitation from injury
  rehabilitation,
  
  /// Build foundational fitness habits (Phase 1 focus)
  buildConsistency,
}

/// User's self-reported fitness experience level
/// Used to calibrate initial workout difficulty and progression speed
enum ExperienceLevel {
  /// Never exercised regularly or returning after 1+ year break
  beginner,
  
  /// Exercised regularly for 3-12 months
  novice,
  
  /// 1-3 years of consistent training experience
  intermediate,
  
  /// 3+ years of consistent, structured training
  advanced,
  
  /// Competitive athlete or fitness professional
  expert,
}

/// Activity level outside of dedicated workouts
/// Used in TDEE (Total Daily Energy Expenditure) calculations
enum ActivityLevel {
  /// Desk job, minimal movement (TDEE multiplier: 1.2)
  sedentary,
  
  /// Light walking, some stairs (TDEE multiplier: 1.375)
  lightlyActive,
  
  /// Regular movement, active job (TDEE multiplier: 1.55)
  moderatelyActive,
  
  /// Physical job, lots of movement (TDEE multiplier: 1.725)
  veryActive,
  
  /// Athlete, extremely physical job (TDEE multiplier: 1.9)
  extremelyActive,
}

// =============================================================================
// DIETARY & RESTRICTION ENUMS
// =============================================================================

/// Common dietary restrictions and preferences
/// Multiple can apply to a single user
enum DietaryRestriction {
  // Allergies (medical necessity)
  allergyNuts,
  allergyDairy,
  allergyGluten,
  allergyShellfish,
  allergyEggs,
  allergySoy,
  
  // Religious/Cultural
  halal,
  kosher,
  hindu, // No beef
  
  // Lifestyle choices
  vegetarian,
  vegan,
  pescatarian,
  
  // Medical conditions
  diabetic,
  lactoseIntolerant,
  celiacDisease,
  kidneyDisease, // Protein restrictions
  heartDisease,  // Sodium restrictions
  
  // Other
  lowSodium,
  lowCarb,
  other, // User can specify in notes
}

/// Reasons a user might have limited food access
/// Important for providing realistic nutrition guidance
enum FoodAccessLimitation {
  /// Limited financial resources for food
  budgetConstrained,
  
  /// Limited access to grocery stores or fresh food
  foodDesert,
  
  /// Limited cooking facilities or equipment
  limitedKitchen,
  
  /// Limited time for meal preparation
  timeConstrained,
  
  /// Cultural or regional food availability differences
  regionalAvailability,
  
  /// No significant limitations
  none,
}

// =============================================================================
// INJURY & HEALTH ENUMS
// =============================================================================

/// Body regions for injury tracking
/// Used to filter out exercises that could aggravate injuries
enum BodyRegion {
  head,
  neck,
  shoulderLeft,
  shoulderRight,
  upperBack,
  lowerBack,
  chestRibs,
  abdomen,
  hipLeft,
  hipRight,
  upperArmLeft,
  upperArmRight,
  elbowLeft,
  elbowRight,
  forearmWristLeft,
  forearmWristRight,
  handLeft,
  handRight,
  thighLeft,
  thighRight,
  kneeLeft,
  kneeRight,
  calfLeft,
  calfRight,
  ankleLeft,
  ankleRight,
  footLeft,
  footRight,
}

/// Severity level of an injury or condition
/// Affects how strictly exercises are filtered
enum InjurySeverity {
  /// Minor discomfort, can work around with modifications
  mild,
  
  /// Noticeable limitation, avoid direct stress
  moderate,
  
  /// Significant limitation, avoid all related movements
  severe,
  
  /// Chronic condition requiring ongoing management
  chronic,
  
  /// Currently healing, complete rest for this area
  recovering,
}

/// Status of an injury over time
enum InjuryStatus {
  /// Currently experiencing symptoms
  active,
  
  /// In recovery/rehabilitation phase
  recovering,
  
  /// Fully healed but worth noting for prevention
  healed,
  
  /// Long-term condition that requires ongoing consideration
  chronic,
}

/// Physical limitations that affect exercise selection
enum PhysicalLimitation {
  /// Cannot perform high-impact movements (jumping, running)
  noHighImpact,
  
  /// Cannot perform overhead movements
  noOverheadMovements,
  
  /// Limited range of motion in joints
  limitedMobility,
  
  /// Cannot hold positions for extended time
  balanceIssues,
  
  /// Cardiovascular limitations (requires medical clearance)
  cardiovascularRestriction,
  
  /// Cannot perform exercises on the floor
  cannotGetOnFloor,
  
  /// Cannot stand for extended periods
  limitedStanding,
  
  /// Requires seated exercises only
  wheelchairUser,
  
  /// Pregnancy (special exercise modifications needed)
  pregnant,
  
  /// Postpartum (gradual return to exercise)
  postpartum,
}

// =============================================================================
// EXERCISE & WORKOUT ENUMS
// =============================================================================

/// Primary exercise categories
enum ExerciseCategory {
  /// Resistance training for muscle building
  strength,
  
  /// Cardiovascular/aerobic exercises
  cardio,
  
  /// High-Intensity Interval Training
  hiit,
  
  /// Stretching and flexibility work
  flexibility,
  
  /// Balance and stability exercises
  balance,
  
  /// Mind-body practices (yoga, tai chi)
  mindBody,
  
  /// Sport-specific movements
  sport,
  
  /// Warm-up and cool-down exercises
  warmupCooldown,
  
  /// Recovery and rehabilitation exercises
  rehabilitation,
}

/// Specific types within exercise categories
enum ExerciseType {
  // Strength subtypes
  push,
  pull,
  squat,
  hinge,
  carry,
  rotation,
  
  // Cardio subtypes
  running,
  cycling,
  swimming,
  rowing,
  walking,
  stairClimbing,
  jumpRope,
  
  // Flexibility subtypes
  staticStretch,
  dynamicStretch,
  pnfStretch,
  
  // Mind-body subtypes
  yoga,
  pilates,
  taiChi,
  breathwork,
  
  // Sport subtypes
  plyometric,
  agility,
  speedWork,
}

/// Difficulty rating for exercises
enum DifficultyLevel {
  /// Safe for complete beginners, minimal coordination required
  beginner,
  
  /// Requires some baseline fitness and coordination
  novice,
  
  /// Moderate challenge, good form essential
  intermediate,
  
  /// Challenging, requires solid fitness foundation
  advanced,
  
  /// Maximum difficulty, for experienced athletes only
  expert,
}

/// Equipment requirements for exercises
enum Equipment {
  /// No equipment needed
  none,
  
  // Basic home equipment
  yogaMat,
  resistanceBands,
  dumbbells,
  kettlebell,
  pullUpBar,
  jumpRope,
  foamRoller,
  stabilityBall,
  medicineBALL,
  
  // Gym equipment
  barbell,
  cableMachine,
  smithMachine,
  legPressMachine,
  chestPressMachine,
  rowingMachine,
  treadmill,
  stationaryBike,
  elliptical,
  
  // Specialty
  trxSuspensionTrainer,
  battleRopes,
  plyo_box,
  bench,
  squat_rack,
  
  // Pool
  swimmingPool,
  
  // Outdoor
  stairs,
  hillOrIncline,
}

/// Muscle groups targeted by exercises
enum MuscleGroup {
  // Upper body - push
  chest,
  shouldersFront,
  shouldersSide,
  shouldersRear,
  triceps,
  
  // Upper body - pull
  lats,
  traps,
  rhomboids,
  biceps,
  forearms,
  
  // Core
  absRectus,     // Six-pack muscles
  absObliques,   // Side abs
  absTransverse, // Deep core
  lowerBack,
  
  // Lower body
  quadriceps,
  hamstrings,
  glutes,
  calves,
  hipFlexors,
  adductors,
  abductors,
  
  // Full body (for compound movements)
  fullBody,
}

/// Movement patterns for exercise classification
enum MovementPattern {
  /// Pushing weight away from body
  push,
  
  /// Pulling weight toward body
  pull,
  
  /// Bending at knees (squat pattern)
  squat,
  
  /// Bending at hips (deadlift pattern)
  hinge,
  
  /// Carrying weight while moving
  carry,
  
  /// Twisting/rotating movements
  rotation,
  
  /// Single-leg dominant movements
  singleLeg,
  
  /// Static holds (planks, etc.)
  isometric,
  
  /// Explosive jumping movements
  plyometric,
  
  /// Continuous rhythmic movement
  cardiovascular,
  
  /// Lengthening muscles
  stretch,
}

// =============================================================================
// RPG SYSTEM ENUMS
// =============================================================================

/// Core RPG stats that grow based on workout types
/// Each stat is influenced by specific exercise categories
enum PlayerStat {
  /// Built by: Strength exercises, heavy resistance
  /// Affects: Damage in RPG, strength-based challenges
  strength,
  
  /// Built by: Cardio, HIIT, long workouts
  /// Affects: Stamina bar, duration challenges
  endurance,
  
  /// Built by: HIIT, plyometrics, speed work
  /// Affects: Speed in RPG, reaction challenges
  agility,
  
  /// Built by: Flexibility, yoga, mobility work
  /// Affects: Defense in RPG, injury prevention bonus
  flexibility,
  
  /// Built by: Consistency, completing workouts, streaks
  /// Affects: Max HP, recovery rate in RPG
  vitality,
  
  /// Built by: Mind-body exercises, meditation, breathwork
  /// Affects: Special abilities cooldown, focus challenges
  focus,
}

/// Special attributes unlocked by specific workout types
/// These are the "specialized workouts" you mentioned
enum SpecialAttribute {
  /// Unlocked by: Swimming workouts
  aquaticMastery,
  
  /// Unlocked by: Skating/rollerblading workouts
  glacialGlide,
  
  /// Unlocked by: Running long distances
  marathoner,
  
  /// Unlocked by: Climbing/bouldering
  mountainScaler,
  
  /// Unlocked by: Cycling workouts
  ironRider,
  
  /// Unlocked by: Martial arts/combat training
  combatArts,
  
  /// Unlocked by: Yoga/flexibility mastery
  serpentFlexibility,
  
  /// Unlocked by: Heavy strength training
  titanStrength,
  
  /// Unlocked by: Dance/rhythm workouts
  rhythmMaster,
  
  /// Unlocked by: Extreme consistency (365 day streak)
  undyingSpirit,
}

/// Types of achievements/milestones
enum AchievementCategory {
  /// Based on workout streaks
  streak,
  
  /// Based on total workouts completed
  volume,
  
  /// Based on hitting stat thresholds
  statMilestone,
  
  /// Based on specific accomplishments
  challenge,
  
  /// Based on special activities
  specialActivity,
  
  /// Hidden achievements discovered through play
  hidden,
  
  /// Seasonal or time-limited achievements
  seasonal,
}

/// Rarity/tier of achievements and equipment rewards
enum ItemRarity {
  /// Common achievements, basic equipment
  common,
  
  /// Uncommon, moderate effort required
  uncommon,
  
  /// Rare, significant dedication needed
  rare,
  
  /// Epic, exceptional achievement
  epic,
  
  /// Legendary, extraordinary dedication
  legendary,
  
  /// Mythic, nearly impossible feats
  mythic,
}

// =============================================================================
// PROGRESS & PHASE ENUMS
// =============================================================================

/// User's current phase in the fitness journey
/// Phase 1 is the focus of the MVP
enum FitnessPhase {
  /// Phase 1: Building the habit, reaching baseline health
  /// Focus: Consistency over intensity
  gettingEngineGoing,
  
  /// Phase 2: Establishing routine, building foundation
  buildingFoundation,
  
  /// Phase 3: Progressive overload, targeted improvements
  progressiveGrowth,
  
  /// Phase 4: Advanced training, specific goals
  advancedTraining,
  
  /// Phase 5: Maintenance and lifestyle integration
  mastery,
}

/// Days of the week for scheduling
enum Weekday {
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday,
}

/// Time of day preferences for workouts
enum TimeOfDay {
  earlyMorning,  // 5am - 7am
  morning,       // 7am - 12pm
  afternoon,     // 12pm - 5pm
  evening,       // 5pm - 8pm
  lateEvening,   // 8pm - 11pm
  noPreference,
}

/// Units of measurement preference
enum MeasurementSystem {
  metric,   // kg, cm
  imperial, // lbs, inches
}
