/// ============================================================================
/// FITNESS RPG - USER PROFILE MODEL
/// ============================================================================
/// 
/// This file defines the core user profile and related data structures.
/// The user profile is the foundation for personalization and safety.
/// 
/// SAFETY CRITICAL: This data is used to filter exercises and prevent
/// injury. Always err on the side of caution when using this data.
/// 
/// Key Components:
/// - UserProfile: Main user data container
/// - Injury: Individual injury/condition record
/// - BodyMeasurements: Physical measurements for tracking
/// - UserPreferences: UI and notification preferences
/// - LocationInfo: User's location for accessibility considerations
/// 
/// ============================================================================

import 'enums.dart';

// =============================================================================
// INJURY MODEL
// =============================================================================

/// Represents a single injury, condition, or physical limitation.
/// 
/// SAFETY NOTE: When in doubt about an injury's impact on an exercise,
/// always exclude the exercise. User safety is paramount.
/// 
/// Example usage:
/// ```dart
/// final kneeInjury = Injury(
///   id: 'inj_001',
///   bodyRegion: BodyRegion.kneeLeft,
///   description: 'ACL tear from skiing',
///   severity: InjurySeverity.severe,
///   status: InjuryStatus.recovering,
///   dateOccurred: DateTime(2024, 1, 15),
///   contraindicatedMovements: [MovementPattern.squat, MovementPattern.plyometric],
///   notes: 'Physical therapy 2x/week, cleared for upper body',
/// );
/// ```
class Injury {
  /// Unique identifier for this injury record
  final String id;
  
  /// Body region affected by this injury
  final BodyRegion bodyRegion;
  
  /// User's description of the injury/condition
  final String description;
  
  /// How severe is the injury currently
  final InjurySeverity severity;
  
  /// Current status (active, recovering, healed, chronic)
  final InjuryStatus status;
  
  /// When the injury occurred (if known)
  final DateTime? dateOccurred;
  
  /// When the injury was reported/added to the system
  final DateTime dateReported;
  
  /// Expected recovery date (if applicable)
  final DateTime? expectedRecoveryDate;
  
  /// Movement patterns that should be avoided
  /// Used by workout generator to filter exercises
  final List<MovementPattern> contraindicatedMovements;
  
  /// Specific exercises to avoid (by exercise ID)
  final List<String> contraindicatedExerciseIds;
  
  /// Additional notes from the user
  final String? notes;
  
  /// Is this a medical professional's diagnosis?
  final bool professionallyDiagnosed;
  
  /// Is the user currently receiving treatment?
  final bool underTreatment;

  const Injury({
    required this.id,
    required this.bodyRegion,
    required this.description,
    required this.severity,
    required this.status,
    this.dateOccurred,
    required this.dateReported,
    this.expectedRecoveryDate,
    this.contraindicatedMovements = const [],
    this.contraindicatedExerciseIds = const [],
    this.notes,
    this.professionallyDiagnosed = false,
    this.underTreatment = false,
  });

  /// Creates a copy with updated fields
  Injury copyWith({
    String? id,
    BodyRegion? bodyRegion,
    String? description,
    InjurySeverity? severity,
    InjuryStatus? status,
    DateTime? dateOccurred,
    DateTime? dateReported,
    DateTime? expectedRecoveryDate,
    List<MovementPattern>? contraindicatedMovements,
    List<String>? contraindicatedExerciseIds,
    String? notes,
    bool? professionallyDiagnosed,
    bool? underTreatment,
  }) {
    return Injury(
      id: id ?? this.id,
      bodyRegion: bodyRegion ?? this.bodyRegion,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      dateOccurred: dateOccurred ?? this.dateOccurred,
      dateReported: dateReported ?? this.dateReported,
      expectedRecoveryDate: expectedRecoveryDate ?? this.expectedRecoveryDate,
      contraindicatedMovements: contraindicatedMovements ?? this.contraindicatedMovements,
      contraindicatedExerciseIds: contraindicatedExerciseIds ?? this.contraindicatedExerciseIds,
      notes: notes ?? this.notes,
      professionallyDiagnosed: professionallyDiagnosed ?? this.professionallyDiagnosed,
      underTreatment: underTreatment ?? this.underTreatment,
    );
  }

