import React from 'react';

interface PixelBoxProps {
  children: React.ReactNode;
  className?: string;
  style?: React.CSSProperties;
  accent?: boolean;
  gold?: boolean;
}

const base: React.CSSProperties = {
  background: 'var(--bg-panel)',
  border: '3px solid var(--border-blue)',
  borderRadius: 0,
  padding: '12px',
  position: 'relative',
  boxShadow: '4px 4px 0 #000014, inset 1px 1px 0 rgba(255,255,255,0.06)',
};

const accentStyle: React.CSSProperties = {
  borderColor: 'var(--gold)',
};

const goldStyle: React.CSSProperties = {
  borderColor: 'var(--gold)',
  background: '#1a1a00',
};

export function PixelBox({ children, className, style, accent, gold }: PixelBoxProps) {
  return (
    <div
      className={className}
      style={{
        ...base,
        ...(accent ? accentStyle : {}),
        ...(gold ? goldStyle : {}),
        ...style,
      }}
    >
      {children}
    </div>
  );
}
