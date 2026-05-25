import { useState } from 'react';
import { PixelBox } from './PixelBox';
import { PixelButton } from './PixelButton';
import {
  ACHIEVEMENTS,
  RARITY_COLORS,
  ACH_CATEGORY_LABELS,
  getAchProgress,
  type AchDef,
  type AchCategory,
} from '../data/achievements';
import { useGameStore } from '../store/gameStore';

const ACH_CATEGORIES: AchCategory[] = ['volume', 'streak', 'milestone', 'challenge'];

function Modal({ children, onClose }: { children: React.ReactNode; onClose: () => void }) {
  return (
    <div
      style={{
        position: 'fixed', inset: 0,
        background: 'rgba(0,0,0,0.88)',
        display: 'flex', alignItems: 'center', justifyContent: 'center',
        zIndex: 100, padding: '24px',
      }}
      onClick={(e) => { if (e.target === e.currentTarget) onClose(); }}
    >
      <PixelBox style={{ maxWidth: '480px', width: '100%', maxHeight: '88vh', overflowY: 'auto' }}>
        {children}
      </PixelBox>
    </div>
  );
}

function AchRow({ ach, ps }: {
  ach: AchDef;
  ps: { level: number; longestStreak: number; totalWorkoutsCompleted: number; totalLifetimeXp: number };
}) {
  const { current, target, unlocked } = getAchProgress(ach, ps);
  const pct = Math.min(100, Math.floor((current / target) * 100));
  const rarityColor = RARITY_COLORS[ach.rarity];

  return (
    <div style={{
      background: unlocked ? 'rgba(88, 216, 168, 0.04)' : 'var(--bg)',
      border: `2px solid ${unlocked ? rarityColor : 'var(--border-dark)'}`,
      padding: '10px',
      opacity: unlocked ? 1 : 0.6,
      display: 'flex',
      flexDirection: 'column',
      gap: '6px',
    }}>
      {/* Top row */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
        <span style={{ fontSize: '18px', opacity: unlocked ? 1 : 0.4 }}>{ach.icon}</span>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: '7px', color: unlocked ? 'var(--text)' : 'var(--text-dim)', letterSpacing: '0.5px' }}>
            {ach.name.toUpperCase()}
            {unlocked && <span style={{ color: 'var(--green)', marginLeft: '6px' }}>✓</span>}
          </div>
          <div style={{ fontSize: '6px', color: 'var(--text-dim)', marginTop: '2px', lineHeight: 1.6 }}>
            {ach.description}
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-end', gap: '3px' }}>
          <span style={{
            fontSize: '6px', color: rarityColor,
            border: `1px solid ${rarityColor}50`, padding: '1px 4px',
          }}>
            {ach.rarity.toUpperCase()}
          </span>
          <span style={{ fontSize: '6px', color: 'var(--gold)' }}>+{ach.xpReward} XP</span>
        </div>
      </div>

      {/* Progress bar */}
      <div>
        <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '6px', color: 'var(--text-dim)', marginBottom: '3px' }}>
          <span>PROGRESS</span>
          <span style={{ color: unlocked ? 'var(--green)' : 'var(--text)' }}>
            {Math.min(current, target)}/{target}
          </span>
        </div>
        <div style={{
          height: '6px', background: '#0a1228',
          border: '1px solid var(--border-dark)', overflow: 'hidden',
        }}>
          <div style={{
            width: `${pct}%`, height: '100%',
            background: unlocked ? rarityColor : `${rarityColor}80`,
            boxShadow: unlocked ? `0 0 4px ${rarityColor}` : 'none',
            transition: 'width 0.4s ease',
          }} />
        </div>
      </div>
    </div>
  );
}

export function AchievementsModal({ onClose }: { onClose: () => void }) {
  const playerStats = useGameStore((s) => s.playerStats);
  const [filter, setFilter] = useState<AchCategory | 'all'>('all');

  if (!playerStats) return null;

  const ps = {
    level: playerStats.level,
    longestStreak: playerStats.longestStreak,
    totalWorkoutsCompleted: playerStats.totalWorkoutsCompleted,
    totalLifetimeXp: playerStats.totalLifetimeXp,
  };

  const displayed = filter === 'all' ? ACHIEVEMENTS : ACHIEVEMENTS.filter((a) => a.category === filter);
  const unlockedCount = ACHIEVEMENTS.filter((a) => getAchProgress(a, ps).unlocked).length;

  return (
    <Modal onClose={onClose}>
      {/* Title */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px' }}>
        <div style={{ fontSize: '9px', color: 'var(--gold)', letterSpacing: '2px' }}>
          🏆 ACHIEVEMENTS
        </div>
        <div style={{ fontSize: '7px', color: 'var(--text-dim)' }}>
          <span style={{ color: 'var(--green)' }}>{unlockedCount}</span>/{ACHIEVEMENTS.length}
        </div>
      </div>

      {/* Category tabs */}
      <div style={{ display: 'flex', gap: '4px', flexWrap: 'wrap', marginBottom: '12px' }}>
        <button
          onClick={() => setFilter('all')}
          style={{
            background: filter === 'all' ? 'var(--border-blue)' : 'var(--bg)',
            border: '2px solid var(--border-dark)',
            color: filter === 'all' ? '#fff' : 'var(--text-dim)',
            fontSize: '6px', padding: '4px 8px', cursor: 'pointer', letterSpacing: '1px',
          }}
        >
          ALL
        </button>
        {ACH_CATEGORIES.map((cat) => (
          <button
            key={cat}
            onClick={() => setFilter(cat)}
            style={{
              background: filter === cat ? 'var(--border-blue)' : 'var(--bg)',
              border: '2px solid var(--border-dark)',
              color: filter === cat ? '#fff' : 'var(--text-dim)',
              fontSize: '6px', padding: '4px 8px', cursor: 'pointer', letterSpacing: '1px',
            }}
          >
            {ACH_CATEGORY_LABELS[cat]}
          </button>
        ))}
      </div>

      {/* Achievement list */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
        {displayed.map((ach) => (
          <AchRow key={ach.id} ach={ach} ps={ps} />
        ))}
      </div>

      <div style={{ marginTop: '12px' }}>
        <PixelButton variant="secondary" onClick={onClose} fullWidth>
          CLOSE
        </PixelButton>
      </div>
    </Modal>
  );
}