  /// Converts to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bodyRegion': bodyRegion.name,
      'description': description,
      'severity': severity.name,
      'status': status.name,
      'dateOccurred': dateOccurred?.toIso8601String(),
      'dateReported': dateReported.toIso8601String(),
      'expectedRecoveryDate': expectedRecoveryDate?.toIso8601String(),
      'contraindicatedMovements': contraindicatedMovements.map((m) => m.name).toList(),
      'contraindicatedExerciseIds': contraindicatedExerciseIds,
      'notes': notes,
      'professionallyDiagnosed': professionallyDiagnosed,
      'underTreatment': underTreatment,
    };
  }

  /// Creates from JSON storage
  factory Injury.fromJson(Map<String, dynamic> json) {
    return Injury(
      id: json['id'] as String,
      bodyRegion: BodyRegion.values.firstWhere((e) => e.name == json['bodyRegion']),
      description: json['description'] as String,
      severity: InjurySeverity.values.firstWhere((e) => e.name == json['severity']),
      status: InjuryStatus.values.firstWhere((e) => e.name == json['status']),
      dateOccurred: json['dateOccurred'] != null 
          ? DateTime.parse(json['dateOccurred'] as String)
          : null,
      dateReported: DateTime.parse(json['dateReported'] as String),
      expectedRecoveryDate: json['expectedRecoveryDate'] != null
          ? DateTime.parse(json['expectedRecoveryDate'] as String)
          : null,
      contraindicatedMovements: (json['contraindicatedMovements'] as List<dynamic>)
          .map((m) => MovementPattern.values.firstWhere((e) => e.name == m))
          .toList(),
      contraindicatedExerciseIds: List<String>.from(json['contraindicatedExerciseIds'] as List),
      notes: json['notes'] as String?,
      professionallyDiagnosed: json['professionallyDiagnosed'] as bool? ?? false,
      underTreatment: json['underTreatment'] as bool? ?? false,
    );
  }
}

// =============================================================================
// BODY MEASUREMENTS MODEL
// =============================================================================

/// Physical measurements for body composition tracking.
/// 
/// All measurements are stored in metric (kg, cm) internally.
/// Conversion to imperial happens in the presentation layer.
/// 
/// Note: Body fat estimation uses Navy method or similar formulas
/// based on available measurements. These are estimates only.
class BodyMeasurements {
  /// Unique identifier for this measurement record
  final String id;
  
  /// When these measurements were taken
  final DateTime dateTaken;
  
  /// Body weight in kilograms
  final double? weightKg;
  
  /// Height in centimeters
  final double? heightCm;
  
  /// Neck circumference in cm (used for body fat estimation)
  final double? neckCm;
  
  /// Chest circumference in cm
  final double? chestCm;
  
  /// Waist circumference at navel in cm
  final double? waistCm;
  
  /// Hip circumference at widest point in cm
  final double? hipsCm;
  
  /// Left bicep circumference (flexed) in cm
  final double? leftBicepCm;
  
  /// Right bicep circumference (flexed) in cm
  final double? rightBicepCm;
  
  /// Left thigh circumference at widest point in cm
  final double? leftThighCm;
  
  /// Right thigh circumference at widest point in cm
  final double? rightThighCm;
  
  /// Left calf circumference at widest point in cm
  final double? leftCalfCm;
  
  /// Right calf circumference at widest point in cm
  final double? rightCalfCm;
  
  /// User-entered body fat percentage (if they have a scale that measures this)
  final double? bodyFatPercentage;
  
  /// Notes about this measurement (conditions, time of day, etc.)
  final String? notes;

  const BodyMeasurements({
    required this.id,
    required this.dateTaken,
    this.weightKg,
    this.heightCm,
    this.neckCm,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.leftBicepCm,
    this.rightBicepCm,
    this.leftThighCm,
    this.rightThighCm,
    this.leftCalfCm,
    this.rightCalfCm,
    this.bodyFatPercentage,
    this.notes,
  });

  /// Calculates BMI if weight and height are available
  /// Formula: weight (kg) / height (m)²
  double? get bmi {
    if (weightKg == null || heightCm == null || heightCm == 0) return null;
    final heightM = heightCm! / 100;
    return weightKg! / (heightM * heightM);
  }

  /// Estimates body fat using Navy method (requires neck, waist, and height)
  /// For more accurate results, hip measurement is needed for female calculation
  /// Returns null if required measurements are missing
  /// 
  /// NOTE: This is an ESTIMATE. Encourage users to get professional
  /// body composition analysis if accuracy is important to them.
  double? estimateBodyFatNavy(BiologicalSex sex) {
    if (heightCm == null || waistCm == null || neckCm == null) return null;
    
    // If user provided their own measurement, prefer that
    if (bodyFatPercentage != null) return bodyFatPercentage;
    
    if (sex == BiologicalSex.male) {
      // Male formula: 495 / (1.0324 - 0.19077 * log10(waist - neck) + 0.15456 * log10(height)) - 450
      final logWaistNeck = _log10(waistCm! - neckCm!);
      final logHeight = _log10(heightCm!);
      final density = 1.0324 - 0.19077 * logWaistNeck + 0.15456 * logHeight;
      return (495 / density) - 450;
    } else if (sex == BiologicalSex.female && hipsCm != null) {
      // Female formula requires hip measurement
      final logWaistHipsNeck = _log10(waistCm! + hipsCm! - neckCm!);
      final logHeight = _log10(heightCm!);
      final density = 1.29579 - 0.35004 * logWaistHipsNeck + 0.22100 * logHeight;
      return (495 / density) - 450;
    }
    
    return null;
  }

