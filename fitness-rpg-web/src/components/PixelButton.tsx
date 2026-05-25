import React, { useState } from 'react';

interface PixelButtonProps {
  children: React.ReactNode;
  onClick?: () => void;
  disabled?: boolean;
  variant?: 'primary' | 'secondary' | 'danger' | 'gold';
  fullWidth?: boolean;
  style?: React.CSSProperties;
}

const variantStyles = {
  primary: {
    bg: 'var(--bg-panel)',
    border: 'var(--border-blue)',
    color: 'var(--text)',
    hoverBg: '#1a2a5a',
  },
  secondary: {
    bg: '#0a1228',
    border: 'var(--text-dim)',
    color: 'var(--text-dim)',
    hoverBg: '#111a30',
  },
  danger: {
    bg: '#2a0a0a',
    border: 'var(--red)',
    color: 'var(--red)',
    hoverBg: '#3a0a0a',
  },
  gold: {
    bg: '#1a1400',
    border: 'var(--gold)',
    color: 'var(--gold)',
    hoverBg: '#2a2000',
  },
};

export function PixelButton({
  children,
  onClick,
  disabled,
  variant = 'primary',
  fullWidth,
  style,
}: PixelButtonProps) {
  const [pressed, setPressed] = useState(false);
  const v = variantStyles[variant];

  return (
    <button
      onClick={onClick}
      disabled={disabled}
      onMouseDown={() => setPressed(true)}
      onMouseUp={() => setPressed(false)}
      onMouseLeave={() => setPressed(false)}
      style={{
        fontFamily: 'var(--font)',
        fontSize: '9px',
        background: v.bg,
        color: disabled ? 'var(--text-dark)' : v.color,
        border: `3px solid ${disabled ? 'var(--text-dark)' : v.border}`,
        borderRadius: 0,
        padding: '10px 16px',
        cursor: disabled ? 'not-allowed' : 'pointer',
        width: fullWidth ? '100%' : undefined,
        textAlign: 'center',
        lineHeight: 1.6,
        boxShadow: pressed || disabled
          ? '1px 1px 0 #000014'
          : '3px 3px 0 #000014',
        transform: pressed && !disabled ? 'translate(2px, 2px)' : 'none',
        transition: 'none',
        letterSpacing: '0.5px',
        ...style,
      }}
    >
      {children}
    </button>
  );
}
