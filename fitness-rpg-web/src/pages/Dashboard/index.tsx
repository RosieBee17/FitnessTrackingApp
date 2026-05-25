import { useState, useEffect, useRef, type ReactNode } from 'react';
import { PixelBox } from '../../components/PixelBox';
import { PixelButton } from '../../components/PixelButton';
import { PixelSprite } from '../../components/PixelSprite';
import { StatBar, XpBar } from '../../components/StatBar';
import { ExercisesModal } from '../../components/ExercisesModal';
import { AchievementsModal } from '../../components/AchievementsModal';
import {
  FITNESS_GOAL_ICONS,
  FITNESS_GOAL_LABELS,
  PlayerStat,
  Rank,
  RANK_COLORS,
  STAT_COLORS,
} from '../../types/enums';
import { useGameStore } from '../../store/gameStore';
import { effectiveStat } from '../../types/models';

// ─── Workout types ────────────────────────────────────────────────────────────

interface WorkoutType {
  id: string;
  icon: string;
  label: string;
  description: string;
  xp: number;
  gains: Partial<Record<PlayerStat, number>>;
}

const WORKOUT_TYPES: WorkoutType[] = [
  {
    id: 'strength',
    icon: '💪',
    label: 'STRENGTH',
    description: 'Heavy lifting & resistance',
    xp: 90,
    gains: { [PlayerStat.Strength]: 0.4, [PlayerStat.Vitality]: 0.1 },
  },
  {
    id: 'cardio',
    icon: '🏃',
    label: 'CARDIO',
    description: 'Running, cycling, swimming',
    xp: 85,
    gains: { [PlayerStat.Endurance]: 0.4, [PlayerStat.Vitality]: 0.15 },
  },
  {
    id: 'hiit',
    icon: '⚡',
    label: 'HIIT',
    description: 'High-intensity intervals',
    xp: 100,
    gains: { [PlayerStat.Agility]: 0.3, [PlayerStat.Endurance]: 0.2, [PlayerStat.Vitality]: 0.1 },
  },
  {
    id: 'flexibility',
    icon: '🧘',
    label: 'FLEXIBILITY',
    description: 'Yoga, stretching, mobility',
    xp: 70,
    gains: { [PlayerStat.Flexibility]: 0.5, [PlayerStat.Focus]: 0.15 },
  },
  {
    id: 'mindbody',
    icon: '🧠',
    label: 'MIND-BODY',
    description: 'Meditation, breathwork',
    xp: 65,
    gains: { [PlayerStat.Focus]: 0.45, [PlayerStat.Flexibility]: 0.1 },
  },
  {
    id: 'mixed',
    icon: '🔥',
    label: 'MIXED',
    description: 'General fitness session',
    xp: 80,
    gains: {
      [PlayerStat.Strength]: 0.1,
      [PlayerStat.Endurance]: 0.1,
      [PlayerStat.Agility]: 0.1,
      [PlayerStat.Vitality]: 0.15,
    },
  },
];

// ─── Mobile hook ──────────────────────────────────────────────────────────────

function useIsMobile() {
  const [isMobile, setIsMobile] = useState(window.innerWidth < 640);
  useEffect(() => {
    const handler = () => setIsMobile(window.innerWidth < 640);
    window.addEventListener('resize', handler);
    return () => window.removeEventListener('resize', handler);
  }, []);
  return isMobile;
}

// ─── Dashboard ────────────────────────────────────────────────────────────────

