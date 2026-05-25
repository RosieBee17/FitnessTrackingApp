import { useState } from 'react';
import { PixelBox } from './PixelBox';
import { PixelButton } from './PixelButton';
import { STAT_COLORS, STAT_LABELS, PlayerStat } from '../types/enums';
import {
  EXERCISES,
  DIFFICULTY_COLORS,
  CATEGORY_LABELS,
  CATEGORY_ICONS,
  type ExerciseCategory,
  type ExerciseEntry,
} from '../data/exercises';

const CATEGORIES: ExerciseCategory[] = ['strength', 'cardio', 'hiit', 'flexibility', 'mindbody'];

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
      <PixelBox style={{ maxWidth: '520px', width: '100%', maxHeight: '88vh', overflowY: 'auto' }}>
        {children}
      </PixelBox>
    </div>
  );
}

function ExerciseCard({ ex }: { ex: ExerciseEntry }) {
  return (
    <div style={{
      background: 'var(--bg)',
      border: '2px solid var(--border-dark)',
      padding: '10px',
      display: 'flex',
      flexDirection: 'column',
      gap: '6px',
    }}>
      {/* Header row */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
        <span style={{ fontSize: '16px' }}>{ex.icon}</span>
        <span style={{ fontSize: '7px', color: 'var(--text)', flex: 1, letterSpacing: '0.5px' }}>
          {ex.name.toUpperCase()}
        </span>
        <span style={{
          fontSize: '6px',
          color: DIFFICULTY_COLORS[ex.difficulty],
          border: `1px solid ${DIFFICULTY_COLORS[ex.difficulty]}50`,
          padding: '1px 4px',
        }}>
          {ex.difficulty.toUpperCase()}
        </span>
      </div>

      {/* Description */}
      <div style={{ fontSize: '7px', color: 'var(--text-dim)', lineHeight: 1.6 }}>
        {ex.description}
      </div>

      {/* Muscles */}
      <div style={{ display: 'flex', gap: '3px', flexWrap: 'wrap' }}>
        {ex.muscles.map((m) => (
          <span key={m} style={{
            fontSize: '6px', color: 'var(--text-dim)',
            background: '#0a1228', padding: '1px 4px',
          }}>
            {m}
          </span>
        ))}
      </div>

      {/* Stat gains + XP */}
      <div style={{ display: 'flex', gap: '4px', flexWrap: 'wrap', alignItems: 'center' }}>
        {Object.entries(ex.statGains).map(([stat, gain]) => (
          <span key={stat} style={{
            fontSize: '6px',
            color: STAT_COLORS[stat as PlayerStat],
            border: `1px solid ${STAT_COLORS[stat as PlayerStat]}40`,
            padding: '1px 4px',
          }}>
            {STAT_LABELS[stat as PlayerStat]}+{gain}
          </span>
        ))}
        <span style={{ fontSize: '6px', color: 'var(--gold)', marginLeft: 'auto' }}>
          +{ex.baseXp} XP/{ex.sets ? 'set' : 'session'}
        </span>
      </div>

      {/* Sets / reps info */}
      <div style={{ fontSize: '6px', color: 'var(--text-dim)', borderTop: '1px solid var(--border-dark)', paddingTop: '4px' }}>
        {ex.sets ? `${ex.sets} sets · ` : ''}{ex.repsOrTime}
        {ex.equipment !== 'None' && (
          <span style={{ color: '#f8a030', marginLeft: '6px' }}>⚙ {ex.equipment}</span>
        )}
      </div>
    </div>
  );
}

export function ExercisesModal({ onClose }: { onClose: () => void }) {
  const [filter, setFilter] = useState<ExerciseCategory | 'all'>('all');
  const displayed = filter === 'all' ? EXERCISES : EXERCISES.filter((e) => e.category === filter);

  return (
    <Modal onClose={onClose}>
      {/* Title */}
      <div style={{ fontSize: '9px', color: 'var(--gold)', marginBottom: '12px', letterSpacing: '2px' }}>
        📖 EXERCISE LIBRARY
      </div>

      {/* Category filter tabs */}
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
        {CATEGORIES.map((cat) => (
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
            {CATEGORY_ICONS[cat]} {CATEGORY_LABELS[cat]}
          </button>
        ))}
      </div>

      {/* Exercise grid */}
      <div style={{
        display: 'grid',
        gridTemplateColumns: '1fr 1fr',
        gap: '8px',
      }}>
        {displayed.map((ex) => (
          <ExerciseCard key={ex.id} ex={ex} />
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