  /// Estimates lean body mass
  double? estimateLeanMassKg(BiologicalSex sex) {
    if (weightKg == null) return null;
    final bf = estimateBodyFatNavy(sex);
    if (bf == null) return null;
    return weightKg! * (1 - bf / 100);
  }

  /// Helper for log base 10
  static double _log10(double x) => 0.434294481 * _ln(x);
  static double _ln(double x) {
    // Natural log approximation
    if (x <= 0) return double.negativeInfinity;
    double result = 0;
    while (x > 1.5) {
      x /= 2.718281828;
      result += 1;
    }
    x -= 1;
    double term = x;
    for (int i = 2; i <= 20; i++) {
      result += term / (i - 1) * (i % 2 == 0 ? -1 : 1);
      term *= x;
    }
    return result + x;
  }

  /// Creates a copy with updated fields
  BodyMeasurements copyWith({
    String? id,
    DateTime? dateTaken,
    double? weightKg,
    double? heightCm,
    double? neckCm,
    double? chestCm,
    double? waistCm,
    double? hipsCm,
    double? leftBicepCm,
    double? rightBicepCm,
    double? leftThighCm,
    double? rightThighCm,
    double? leftCalfCm,
    double? rightCalfCm,
    double? bodyFatPercentage,
    String? notes,
  }) {
    return BodyMeasurements(
      id: id ?? this.id,
      dateTaken: dateTaken ?? this.dateTaken,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      neckCm: neckCm ?? this.neckCm,
      chestCm: chestCm ?? this.chestCm,
      waistCm: waistCm ?? this.waistCm,
      hipsCm: hipsCm ?? this.hipsCm,
      leftBicepCm: leftBicepCm ?? this.leftBicepCm,
      rightBicepCm: rightBicepCm ?? this.rightBicepCm,
      leftThighCm: leftThighCm ?? this.leftThighCm,
      rightThighCm: rightThighCm ?? this.rightThighCm,
      leftCalfCm: leftCalfCm ?? this.leftCalfCm,
      rightCalfCm: rightCalfCm ?? this.rightCalfCm,
      bodyFatPercentage: bodyFatPercentage ?? this.bodyFatPercentage,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dateTaken': dateTaken.toIso8601String(),
      'weightKg': weightKg,
      'heightCm': heightCm,
      'neckCm': neckCm,
      'chestCm': chestCm,
      'waistCm': waistCm,
      'hipsCm': hipsCm,
      'leftBicepCm': leftBicepCm,
      'rightBicepCm': rightBicepCm,
      'leftThighCm': leftThighCm,
      'rightThighCm': rightThighCm,
      'leftCalfCm': leftCalfCm,
      'rightCalfCm': rightCalfCm,
      'bodyFatPercentage': bodyFatPercentage,
      'notes': notes,
    };
  }

