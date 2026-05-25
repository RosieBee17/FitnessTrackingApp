import { PlayerStat, STAT_COLORS, STAT_LABELS } from '../types/enums';

interface StatBarProps {
  stat: PlayerStat;
  value: number;
  max?: number;
  showLabel?: boolean;
  animate?: boolean;
}

export function StatBar({ stat, value, max = 100, showLabel = true, animate = false }: StatBarProps) {
  const pct = Math.min(100, Math.floor((value / max) * 100));
  const color = STAT_COLORS[stat];

  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '6px' }}>
      {showLabel && (
        <span style={{
          width: '36px',
          fontSize: '8px',
          color: 'var(--text-dim)',
          flexShrink: 0,
        }}>
          {STAT_LABELS[stat]}
        </span>
      )}
      <div style={{
        flex: 1,
        height: '10px',
        background: '#0a1228',
        border: '1px solid var(--border-dark)',
        position: 'relative',
        overflow: 'hidden',
      }}>
        <div style={{
          width: `${pct}%`,
          height: '100%',
          background: color,
          boxShadow: `0 0 6px ${color}80`,
          transition: animate ? 'width 0.6s ease' : undefined,
        }} />
      </div>
      <span style={{
        width: '28px',
        fontSize: '8px',
        textAlign: 'right',
        color: 'var(--text)',
        flexShrink: 0,
      }}>
        {Math.floor(value)}
      </span>
    </div>
  );
}

interface XpBarProps {
  current: number;
  required: number;
  percent: number;
}

export function XpBar({ current, required, percent }: XpBarProps) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '6px' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '8px', color: 'var(--text-dim)' }}>
        <span style={{ color: 'var(--blue)' }}>EXP</span>
        <span style={{ color: 'var(--text)' }}>{current}<span style={{ color: 'var(--text-dim)' }}>/{required}</span></span>
      </div>
      <div style={{
        height: '10px',
        background: '#0a1228',
        border: '1px solid var(--border-dark)',
        overflow: 'hidden',
      }}>
        <div style={{
          width: `${percent}%`,
          height: '100%',
          background: 'var(--blue)',
          boxShadow: '0 0 8px var(--blue)',
          transition: 'width 0.5s ease',
        }} />
      </div>
    </div>
  );
}