export function Dashboard() {
  const { userProfile, playerStats, addXp, recordWorkout, resetProgress, rank, xpProgress } =
    useGameStore();
  const isMobile = useIsMobile();
  const [showReset, setShowReset] = useState(false);
  const [showWorkoutModal, setShowWorkoutModal] = useState(false);
  const [showExercises, setShowExercises] = useState(false);
  const [showAchievements, setShowAchievements] = useState(false);
  const [levelUpData, setLevelUpData] = useState<{ newLevel: number } | null>(null);
  const [notification, setNotification] = useState<string | null>(null);
  const prevLevelRef = useRef(playerStats?.level ?? 1);

  // Detect level-up
  useEffect(() => {
    const current = playerStats?.level ?? 1;
    if (current > prevLevelRef.current) {
      setLevelUpData({ newLevel: current });
    }
    prevLevelRef.current = current;
  }, [playerStats?.level]);

  if (!userProfile || !playerStats) return null;

  const currentRank = rank();
  const xp = xpProgress();
  const statMax = Math.max(10, playerStats.level * 2 + 5);

  function handleSelectWorkout(wt: WorkoutType) {
    setShowWorkoutModal(false);
    recordWorkout();
    addXp(wt.xp, wt.gains);
    showNotif(`${wt.icon} +${wt.xp} XP! ${wt.label} logged!`);
  }

  function showNotif(msg: string) {
    setNotification(msg);
    setTimeout(() => setNotification(null), 3500);
  }

  return (
    <div style={{ minHeight: '100vh', background: 'var(--bg)', padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}>

      {/* Header */}
      <header style={{
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        padding: '8px 0',
        borderBottom: '2px solid var(--border-dark)',
      }}>
        <div style={{ fontSize: '11px', color: 'var(--gold)', letterSpacing: '2px' }}>FITNESS RPG</div>
        <div style={{ display: 'flex', gap: '8px', alignItems: 'center' }}>
          <RankBadge rank={currentRank} />
          <PixelButton variant="secondary" onClick={() => setShowReset(true)} style={{ fontSize: '7px', padding: '6px 10px' }}>
            ⚙
          </PixelButton>
        </div>
      </header>

      {/* Notification toast */}
      {notification && (
        <div style={{
          background: '#1a3a1a',
          border: '2px solid var(--green)',
          padding: '10px 16px',
          fontSize: '9px',
          color: 'var(--green)',
          animation: 'fadeInUp 0.2s ease',
          textAlign: 'center',
          letterSpacing: '1px',
        }}>
          ★ {notification}
        </div>
      )}

      {/* Main grid — single column on mobile, two columns on desktop */}
      <div style={{
        display: 'grid',
        gridTemplateColumns: isMobile ? '1fr' : '200px 1fr',
        gap: '12px',
        flex: 1,
        alignItems: 'start',
      }}>
        {/* Character panel */}
        <PixelBox style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '12px', padding: '16px' }}>
          <div style={{ fontSize: '9px', color: 'var(--text)', textAlign: 'center', letterSpacing: '1px' }}>
            {userProfile.name.toUpperCase()}
          </div>

          <div style={{
            background: '#060d1a',
            border: '2px solid var(--border-dark)',
            padding: '16px',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            width: '100%',
            minHeight: isMobile ? '80px' : '100px',
          }}>
            <PixelSprite avatarStyle={playerStats.avatarStyle} size={isMobile ? 5 : 6} />
          </div>

          <div style={{ width: '100%', fontSize: '8px', display: 'flex', flexDirection: 'column', gap: '6px' }}>
            <InfoRow label="LV" value={String(playerStats.level)} highlight />
            <InfoRow label="GOAL" value={`${FITNESS_GOAL_ICONS[userProfile.fitnessGoal]} ${FITNESS_GOAL_LABELS[userProfile.fitnessGoal]}`} />
            <InfoRow label="STREAK" value={`🔥 ${playerStats.currentStreak}D`} />
            <InfoRow label="WORKOUTS" value={String(playerStats.totalWorkoutsCompleted)} />
          </div>

          <XpBar current={xp.current} required={xp.required} percent={xp.percent} />
        </PixelBox>

        {/* Right column */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
          {/* Stats */}
          <PixelBox>
            <div style={{ fontSize: '8px', color: 'var(--text-dim)', marginBottom: '12px', letterSpacing: '2px' }}>
              STATS
            </div>
            {Object.values(PlayerStat).map((stat) => {
              const val = effectiveStat(playerStats.stats[stat]);
              return <StatBar key={stat} stat={stat} value={val} max={statMax} animate />;
            })}
          </PixelBox>

          {/* Actions */}
          <PixelBox>
            <div style={{ fontSize: '8px', color: 'var(--text-dim)', marginBottom: '12px', letterSpacing: '2px' }}>
              ACTIONS
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '8px' }}>
              <PixelButton variant="gold" onClick={() => setShowWorkoutModal(true)} fullWidth>
                ⚔ LOG WORKOUT
              </PixelButton>
              <PixelButton variant="primary" onClick={() => setShowExercises(true)} fullWidth>
                📖 EXERCISES
              </PixelButton>
              <PixelButton variant="primary" onClick={() => setShowAchievements(true)} fullWidth>
                🏆 ACHIEVEMENTS
              </PixelButton>
              <PixelButton variant="primary" onClick={() => showNotif('Nutrition coming soon!')} fullWidth>
                🍎 NUTRITION
              </PixelButton>
            </div>
          </PixelBox>

          {/* Activity log */}
          <PixelBox>
            <div style={{ fontSize: '8px', color: 'var(--text-dim)', marginBottom: '12px', letterSpacing: '2px' }}>
              ACTIVITY LOG
            </div>
            {playerStats.totalWorkoutsCompleted === 0 ? (
              <div style={{ fontSize: '8px', color: 'var(--text-dark)', textAlign: 'center', padding: '16px 0', lineHeight: 2 }}>
                No workouts yet.{'\n'}Log one to begin your journey!
              </div>
            ) : (
              <div style={{ fontSize: '8px', color: 'var(--text-dim)', display: 'flex', flexDirection: 'column', gap: '8px' }}>
                <LogRow label="Total XP Earned" value={String(playerStats.totalLifetimeXp)} color="var(--blue)" />
                <LogRow label="Best Streak" value={`🔥 ${playerStats.longestStreak} days`} color="var(--red)" />
                <LogRow label="Workouts Done" value={String(playerStats.totalWorkoutsCompleted)} color="var(--green)" />
              </div>
            )}
          </PixelBox>
        </div>
      </div>

      {/* ── Workout type modal ── */}
      {showWorkoutModal && (
        <Modal onClose={() => setShowWorkoutModal(false)}>
          <div style={{ fontSize: '9px', color: 'var(--gold)', marginBottom: '16px', letterSpacing: '2px' }}>
            ⚔ SELECT WORKOUT TYPE
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '8px' }}>
            {WORKOUT_TYPES.map((wt) => (
              <button
                key={wt.id}
                onClick={() => handleSelectWorkout(wt)}
                style={{
                  background: 'var(--bg-panel)',
                  border: '2px solid var(--border-dark)',
                  color: 'var(--text)',
                  cursor: 'pointer',
                  padding: '12px 8px',
                  display: 'flex',
                  flexDirection: 'column',
                  alignItems: 'center',
                  gap: '6px',
                  transition: 'border-color 0.1s',
                }}
                onMouseEnter={(e) => (e.currentTarget.style.borderColor = 'var(--border-blue)')}
                onMouseLeave={(e) => (e.currentTarget.style.borderColor = 'var(--border-dark)')}
              >
                <span style={{ fontSize: '20px' }}>{wt.icon}</span>
                <span style={{ fontSize: '8px' }}>{wt.label}</span>
                <span style={{ fontSize: '7px', color: 'var(--text-dim)', textAlign: 'center', lineHeight: 1.8 }}>
                  {wt.description}
                </span>
                <span style={{ fontSize: '7px', color: 'var(--gold)' }}>+{wt.xp} XP</span>
                <div style={{ display: 'flex', gap: '4px', flexWrap: 'wrap', justifyContent: 'center' }}>
                  {Object.entries(wt.gains).map(([stat, gain]) => (
                    <span key={stat} style={{
                      fontSize: '6px',
                      color: STAT_COLORS[stat as PlayerStat],
                      border: `1px solid ${STAT_COLORS[stat as PlayerStat]}40`,
                      padding: '1px 4px',
                    }}>
                      {stat.slice(0, 3).toUpperCase()}+{gain}
                    </span>
                  ))}
                </div>
              </button>
            ))}
          </div>
          <div style={{ marginTop: '12px' }}>
            <PixelButton variant="secondary" onClick={() => setShowWorkoutModal(false)} fullWidth>
              CANCEL
            </PixelButton>
          </div>
        </Modal>
      )}

      {/* ── Exercise library ── */}
      {showExercises && <ExercisesModal onClose={() => setShowExercises(false)} />}

      {/* ── Achievements ── */}
      {showAchievements && <AchievementsModal onClose={() => setShowAchievements(false)} />}

      {/* ── Level-up modal ── */}
      {levelUpData && (
        <LevelUpModal
          newLevel={levelUpData.newLevel}
          rank={currentRank}
          onClose={() => setLevelUpData(null)}
        />
      )}

      {/* ── Reset confirmation ── */}
      {showReset && (
        <Modal onClose={() => setShowReset(false)}>
          <div style={{ fontSize: '9px', color: 'var(--red)', marginBottom: '16px' }}>⚠ RESET GAME?</div>
          <div style={{ fontSize: '8px', color: 'var(--text-dim)', marginBottom: '24px', lineHeight: 2 }}>
            All progress will be lost.{'\n'}This cannot be undone!
          </div>
          <div style={{ display: 'flex', gap: '12px', justifyContent: 'center' }}>
            <PixelButton variant="secondary" onClick={() => setShowReset(false)}>CANCEL</PixelButton>
            <PixelButton variant="danger" onClick={resetProgress}>RESET</PixelButton>
          </div>
        </Modal>
      )}
    </div>
  );
}