  factory BodyMeasurements.fromJson(Map<String, dynamic> json) {
    return BodyMeasurements(
      id: json['id'] as String,
      dateTaken: DateTime.parse(json['dateTaken'] as String),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      neckCm: (json['neckCm'] as num?)?.toDouble(),
      chestCm: (json['chestCm'] as num?)?.toDouble(),
      waistCm: (json['waistCm'] as num?)?.toDouble(),
      hipsCm: (json['hipsCm'] as num?)?.toDouble(),
      leftBicepCm: (json['leftBicepCm'] as num?)?.toDouble(),
      rightBicepCm: (json['rightBicepCm'] as num?)?.toDouble(),
      leftThighCm: (json['leftThighCm'] as num?)?.toDouble(),
      rightThighCm: (json['rightThighCm'] as num?)?.toDouble(),
      leftCalfCm: (json['leftCalfCm'] as num?)?.toDouble(),
      rightCalfCm: (json['rightCalfCm'] as num?)?.toDouble(),
      bodyFatPercentage: (json['bodyFatPercentage'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
    );
  }
}

// =============================================================================
// LOCATION INFO MODEL
// =============================================================================

/// User's location information for accessibility considerations.
/// 
/// This is used to:
/// - Understand access to gyms, pools, outdoor spaces
/// - Consider climate for outdoor workout recommendations
/// - Account for urban vs rural equipment access
/// 
/// Privacy Note: Location is optional and stored locally only.
class LocationInfo {
  /// Country (for general context)
  final String? country;
  
  /// State/Province/Region
  final String? region;
  
  /// City (optional, for more specific recommendations)
  final String? city;
  
  /// Climate type affects outdoor workout recommendations
  final ClimateType? climate;
  
  /// Living situation affects space for home workouts
  final LivingSituation? livingSituation;
  
  /// Access to outdoor exercise spaces
  final bool hasOutdoorAccess;
  
  /// Access to a gym or fitness facility
  final bool hasGymAccess;
  
  /// Access to a swimming pool
  final bool hasPoolAccess;

  const LocationInfo({
    this.country,
    this.region,
    this.city,
    this.climate,
    this.livingSituation,
    this.hasOutdoorAccess = true,
    this.hasGymAccess = false,
    this.hasPoolAccess = false,
  });

  LocationInfo copyWith({
    String? country,
    String? region,
    String? city,
    ClimateType? climate,
    LivingSituation? livingSituation,
    bool? hasOutdoorAccess,
    bool? hasGymAccess,
    bool? hasPoolAccess,
  }) {
    return LocationInfo(
      country: country ?? this.country,
      region: region ?? this.region,
      city: city ?? this.city,
      climate: climate ?? this.climate,
      livingSituation: livingSituation ?? this.livingSituation,
      hasOutdoorAccess: hasOutdoorAccess ?? this.hasOutdoorAccess,
      hasGymAccess: hasGymAccess ?? this.hasGymAccess,
      hasPoolAccess: hasPoolAccess ?? this.hasPoolAccess,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'country': country,
      'region': region,
      'city': city,
      'climate': climate?.name,
      'livingSituation': livingSituation?.name,
      'hasOutdoorAccess': hasOutdoorAccess,
      'hasGymAccess': hasGymAccess,
      'hasPoolAccess': hasPoolAccess,
    };
  }

  factory LocationInfo.fromJson(Map<String, dynamic> json) {
    return LocationInfo(
      country: json['country'] as String?,
      region: json['region'] as String?,
      city: json['city'] as String?,
      climate: json['climate'] != null
          ? ClimateType.values.firstWhere((e) => e.name == json['climate'])
          : null,
      livingSituation: json['livingSituation'] != null
          ? LivingSituation.values.firstWhere((e) => e.name == json['livingSituation'])
          : null,
      hasOutdoorAccess: json['hasOutdoorAccess'] as bool? ?? true,
      hasGymAccess: json['hasGymAccess'] as bool? ?? false,
      hasPoolAccess: json['hasPoolAccess'] as bool? ?? false,
    );
  }
}

/// Climate types affecting outdoor workout recommendations
enum ClimateType {
  tropical,      // Hot and humid year-round
  dry,           // Arid/semi-arid
  temperate,     // Mild, distinct seasons
  continental,   // Hot summers, cold winters
  polar,         // Very cold
}

/// Living situation affects available space for home workouts
enum LivingSituation {
  apartment,          // Limited space
  houseSmall,         // Some space
  houseLarge,         // Plenty of space
  dormitory,          // Very limited
  sharedLiving,       // Varies
  other,
}

// =============================================================================
// USER PREFERENCES MODEL
// =============================================================================

/// UI and notification preferences.
/// Separate from health data for clear separation of concerns.
class UserPreferences {
  /// Preferred measurement system
  final MeasurementSystem measurementSystem;
  
  /// Dark mode enabled
  final bool darkMode;
  
  /// Preferred workout days
  final List<Weekday> preferredWorkoutDays;
  
  /// Preferred time of day for workouts
  final TimeOfDay preferredWorkoutTime;
  
  /// How long user typically has for workouts (in minutes)
  final int typicalWorkoutDurationMinutes;
  
  /// Enable workout reminder notifications
  final bool notifyWorkoutReminders;
  
  /// Enable streak notifications
  final bool notifyStreakReminders;
  
  /// Enable achievement notifications
  final bool notifyAchievements;
  
  /// Enable level-up notifications
  final bool notifyLevelUp;
  
  /// RPG avatar customization theme
  final String avatarTheme;
  
  /// Language preference (ISO 639-1 code)
  final String languageCode;

  const UserPreferences({
    this.measurementSystem = MeasurementSystem.metric,
    this.darkMode = true, // Anime aesthetic often looks better in dark mode
    this.preferredWorkoutDays = const [
      Weekday.monday,
      Weekday.wednesday,
      Weekday.friday,
    ],
    this.preferredWorkoutTime = TimeOfDay.morning,
    this.typicalWorkoutDurationMinutes = 30,
    this.notifyWorkoutReminders = true,
    this.notifyStreakReminders = true,
    this.notifyAchievements = true,
    this.notifyLevelUp = true,
    this.avatarTheme = 'default',
    this.languageCode = 'en',
  });

  UserPreferences copyWith({
    MeasurementSystem? measurementSystem,
    bool? darkMode,
    List<Weekday>? preferredWorkoutDays,
    TimeOfDay? preferredWorkoutTime,
    int? typicalWorkoutDurationMinutes,
    bool? notifyWorkoutReminders,
    bool? notifyStreakReminders,
    bool? notifyAchievements,
    bool? notifyLevelUp,
    String? avatarTheme,
    String? languageCode,
  }) {
    return UserPreferences(
      measurementSystem: measurementSystem ?? this.measurementSystem,
      darkMode: darkMode ?? this.darkMode,
      preferredWorkoutDays: preferredWorkoutDays ?? this.preferredWorkoutDays,
      preferredWorkoutTime: preferredWorkoutTime ?? this.preferredWorkoutTime,
      typicalWorkoutDurationMinutes: typicalWorkoutDurationMinutes ?? this.typicalWorkoutDurationMinutes,
      notifyWorkoutReminders: notifyWorkoutReminders ?? this.notifyWorkoutReminders,
      notifyStreakReminders: notifyStreakReminders ?? this.notifyStreakReminders,
      notifyAchievements: notifyAchievements ?? this.notifyAchievements,
      notifyLevelUp: notifyLevelUp ?? this.notifyLevelUp,
      avatarTheme: avatarTheme ?? this.avatarTheme,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'measurementSystem': measurementSystem.name,
      'darkMode': darkMode,
      'preferredWorkoutDays': preferredWorkoutDays.map((d) => d.name).toList(),
      'preferredWorkoutTime': preferredWorkoutTime.name,
      'typicalWorkoutDurationMinutes': typicalWorkoutDurationMinutes,
      'notifyWorkoutReminders': notifyWorkoutReminders,
      'notifyStreakReminders': notifyStreakReminders,
      'notifyAchievements': notifyAchievements,
      'notifyLevelUp': notifyLevelUp,
      'avatarTheme': avatarTheme,
      'languageCode': languageCode,
    };
  }

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      measurementSystem: MeasurementSystem.values
          .firstWhere((e) => e.name == json['measurementSystem']),
      darkMode: json['darkMode'] as bool? ?? true,
      preferredWorkoutDays: (json['preferredWorkoutDays'] as List<dynamic>)
          .map((d) => Weekday.values.firstWhere((e) => e.name == d))
          .toList(),
      preferredWorkoutTime: TimeOfDay.values
          .firstWhere((e) => e.name == json['preferredWorkoutTime']),
      typicalWorkoutDurationMinutes: json['typicalWorkoutDurationMinutes'] as int? ?? 30,
      notifyWorkoutReminders: json['notifyWorkoutReminders'] as bool? ?? true,
      notifyStreakReminders: json['notifyStreakReminders'] as bool? ?? true,
      notifyAchievements: json['notifyAchievements'] as bool? ?? true,
      notifyLevelUp: json['notifyLevelUp'] as bool? ?? true,
      avatarTheme: json['avatarTheme'] as String? ?? 'default',
      languageCode: json['languageCode'] as String? ?? 'en',
    );
  }
}

