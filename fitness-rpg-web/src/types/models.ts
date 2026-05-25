import {
  ActivityLevel,
  AvatarStyle,
  ExperienceLevel,
  FitnessGoal,
  PlayerStat,
  Rank,
  RANK_MIN_LEVEL,
} from './enums';

export interface StatValue {
  stat: PlayerStat;
  baseValue: number;
  equipmentBonus: number;
  temporaryBonus: number;
  totalXp: number;
}

export interface PlayerStats {
  id: string;
  userId: string;
  level: number;
  currentXp: number;
  totalLifetimeXp: number;
  stats: Record<PlayerStat, StatValue>;
  currentStreak: number;
  longestStreak: number;
  totalWorkoutsCompleted: number;
  lastWorkoutDate: string | null;
  avatarStyle: AvatarStyle;
  dateCreated: string;
  lastUpdated: string;
}

export interface UserProfile {
  id: string;
  name: string;
  fitnessGoal: FitnessGoal;
  experienceLevel: ExperienceLevel;
  activityLevel: ActivityLevel;
  dateCreated: string;
}

export function xpForLevel(level: number): number {
  return Math.floor(100 * Math.pow(level, 1.5));
}

export function rankForLevel(level: number): Rank {
  const ranks = [Rank.S, Rank.A, Rank.B, Rank.C, Rank.D, Rank.E] as Rank[];
  for (const rank of ranks) {
    if (level >= RANK_MIN_LEVEL[rank]) return rank;
  }
  return Rank.E;
}

export function effectiveStat(sv: StatValue): number {
  return sv.baseValue + sv.equipmentBonus + sv.temporaryBonus;
}

export function createDefaultStats(userId: string, avatarStyle: AvatarStyle): PlayerStats {
  const now = new Date().toISOString();
  const stats = Object.values(PlayerStat).reduce((acc, stat) => {
    acc[stat] = { stat, baseValue: 1.0, equipmentBonus: 0, temporaryBonus: 0, totalXp: 0 };
    return acc;
  }, {} as Record<PlayerStat, StatValue>);

  return {
    id: `stats_${Date.now()}`,
    userId,
    level: 1,
    currentXp: 0,
    totalLifetimeXp: 0,
    stats,
    currentStreak: 0,
    longestStreak: 0,
    totalWorkoutsCompleted: 0,
    lastWorkoutDate: null,
    avatarStyle,
    dateCreated: now,
    lastUpdated: now,
  };
}
