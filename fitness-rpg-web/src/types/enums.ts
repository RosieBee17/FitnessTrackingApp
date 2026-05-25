export enum BiologicalSex {
  Male = 'male',
  Female = 'female',
  PreferNotToSay = 'preferNotToSay',
}

export enum FitnessGoal {
  BuildMuscle = 'buildMuscle',
  LoseWeight = 'loseWeight',
  ImproveEndurance = 'improveEndurance',
  ImproveFlexibility = 'improveFlexibility',
  MaintainHealth = 'maintainHealth',
  AthleticPerformance = 'athleticPerformance',
  BuildConsistency = 'buildConsistency',
}

export const FITNESS_GOAL_LABELS: Record<FitnessGoal, string> = {
  [FitnessGoal.BuildMuscle]: 'Build Muscle',
  [FitnessGoal.LoseWeight]: 'Lose Weight',
  [FitnessGoal.ImproveEndurance]: 'Endurance',
  [FitnessGoal.ImproveFlexibility]: 'Flexibility',
  [FitnessGoal.MaintainHealth]: 'Stay Healthy',
  [FitnessGoal.AthleticPerformance]: 'Athletic',
  [FitnessGoal.BuildConsistency]: 'Build Habit',
};

export const FITNESS_GOAL_ICONS: Record<FitnessGoal, string> = {
  [FitnessGoal.BuildMuscle]: '💪',
  [FitnessGoal.LoseWeight]: '🔥',
  [FitnessGoal.ImproveEndurance]: '🏃',
  [FitnessGoal.ImproveFlexibility]: '🧘',
  [FitnessGoal.MaintainHealth]: '❤️',
  [FitnessGoal.AthleticPerformance]: '⚡',
  [FitnessGoal.BuildConsistency]: '📅',
};

export enum ExperienceLevel {
  Beginner = 'beginner',
  Novice = 'novice',
  Intermediate = 'intermediate',
  Advanced = 'advanced',
  Expert = 'expert',
}

export const EXP_LEVEL_LABELS: Record<ExperienceLevel, string> = {
  [ExperienceLevel.Beginner]: 'Beginner',
  [ExperienceLevel.Novice]: 'Novice',
  [ExperienceLevel.Intermediate]: 'Intermediate',
  [ExperienceLevel.Advanced]: 'Advanced',
  [ExperienceLevel.Expert]: 'Expert',
};

export const EXP_LEVEL_DESC: Record<ExperienceLevel, string> = {
  [ExperienceLevel.Beginner]: 'Never trained or 1+ yr break',
  [ExperienceLevel.Novice]: '3–12 months of training',
  [ExperienceLevel.Intermediate]: '1–3 years of training',
  [ExperienceLevel.Advanced]: '3+ years of structured training',
  [ExperienceLevel.Expert]: 'Competitive athlete / professional',
};

export enum ActivityLevel {
  Sedentary = 'sedentary',
  LightlyActive = 'lightlyActive',
  ModeratelyActive = 'moderatelyActive',
  VeryActive = 'veryActive',
  ExtremelyActive = 'extremelyActive',
}

export const ACTIVITY_LEVEL_LABELS: Record<ActivityLevel, string> = {
  [ActivityLevel.Sedentary]: 'Sedentary',
  [ActivityLevel.LightlyActive]: 'Lightly Active',
  [ActivityLevel.ModeratelyActive]: 'Moderately Active',
  [ActivityLevel.VeryActive]: 'Very Active',
  [ActivityLevel.ExtremelyActive]: 'Extremely Active',
};

export const ACTIVITY_LEVEL_DESC: Record<ActivityLevel, string> = {
  [ActivityLevel.Sedentary]: 'Desk job, minimal movement',
  [ActivityLevel.LightlyActive]: 'Light walking, some stairs',
  [ActivityLevel.ModeratelyActive]: 'Regular movement, active job',
  [ActivityLevel.VeryActive]: 'Physical job, lots of movement',
  [ActivityLevel.ExtremelyActive]: 'Athlete or extremely physical job',
};

export enum PlayerStat {
  Strength = 'strength',
  Endurance = 'endurance',
  Agility = 'agility',
  Flexibility = 'flexibility',
  Vitality = 'vitality',
  Focus = 'focus',
}

export const STAT_LABELS: Record<PlayerStat, string> = {
  [PlayerStat.Strength]: 'STR',
  [PlayerStat.Endurance]: 'END',
  [PlayerStat.Agility]: 'AGI',
  [PlayerStat.Flexibility]: 'FLEX',
  [PlayerStat.Vitality]: 'VIT',
  [PlayerStat.Focus]: 'FOC',
};

export const STAT_COLORS: Record<PlayerStat, string> = {
  [PlayerStat.Strength]: '#f85050',
  [PlayerStat.Endurance]: '#f8a030',
  [PlayerStat.Agility]: '#f8d030',
  [PlayerStat.Flexibility]: '#78c850',
  [PlayerStat.Vitality]: '#58d8a8',
  [PlayerStat.Focus]: '#6890f0',
};

export enum Rank {
  E = 'E',
  D = 'D',
  C = 'C',
  B = 'B',
  A = 'A',
  S = 'S',
}

export const RANK_COLORS: Record<Rank, string> = {
  [Rank.E]: '#9e9e9e',
  [Rank.D]: '#78c850',
  [Rank.C]: '#6890f0',
  [Rank.B]: '#a040a0',
  [Rank.A]: '#f8d030',
  [Rank.S]: '#f85050',
};

export const RANK_MIN_LEVEL: Record<Rank, number> = {
  [Rank.E]: 1,
  [Rank.D]: 10,
  [Rank.C]: 25,
  [Rank.B]: 50,
  [Rank.A]: 75,
  [Rank.S]: 100,
};

export enum AvatarStyle {
  Warrior = 'warrior',
  Ranger = 'ranger',
  Mage = 'mage',
  Monk = 'monk',
}

export const AVATAR_LABELS: Record<AvatarStyle, string> = {
  [AvatarStyle.Warrior]: 'Warrior',
  [AvatarStyle.Ranger]: 'Ranger',
  [AvatarStyle.Mage]: 'Mage',
  [AvatarStyle.Monk]: 'Monk',
};

export const AVATAR_DESC: Record<AvatarStyle, string> = {
  [AvatarStyle.Warrior]: 'Masters strength through iron discipline',
  [AvatarStyle.Ranger]: 'Swift and tireless, never stops moving',
  [AvatarStyle.Mage]: 'Commands body and mind with equal precision',
  [AvatarStyle.Monk]: 'Finds power in stillness and flexibility',
};

export const AVATAR_BONUS_STAT: Record<AvatarStyle, PlayerStat> = {
  [AvatarStyle.Warrior]: PlayerStat.Strength,
  [AvatarStyle.Ranger]: PlayerStat.Endurance,
  [AvatarStyle.Mage]: PlayerStat.Focus,
  [AvatarStyle.Monk]: PlayerStat.Flexibility,
};

export const AVATAR_COLORS: Record<AvatarStyle, { primary: string; secondary: string; skin: string }> = {
  [AvatarStyle.Warrior]: { primary: '#c0392b', secondary: '#7f8c8d', skin: '#f0c27f' },
  [AvatarStyle.Ranger]: { primary: '#27ae60', secondary: '#8e6b3e', skin: '#c8956c' },
  [AvatarStyle.Mage]: { primary: '#8e44ad', secondary: '#2c3e50', skin: '#f5cba7' },
  [AvatarStyle.Monk]: { primary: '#e67e22', secondary: '#f39c12', skin: '#d4a574' },
};