// =============================================================================
// MAIN USER PROFILE MODEL
// =============================================================================

/// The complete user profile containing all personal data.
/// 
/// This is the central data structure for personalization.
/// All workout generation, nutrition guidance, and recommendations
/// are based on this profile.
/// 
/// SAFETY CRITICAL FIELDS:
/// - injuries: Must be checked before suggesting ANY exercise
/// - physicalLimitations: Hard constraints on exercise selection
/// - dietaryRestrictions: Must be respected in all nutrition guidance
/// - age: Affects appropriate intensity levels
/// 
/// Example usage:
/// ```dart
/// final user = UserProfile(
///   id: 'user_001',
///   displayName: 'Hero',
///   dateCreated: DateTime.now(),
///   dateOfBirth: DateTime(1990, 5, 15),
///   biologicalSex: BiologicalSex.male,
///   heightCm: 175,
///   currentWeightKg: 80,
///   fitnessGoals: [FitnessGoal.buildConsistency, FitnessGoal.buildMuscle],
///   experienceLevel: ExperienceLevel.beginner,
///   // ... other fields
/// );
/// ```
class UserProfile {
  // -------------------------------------------------------------------------
  // IDENTITY & METADATA
  // -------------------------------------------------------------------------
  
  /// Unique identifier for this user
  final String id;
  
  /// Display name / character name for RPG
  final String displayName;
  
  /// When the account was created
  final DateTime dateCreated;
  
  /// Last time profile was updated
  final DateTime lastUpdated;
  