// ─── Level-up overlay ─────────────────────────────────────────────────────────

function LevelUpModal({ newLevel, rank, onClose }: { newLevel: number; rank: Rank; onClose: () => void }) {
  return (
    <div style={{
      position: 'fixed',
      inset: 0,
      background: 'rgba(0,0,20,0.92)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      zIndex: 200,
      padding: '24px',
      animation: 'fadeInUp 0.3s ease',
    }}>
      <div style={{ textAlign: 'center', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '20px' }}>
        {/* Flash ring */}
        <div style={{
          width: '120px',
          height: '120px',
          border: `4px solid ${RANK_COLORS[rank]}`,
          borderRadius: '50%',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          boxShadow: `0 0 40px ${RANK_COLORS[rank]}, 0 0 80px ${RANK_COLORS[rank]}40`,
          animation: 'pulse 1s ease infinite',
        }}>
          <div style={{ fontSize: '32px', color: RANK_COLORS[rank] }}>{newLevel}</div>
        </div>

        <div style={{ fontSize: '14px', color: 'var(--gold)', letterSpacing: '4px', animation: 'pulse 0.8s ease infinite' }}>
          LEVEL UP!
        </div>

        <div style={{ fontSize: '9px', color: 'var(--text-dim)', lineHeight: 2 }}>
          You reached <span style={{ color: 'var(--gold)' }}>Level {newLevel}</span>!{'\n'}
          Keep training to reach <span style={{ color: RANK_COLORS[rank] }}>{rank}-RANK</span>!
        </div>

        {/* Stars */}
        <div style={{ fontSize: '14px', letterSpacing: '8px', color: 'var(--gold)' }}>
          ★ ★ ★
        </div>

        <PixelButton variant="gold" onClick={onClose} style={{ fontSize: '10px', padding: '12px 32px' }}>
          CONTINUE ▶
        </PixelButton>
      </div>
    </div>
  );
}

