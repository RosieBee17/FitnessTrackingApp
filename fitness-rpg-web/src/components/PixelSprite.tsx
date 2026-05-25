import type { CSSProperties } from 'react';
import { AvatarStyle, AVATAR_COLORS } from '../types/enums';

interface PixelSpriteProps {
  avatarStyle: AvatarStyle;
  size?: number;
}

/* CSS pixel art sprites built from box-shadow grids.
   Each sprite is 12x16 pixels scaled via --px unit. */

const PIXEL = 4; // px per grid cell

type Color = string;
type Grid = (Color | null)[][];

function makeWarrior(colors: { primary: string; secondary: string; skin: string }): Grid {
  const { primary: P, secondary: S, skin: K } = colors;
  return [
    [null,null,null,K,   K,   K,   K,   null,null,null],
    [null,null,K,   K,   K,   K,   K,   K,   null,null],
    [null,null,K,   K,   K,   K,   K,   K,   null,null],
    [null,null,null,K,   K,   K,   K,   null,null,null],
    [null,P,   P,   P,   P,   P,   P,   P,   P,   null],
    [null,P,   S,   P,   P,   P,   P,   S,   P,   null],
    [null,P,   P,   P,   P,   P,   P,   P,   P,   null],
    [null,P,   P,   P,   P,   P,   P,   P,   P,   null],
    [null,null,P,   P,   null,null,P,   P,   null,null],
    [null,null,P,   P,   null,null,P,   P,   null,null],
    [null,null,S,   S,   null,null,S,   S,   null,null],
    [null,null,S,   S,   null,null,S,   S,   null,null],
  ];
}

function makeRanger(colors: { primary: string; secondary: string; skin: string }): Grid {
  const { primary: P, secondary: S, skin: K } = colors;
  return [
    [null,null,null,S,   S,   S,   S,   null,null,null],
    [null,null,S,   K,   K,   K,   K,   S,   null,null],
    [null,null,null,K,   K,   K,   K,   null,null,null],
    [null,null,null,K,   K,   K,   K,   null,null,null],
    [null,P,   P,   P,   P,   P,   P,   P,   P,   null],
    [P,   P,   S,   P,   P,   P,   P,   S,   P,   P  ],
    [null,P,   P,   P,   P,   P,   P,   P,   P,   null],
    [null,P,   P,   P,   P,   P,   P,   P,   P,   null],
    [null,null,P,   S,   null,null,S,   P,   null,null],
    [null,null,P,   S,   null,null,S,   P,   null,null],
    [null,null,S,   S,   null,null,S,   S,   null,null],
    [null,null,P,   P,   null,null,P,   P,   null,null],
  ];
}

function makeMage(colors: { primary: string; secondary: string; skin: string }): Grid {
  const { primary: P, secondary: S, skin: K } = colors;
  return [
    [null,null,S,   S,   S,   S,   S,   S,   null,null],
    [null,S,   K,   K,   K,   K,   K,   K,   S,   null],
    [null,null,K,   K,   K,   K,   K,   K,   null,null],
    [null,null,null,K,   K,   K,   K,   null,null,null],
    [null,P,   P,   S,   P,   P,   S,   P,   P,   null],
    [null,P,   P,   P,   P,   P,   P,   P,   P,   null],
    [null,null,P,   P,   P,   P,   P,   P,   null,null],
    [null,null,P,   P,   P,   P,   P,   P,   null,null],
    [null,null,P,   P,   null,null,P,   P,   null,null],
    [null,null,P,   P,   null,null,P,   P,   null,null],
    [null,null,S,   P,   null,null,P,   S,   null,null],
    [null,null,S,   null,null,null,null,S,   null,null],
  ];
}

function makeMonk(colors: { primary: string; secondary: string; skin: string }): Grid {
  const { primary: P, secondary: S, skin: K } = colors;
  return [
    [null,null,null,K,   K,   K,   K,   null,null,null],
    [null,null,K,   K,   K,   K,   K,   K,   null,null],
    [null,null,K,   K,   K,   K,   K,   K,   null,null],
    [null,null,null,K,   K,   K,   K,   null,null,null],
    [null,null,P,   P,   P,   P,   P,   P,   null,null],
    [null,P,   P,   S,   P,   P,   S,   P,   P,   null],
    [null,P,   P,   P,   P,   P,   P,   P,   P,   null],
    [null,null,P,   P,   P,   P,   P,   P,   null,null],
    [null,P,   null,P,   null,null,P,   null,P,   null],
    [null,P,   null,P,   null,null,P,   null,P,   null],
    [null,P,   null,S,   null,null,S,   null,P,   null],
    [null,null,null,null,null,null,null,null,null,null],
  ];
}

function renderGrid(grid: Grid, pixelSize: number): CSSProperties {
  const shadows: string[] = [];
  for (let row = 0; row < grid.length; row++) {
    for (let col = 0; col < grid[row].length; col++) {
      const color = grid[row][col];
      if (color) {
        const x = (col + 1) * pixelSize;
        const y = (row + 1) * pixelSize;
        shadows.push(`${x}px ${y}px 0 ${color}`);
      }
    }
  }
  return { boxShadow: shadows.join(', ') };
}

const gridBuilders: Record<AvatarStyle, (c: typeof AVATAR_COLORS[AvatarStyle.Warrior]) => Grid> = {
  [AvatarStyle.Warrior]: makeWarrior,
  [AvatarStyle.Ranger]: makeRanger,
  [AvatarStyle.Mage]: makeMage,
  [AvatarStyle.Monk]: makeMonk,
};

export function PixelSprite({ avatarStyle, size = PIXEL }: PixelSpriteProps) {
  const colors = AVATAR_COLORS[avatarStyle];
  const grid = gridBuilders[avatarStyle](colors);
  const rows = grid.length;
  const cols = grid[0].length;
  const shadowStyle = renderGrid(grid, size);

  return (
    <div
      style={{
        width: `${(cols + 2) * size}px`,
        height: `${(rows + 2) * size}px`,
        position: 'relative',
        imageRendering: 'pixelated',
      }}
    >
      <div
        style={{
          width: `${size}px`,
          height: `${size}px`,
          position: 'absolute',
          top: 0,
          left: 0,
          ...shadowStyle,
        }}
      />
    </div>
  );
}
