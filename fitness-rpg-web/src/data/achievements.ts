export type AchRarity = 'common' | 'uncommon' | 'rare' | 'epic' | 'legendary';
export type AchCategory = 'volume' | 'streak' | 'milestone' | 'challenge';
export type AchCriteriaType = 'workouts' | 'streak' | 'level' | 'totalXp';

export interface AchDef {
  id: string;
  icon: string;
  name: string;
  description: string;
  category: AchCategory;
  rarity: AchRarity;
  xpReward: number;
  type: AchCriteriaType;
  target: number;
}

export const RARITY_COLORS: Record<AchRarity, string> = {
  common: '#9e9e9e',
  uncommon: '#78c850',
  rare: '#6890f0',
  epic: '#a040a0',
  legendary: '#f8d030',
};

export const ACH_CATEGORY_LABELS: Record<AchCategory, string> = {
  volume: 'VOLUME',
  streak: 'STREAK',
  milestone: 'MILESTONE',
  challenge: 'CHALLENGE',
};

export const ACHIEVEMENTS: AchDef[] = [
  // Volume — workouts completed
  { id: 'first_workout', icon: '🏋️', name: 'First Steps',       description: 'Complete your first workout',   category: 'volume',    rarity: 'common',    xpReward: 50,   type: 'workouts', target: 1   },
  { id: 'workouts_5',    icon: '⚔️',  name: 'Rookie Warrior',   description: 'Complete 5 workouts',           category: 'volume',    rarity: 'common',    xpReward: 100,  type: 'workouts', target: 5   },
  { id: 'workouts_10',   icon: '🛡️',  name: 'Disciplined',      description: 'Complete 10 workouts',          category: 'volume',    rarity: 'uncommon',  xpReward: 200,  type: 'workouts', target: 10  },
  { id: 'workouts_25',   icon: '⚡',  name: 'Iron Will',         description: 'Complete 25 workouts',          category: 'volume',    rarity: 'rare',      xpReward: 500,  type: 'workouts', target: 25  },
  { id: 'workouts_50',   icon: '🔥',  name: 'Unstoppable',       description: 'Complete 50 workouts',          category: 'volume',    rarity: 'epic',      xpReward: 1000, type: 'workouts', target: 50  },
  { id: 'workouts_100',  icon: '💎',  name: 'Centennial',        description: 'Complete 100 workouts',         category: 'volume',    rarity: 'legendary', xpReward: 2500, type: 'workouts', target: 100 },
  // Streak — longest streak ever
  { id: 'streak_3',  icon: '🔥', name: 'Warm Streak',       description: 'Reach a 3-day streak',         category: 'streak',    rarity: 'common',    xpReward: 75,  type: 'streak', target: 3  },
  { id: 'streak_7',  icon: '📅', name: 'Week Warrior',      description: 'Reach a 7-day streak',         category: 'streak',    rarity: 'uncommon',  xpReward: 150, type: 'streak', target: 7  },
  { id: 'streak_14', icon: '🌙', name: 'Fortnight Fighter', description: 'Reach a 14-day streak',        category: 'streak',    rarity: 'rare',      xpReward: 350, type: 'streak', target: 14 },
  { id: 'streak_30', icon: '🌟', name: 'Monthly Titan',     description: 'Reach a 30-day streak',        category: 'streak',    rarity: 'epic',      xpReward: 800, type: 'streak', target: 30 },
  // Level milestones
  { id: 'level_5',  icon: '⬆️', name: 'Rising Star',       description: 'Reach Level 5',                category: 'milestone', rarity: 'common',    xpReward: 100,  type: 'level', target: 5  },
  { id: 'level_10', icon: '🏅', name: 'D-Rank Ascendant',  description: 'Reach Level 10 (D-Rank)',      category: 'milestone', rarity: 'uncommon',  xpReward: 300,  type: 'level', target: 10 },
  { id: 'level_25', icon: '🥈', name: 'C-Rank Elite',      description: 'Reach Level 25 (C-Rank)',      category: 'milestone', rarity: 'rare',      xpReward: 750,  type: 'level', target: 25 },
  { id: 'level_50', icon: '🥇', name: 'B-Rank Champion',   description: 'Reach Level 50 (B-Rank)',      category: 'milestone', rarity: 'epic',      xpReward: 2000, type: 'level', target: 50 },
  // XP challenges
  { id: 'xp_500',  icon: '✨', name: 'XP Seeker',  description: 'Earn 500 total XP',   category: 'challenge', rarity: 'common',   xpReward: 50,  type: 'totalXp', target: 500   },
  { id: 'xp_2000', icon: '💫', name: 'XP Addict',  description: 'Earn 2000 total XP',  category: 'challenge', rarity: 'uncommon', xpReward: 200, type: 'totalXp', target: 2000  },
  { id: 'xp_5000', icon: '🌠', name: 'XP Legend',  description: 'Earn 5000 total XP',  category: 'challenge', rarity: 'rare',     xpReward: 500, type: 'totalXp', target: 5000  },
];

export function getAchProgress(
  ach: AchDef,
  ps: { level: number; longestStreak: number; totalWorkoutsCompleted: number; totalLifetimeXp: number }
): { current: number; target: number; unlocked: boolean } {
  let current = 0;
  switch (ach.type) {
    case 'workouts': current = ps.totalWorkoutsCompleted; break;
    case 'streak':   current = ps.longestStreak;          break;
    case 'level':    current = ps.level;                  break;
    case 'totalXp':  current = ps.totalLifetimeXp;        break;
  }
  return { current, target: ach.target, unlocked: current >= ach.target };
}