  /// Has user completed onboarding questionnaire
  final bool onboardingComplete;
  
  // -------------------------------------------------------------------------
  // BASIC DEMOGRAPHICS
  // -------------------------------------------------------------------------
  
  /// Date of birth (for age-appropriate recommendations)
  final DateTime? dateOfBirth;
  
  /// Biological sex (for physiological calculations)
  final BiologicalSex biologicalSex;
  
  /// Height in centimeters
  final double? heightCm;
  
  /// Current weight in kilograms
  final double? currentWeightKg;
  
  /// Goal weight in kilograms (if applicable)
  final double? goalWeightKg;
  
  // -------------------------------------------------------------------------
  // FITNESS PROFILE
  // -------------------------------------------------------------------------
  
  /// Primary and secondary fitness goals
  final List<FitnessGoal> fitnessGoals;
  
  /// Self-reported experience level
  final ExperienceLevel experienceLevel;
  
  /// Activity level outside of workouts
  final ActivityLevel activityLevel;
  
  /// Current phase in fitness journey
  final FitnessPhase currentPhase;
  
  // -------------------------------------------------------------------------
  // SAFETY CRITICAL: HEALTH & LIMITATIONS
  // -------------------------------------------------------------------------
  
  /// List of injuries and conditions
  /// CRITICAL: Always check before exercise selection
  final List<Injury> injuries;
  
  /// Physical limitations affecting exercise selection
  /// CRITICAL: These are hard constraints
  final List<PhysicalLimitation> physicalLimitations;
  
  /// Has user received medical clearance for exercise?
  /// Recommend seeking clearance if false and significant risk factors
  final bool hasMedicalClearance;
  
  /// Emergency contact (optional but recommended)
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  
  // -------------------------------------------------------------------------
  // DIETARY INFORMATION
  // -------------------------------------------------------------------------
  
  /// Dietary restrictions and allergies
  /// CRITICAL: Must be respected in all nutrition guidance
  final List<DietaryRestriction> dietaryRestrictions;
  
  /// Custom dietary notes (user-entered)
  final String? dietaryNotes;
  
  /// Food access limitations
  final List<FoodAccessLimitation> foodAccessLimitations;
  
  // -------------------------------------------------------------------------
  // EQUIPMENT & LOCATION
  // -------------------------------------------------------------------------
  
  /// Equipment user has access to
  final List<Equipment> availableEquipment;
  
  /// Location and accessibility info
  final LocationInfo? locationInfo;
  
  // -------------------------------------------------------------------------
  // PREFERENCES
  // -------------------------------------------------------------------------
  
  /// UI and notification preferences
  final UserPreferences preferences;
  
  // -------------------------------------------------------------------------
  // HISTORICAL DATA
  // -------------------------------------------------------------------------
  
  /// All body measurements over time
  final List<BodyMeasurements> measurementHistory;

  const UserProfile({
    required this.id,
    required this.displayName,
    required this.dateCreated,
    DateTime? lastUpdated,
    this.onboardingComplete = false,
    this.dateOfBirth,
    this.biologicalSex = BiologicalSex.preferNotToSay,
    this.heightCm,
    this.currentWeightKg,
    this.goalWeightKg,
    this.fitnessGoals = const [FitnessGoal.buildConsistency],
    this.experienceLevel = ExperienceLevel.beginner,
    this.activityLevel = ActivityLevel.sedentary,
    this.currentPhase = FitnessPhase.gettingEngineGoing,
    this.injuries = const [],
    this.physicalLimitations = const [],
    this.hasMedicalClearance = false,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.dietaryRestrictions = const [],
    this.dietaryNotes,
    this.foodAccessLimitations = const [],
    this.availableEquipment = const [Equipment.none],
    this.locationInfo,
    this.preferences = const UserPreferences(),
    this.measurementHistory = const [],
  }) : lastUpdated = lastUpdated ?? dateCreated;

  // -------------------------------------------------------------------------
  // COMPUTED PROPERTIES
  // -------------------------------------------------------------------------
  
