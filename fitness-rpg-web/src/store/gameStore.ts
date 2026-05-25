import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { PlayerStat, Rank } from '../types/enums';
import type { PlayerStats, UserProfile } from '../types/models';
import { createDefaultStats, rankForLevel, xpForLevel } from '../types/models';
import { AvatarStyle } from '../types/enums';

interface GameStore {
  userProfile: UserProfile | null;
  playerStats: PlayerStats | null;
  isOnboarded: boolean;

  completeOnboarding: (profile: UserProfile, avatarStyle: AvatarStyle) => void;
  addXp: (amount: number, statGains?: Partial<Record<PlayerStat, number>>) => void;
  recordWorkout: () => void;
  resetProgress: () => void;
  rank: () => Rank;
  xpProgress: () => { current: number; required: number; percent: number };
}

export const useGameStore = create<GameStore>()(
  persist(
    (set, get) => ({
      userProfile: null,
      playerStats: null,
      isOnboarded: false,

      completeOnboarding(profile, avatarStyle) {
        const stats = createDefaultStats(profile.id, avatarStyle);
        set({ userProfile: profile, playerStats: stats, isOnboarded: true });
      },

      addXp(amount, statGains = {}) {
        set((state) => {
          if (!state.playerStats) return state;
          const ps = state.playerStats;
          let newXp = ps.currentXp + amount;
          let newLevel = ps.level;
          let newTotalXp = ps.totalLifetimeXp + amount;

          while (newXp >= xpForLevel(newLevel)) {
            newXp -= xpForLevel(newLevel);
            newLevel += 1;
          }

          const newStats = { ...ps.stats };
          for (const [stat, gain] of Object.entries(statGains) as [PlayerStat, number][]) {
            if (newStats[stat]) {
              newStats[stat] = {
                ...newStats[stat],
                baseValue: newStats[stat].baseValue + gain,
                totalXp: newStats[stat].totalXp + Math.floor(gain * 100),
              };
            }
          }

          return {
            playerStats: {
              ...ps,
              level: newLevel,
              currentXp: newXp,
              totalLifetimeXp: newTotalXp,
              stats: newStats,
              lastUpdated: new Date().toISOString(),
            },
          };
        });
      },

      recordWorkout() {
        set((state) => {
          if (!state.playerStats) return state;
          const ps = state.playerStats;
          const today = new Date().toDateString();
          const lastDate = ps.lastWorkoutDate
            ? new Date(ps.lastWorkoutDate).toDateString()
            : null;

          let newStreak = ps.currentStreak;
          if (lastDate !== today) {
            const yesterday = new Date();
            yesterday.setDate(yesterday.getDate() - 1);
            const wasYesterday = lastDate === yesterday.toDateString();
            newStreak = wasYesterday ? ps.currentStreak + 1 : 1;
          }

          return {
            playerStats: {
              ...ps,
              currentStreak: newStreak,
              longestStreak: Math.max(ps.longestStreak, newStreak),
              totalWorkoutsCompleted: ps.totalWorkoutsCompleted + 1,
              lastWorkoutDate: new Date().toISOString(),
              lastUpdated: new Date().toISOString(),
            },
          };
        });
      },

      resetProgress() {
        set({ userProfile: null, playerStats: null, isOnboarded: false });
      },

      rank() {
        const ps = get().playerStats;
        return rankForLevel(ps?.level ?? 1);
      },

      xpProgress() {
        const ps = get().playerStats;
        if (!ps) return { current: 0, required: 100, percent: 0 };
        const required = xpForLevel(ps.level);
        return {
          current: ps.currentXp,
          required,
          percent: Math.min(100, Math.floor((ps.currentXp / required) * 100)),
        };
      },
    }),
    { name: 'fitness-rpg-v1' }
  )
);