// ─── Shared helpers ───────────────────────────────────────────────────────────

function Modal({ children, onClose }: { children: ReactNode; onClose: () => void }) {
  return (
    <div
      style={{
        position: 'fixed',
        inset: 0,
        background: 'rgba(0,0,0,0.88)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        zIndex: 100,
        padding: '24px',
      }}
      onClick={(e) => { if (e.target === e.currentTarget) onClose(); }}
    >
      <PixelBox style={{ maxWidth: '480px', width: '100%', maxHeight: '90vh', overflowY: 'auto' }}>
        {children}
      </PixelBox>
    </div>
  );
}

function RankBadge({ rank }: { rank: Rank }) {
  return (
    <div style={{
      border: `2px solid ${RANK_COLORS[rank]}`,
      color: RANK_COLORS[rank],
      fontSize: '9px',
      padding: '4px 10px',
      letterSpacing: '2px',
    }}>
      {rank}-RANK
    </div>
  );
}

function InfoRow({ label, value, highlight }: { label: string; value: string; highlight?: boolean }) {
  return (
    <div style={{ display: 'flex', justifyContent: 'space-between', borderBottom: '1px solid var(--border-dark)', paddingBottom: '4px' }}>
      <span style={{ color: 'var(--text-dim)' }}>{label}</span>
      <span style={{ color: highlight ? 'var(--gold)' : 'var(--text)' }}>{value}</span>
    </div>
  );
}

function LogRow({ label, value, color }: { label: string; value: string; color: string }) {
  return (
    <div style={{ display: 'flex', justifyContent: 'space-between' }}>
      <span>{label}</span>
      <span style={{ color }}>{value}</span>
    </div>
  );
}