  /// Calculates user's age from date of birth
  int? get age {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    int age = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      age--;
    }
    return age;
  }

  /// Checks if user is a minor (under 18)
  /// Different recommendations may apply
  bool get isMinor => age != null && age! < 18;

  /// Checks if user is a senior (65+)
  /// May need modified intensity levels
  bool get isSenior => age != null && age! >= 65;

  /// Gets the most recent body measurements
  BodyMeasurements? get latestMeasurements {
    if (measurementHistory.isEmpty) return null;
    return measurementHistory.reduce((a, b) => 
        a.dateTaken.isAfter(b.dateTaken) ? a : b);
  }

  /// Calculates BMI from current height and weight
  double? get currentBmi {
    if (currentWeightKg == null || heightCm == null || heightCm == 0) return null;
    final heightM = heightCm! / 100;
    return currentWeightKg! / (heightM * heightM);
  }

  /// Estimates Basal Metabolic Rate using Mifflin-St Jeor equation
  /// Returns calories burned at rest per day
  double? get estimatedBmr {
    if (currentWeightKg == null || heightCm == null || age == null) return null;
    
    if (biologicalSex == BiologicalSex.male) {
      return (10 * currentWeightKg!) + (6.25 * heightCm!) - (5 * age!) + 5;
    } else if (biologicalSex == BiologicalSex.female) {
      return (10 * currentWeightKg!) + (6.25 * heightCm!) - (5 * age!) - 161;
    }
    // For preferNotToSay, use average of male/female formulas
    final male = (10 * currentWeightKg!) + (6.25 * heightCm!) - (5 * age!) + 5;
    final female = (10 * currentWeightKg!) + (6.25 * heightCm!) - (5 * age!) - 161;
    return (male + female) / 2;
  }

  /// Estimates Total Daily Energy Expenditure
  double? get estimatedTdee {
    final bmr = estimatedBmr;
    if (bmr == null) return null;
    
    final multiplier = switch (activityLevel) {
      ActivityLevel.sedentary => 1.2,
      ActivityLevel.lightlyActive => 1.375,
      ActivityLevel.moderatelyActive => 1.55,
      ActivityLevel.veryActive => 1.725,
      ActivityLevel.extremelyActive => 1.9,
    };
    
    return bmr * multiplier;
  }

  /// Checks if user has any active injuries
  bool get hasActiveInjuries => 
      injuries.any((i) => i.status == InjuryStatus.active || i.status == InjuryStatus.recovering);

  /// Gets all body regions currently affected by injury
  Set<BodyRegion> get injuredRegions =>
      injuries
          .where((i) => i.status == InjuryStatus.active || i.status == InjuryStatus.recovering)
          .map((i) => i.bodyRegion)
          .toSet();

  /// Gets all movement patterns to avoid based on injuries and limitations
  Set<MovementPattern> get contraindicatedMovements {
    final movements = <MovementPattern>{};
    
    // Add movements from injuries
    for (final injury in injuries) {
      if (injury.status == InjuryStatus.active || injury.status == InjuryStatus.recovering) {
        movements.addAll(injury.contraindicatedMovements);
      }
    }
    
    // Add movements from physical limitations
    for (final limitation in physicalLimitations) {
      switch (limitation) {
        case PhysicalLimitation.noHighImpact:
          movements.add(MovementPattern.plyometric);
          movements.add(MovementPattern.cardiovascular);
          break;
        case PhysicalLimitation.noOverheadMovements:
          movements.add(MovementPattern.push);
          break;
        case PhysicalLimitation.limitedMobility:
          movements.add(MovementPattern.squat);
          movements.add(MovementPattern.hinge);
          break;
        case PhysicalLimitation.balanceIssues:
          movements.add(MovementPattern.singleLeg);
          break;
        default:
          break;
      }
    }
    
    return movements;
  }

  // -------------------------------------------------------------------------
  // COPY WITH
  // -------------------------------------------------------------------------

  UserProfile copyWith({
    String? id,
    String? displayName,
    DateTime? dateCreated,
    DateTime? lastUpdated,
    bool? onboardingComplete,
    DateTime? dateOfBirth,
    BiologicalSex? biologicalSex,
    double? heightCm,
    double? currentWeightKg,
    double? goalWeightKg,
    List<FitnessGoal>? fitnessGoals,
    ExperienceLevel? experienceLevel,
    ActivityLevel? activityLevel,
    FitnessPhase? currentPhase,
    List<Injury>? injuries,
    List<PhysicalLimitation>? physicalLimitations,
    bool? hasMedicalClearance,
    String? emergencyContactName,
    String? emergencyContactPhone,
    List<DietaryRestriction>? dietaryRestrictions,
    String? dietaryNotes,
    List<FoodAccessLimitation>? foodAccessLimitations,
    List<Equipment>? availableEquipment,
    LocationInfo? locationInfo,
    UserPreferences? preferences,
    List<BodyMeasurements>? measurementHistory,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      dateCreated: dateCreated ?? this.dateCreated,
      lastUpdated: lastUpdated ?? DateTime.now(),
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      biologicalSex: biologicalSex ?? this.biologicalSex,
      heightCm: heightCm ?? this.heightCm,
      currentWeightKg: currentWeightKg ?? this.currentWeightKg,
      goalWeightKg: goalWeightKg ?? this.goalWeightKg,
      fitnessGoals: fitnessGoals ?? this.fitnessGoals,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      activityLevel: activityLevel ?? this.activityLevel,
      currentPhase: currentPhase ?? this.currentPhase,
      injuries: injuries ?? this.injuries,
      physicalLimitations: physicalLimitations ?? this.physicalLimitations,
      hasMedicalClearance: hasMedicalClearance ?? this.hasMedicalClearance,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      dietaryRestrictions: dietaryRestrictions ?? this.dietaryRestrictions,
      dietaryNotes: dietaryNotes ?? this.dietaryNotes,
      foodAccessLimitations: foodAccessLimitations ?? this.foodAccessLimitations,
      availableEquipment: availableEquipment ?? this.availableEquipment,
      locationInfo: locationInfo ?? this.locationInfo,
      preferences: preferences ?? this.preferences,
      measurementHistory: measurementHistory ?? this.measurementHistory,
    );
  }

  // -------------------------------------------------------------------------
  // JSON SERIALIZATION
  // -------------------------------------------------------------------------

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'dateCreated': dateCreated.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
      'onboardingComplete': onboardingComplete,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'biologicalSex': biologicalSex.name,
      'heightCm': heightCm,
      'currentWeightKg': currentWeightKg,
      'goalWeightKg': goalWeightKg,
      'fitnessGoals': fitnessGoals.map((g) => g.name).toList(),
      'experienceLevel': experienceLevel.name,
      'activityLevel': activityLevel.name,
      'currentPhase': currentPhase.name,
      'injuries': injuries.map((i) => i.toJson()).toList(),
      'physicalLimitations': physicalLimitations.map((l) => l.name).toList(),
      'hasMedicalClearance': hasMedicalClearance,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'dietaryRestrictions': dietaryRestrictions.map((d) => d.name).toList(),
      'dietaryNotes': dietaryNotes,
      'foodAccessLimitations': foodAccessLimitations.map((f) => f.name).toList(),
      'availableEquipment': availableEquipment.map((e) => e.name).toList(),
      'locationInfo': locationInfo?.toJson(),
      'preferences': preferences.toJson(),
      'measurementHistory': measurementHistory.map((m) => m.toJson()).toList(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      dateCreated: DateTime.parse(json['dateCreated'] as String),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      dateOfBirth: json['dateOfBirth'] != null 
          ? DateTime.parse(json['dateOfBirth'] as String)
          : null,
      biologicalSex: BiologicalSex.values
          .firstWhere((e) => e.name == json['biologicalSex']),
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      currentWeightKg: (json['currentWeightKg'] as num?)?.toDouble(),
      goalWeightKg: (json['goalWeightKg'] as num?)?.toDouble(),
      fitnessGoals: (json['fitnessGoals'] as List<dynamic>)
          .map((g) => FitnessGoal.values.firstWhere((e) => e.name == g))
          .toList(),
      experienceLevel: ExperienceLevel.values
          .firstWhere((e) => e.name == json['experienceLevel']),
      activityLevel: ActivityLevel.values
          .firstWhere((e) => e.name == json['activityLevel']),
      currentPhase: FitnessPhase.values
          .firstWhere((e) => e.name == json['currentPhase']),
      injuries: (json['injuries'] as List<dynamic>)
          .map((i) => Injury.fromJson(i as Map<String, dynamic>))
          .toList(),
      physicalLimitations: (json['physicalLimitations'] as List<dynamic>)
          .map((l) => PhysicalLimitation.values.firstWhere((e) => e.name == l))
          .toList(),
      hasMedicalClearance: json['hasMedicalClearance'] as bool? ?? false,
      emergencyContactName: json['emergencyContactName'] as String?,
      emergencyContactPhone: json['emergencyContactPhone'] as String?,
      dietaryRestrictions: (json['dietaryRestrictions'] as List<dynamic>)
          .map((d) => DietaryRestriction.values.firstWhere((e) => e.name == d))
          .toList(),
      dietaryNotes: json['dietaryNotes'] as String?,
      foodAccessLimitations: (json['foodAccessLimitations'] as List<dynamic>)
          .map((f) => FoodAccessLimitation.values.firstWhere((e) => e.name == f))
          .toList(),
      availableEquipment: (json['availableEquipment'] as List<dynamic>)
          .map((e) => Equipment.values.firstWhere((eq) => eq.name == e))
          .toList(),
      locationInfo: json['locationInfo'] != null
          ? LocationInfo.fromJson(json['locationInfo'] as Map<String, dynamic>)
          : null,
      preferences: UserPreferences.fromJson(json['preferences'] as Map<String, dynamic>),
      measurementHistory: (json['measurementHistory'] as List<dynamic>)
          .map((m) => BodyMeasurements.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}
