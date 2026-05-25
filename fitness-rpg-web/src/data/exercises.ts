import { PlayerStat } from '../types/enums';

export type ExerciseCategory = 'strength' | 'cardio' | 'hiit' | 'flexibility' | 'mindbody';
export type ExerciseDifficulty = 'beginner' | 'novice' | 'intermediate' | 'advanced';

export interface ExerciseEntry {
  id: string;
  icon: string;
  name: string;
  description: string;
  category: ExerciseCategory;
  difficulty: ExerciseDifficulty;
  muscles: string[];
  equipment: string;
  statGains: Partial<Record<PlayerStat, number>>;
  baseXp: number;
  sets?: number;
  repsOrTime: string;
}

export const DIFFICULTY_COLORS: Record<ExerciseDifficulty, string> = {
  beginner: '#78c850',
  novice: '#f8d030',
  intermediate: '#f8a030',
  advanced: '#f85050',
};

export const CATEGORY_LABELS: Record<ExerciseCategory, string> = {
  strength: 'STR',
  cardio: 'CARDIO',
  hiit: 'HIIT',
  flexibility: 'FLEX',
  mindbody: 'MIND',
};

export const CATEGORY_ICONS: Record<ExerciseCategory, string> = {
  strength: '💪',
  cardio: '🏃',
  hiit: '⚡',
  flexibility: '🧘',
  mindbody: '🧠',
};

export const EXERCISES: ExerciseEntry[] = [
  // STRENGTH
  {
    id: 'pushup', icon: '💪', name: 'Push-Up',
    description: 'Classic bodyweight chest press',
    category: 'strength', difficulty: 'beginner',
    muscles: ['Chest', 'Triceps', 'Shoulders'], equipment: 'None',
    statGains: { [PlayerStat.Strength]: 0.4, [PlayerStat.Vitality]: 0.1 },
    baseXp: 12, sets: 3, repsOrTime: '10-15 reps',
  },
  {
    id: 'squat', icon: '🦵', name: 'Bodyweight Squat',
    description: 'Fundamental lower body movement',
    category: 'strength', difficulty: 'beginner',
    muscles: ['Quads', 'Glutes', 'Hamstrings'], equipment: 'None',
    statGains: { [PlayerStat.Strength]: 0.4, [PlayerStat.Agility]: 0.1 },
    baseXp: 12, sets: 3, repsOrTime: '12-20 reps',
  },
  {
    id: 'plank', icon: '🧱', name: 'Plank Hold',
    description: 'Core stability isometric hold',
    category: 'strength', difficulty: 'beginner',
    muscles: ['Core', 'Shoulders', 'Glutes'], equipment: 'None',
    statGains: { [PlayerStat.Strength]: 0.2, [PlayerStat.Vitality]: 0.3 },
    baseXp: 10, sets: 3, repsOrTime: '30-60 sec',
  },
  {
    id: 'pullup', icon: '🏋️', name: 'Pull-Up',
    description: 'Upper body pulling compound',
    category: 'strength', difficulty: 'advanced',
    muscles: ['Lats', 'Biceps', 'Core'], equipment: 'Pull-up bar',
    statGains: { [PlayerStat.Strength]: 0.5, [PlayerStat.Agility]: 0.1 },
    baseXp: 18, sets: 3, repsOrTime: '5-10 reps',
  },
  {
    id: 'lunge', icon: '🚶', name: 'Walking Lunge',
    description: 'Single-leg lower body strengthener',
    category: 'strength', difficulty: 'novice',
    muscles: ['Quads', 'Glutes', 'Calves'], equipment: 'None',
    statGains: { [PlayerStat.Strength]: 0.3, [PlayerStat.Agility]: 0.15, [PlayerStat.Flexibility]: 0.1 },
    baseXp: 12, sets: 3, repsOrTime: '10 each leg',
  },
  // CARDIO
  {
    id: 'jog', icon: '🏃', name: 'Jogging',
    description: 'Steady-state aerobic running',
    category: 'cardio', difficulty: 'beginner',
    muscles: ['Legs', 'Core', 'Glutes'], equipment: 'None',
    statGains: { [PlayerStat.Endurance]: 0.5, [PlayerStat.Vitality]: 0.15 },
    baseXp: 20, repsOrTime: '20-30 min',
  },
  {
    id: 'jumpingjacks', icon: '⭐', name: 'Jumping Jacks',
    description: 'Full-body cardio warm-up',
    category: 'cardio', difficulty: 'beginner',
    muscles: ['Full Body'], equipment: 'None',
    statGains: { [PlayerStat.Endurance]: 0.3, [PlayerStat.Agility]: 0.2 },
    baseXp: 8, sets: 3, repsOrTime: '30-50 reps',
  },
  {
    id: 'cycling', icon: '🚴', name: 'Cycling',
    description: 'Low-impact cardiovascular training',
    category: 'cardio', difficulty: 'novice',
    muscles: ['Quads', 'Hamstrings', 'Calves'], equipment: 'Bike',
    statGains: { [PlayerStat.Endurance]: 0.5, [PlayerStat.Agility]: 0.1 },
    baseXp: 18, repsOrTime: '30-45 min',
  },
  {
    id: 'jumprope', icon: '🪢', name: 'Jump Rope',
    description: 'High-intensity skipping cardio',
    category: 'cardio', difficulty: 'novice',
    muscles: ['Calves', 'Shoulders', 'Core'], equipment: 'Jump rope',
    statGains: { [PlayerStat.Endurance]: 0.3, [PlayerStat.Agility]: 0.3 },
    baseXp: 14, sets: 5, repsOrTime: '1 min on/off',
  },
  // HIIT
  {
    id: 'burpee', icon: '⚡', name: 'Burpee',
    description: 'Full-body explosive power builder',
    category: 'hiit', difficulty: 'intermediate',
    muscles: ['Full Body'], equipment: 'None',
    statGains: { [PlayerStat.Agility]: 0.4, [PlayerStat.Endurance]: 0.3, [PlayerStat.Vitality]: 0.1 },
    baseXp: 18, sets: 4, repsOrTime: '10 reps',
  },
  {
    id: 'mountainclimber', icon: '🏔️', name: 'Mountain Climbers',
    description: 'Core-cardio combo exercise',
    category: 'hiit', difficulty: 'novice',
    muscles: ['Core', 'Shoulders', 'Hip Flexors'], equipment: 'None',
    statGains: { [PlayerStat.Agility]: 0.3, [PlayerStat.Endurance]: 0.2 },
    baseXp: 12, sets: 3, repsOrTime: '30 sec',
  },
  {
    id: 'boxjump', icon: '📦', name: 'Box Jump',
    description: 'Explosive plyometric lower body',
    category: 'hiit', difficulty: 'intermediate',
    muscles: ['Quads', 'Glutes', 'Calves'], equipment: 'Plyometric box',
    statGains: { [PlayerStat.Agility]: 0.5, [PlayerStat.Strength]: 0.2 },
    baseXp: 16, sets: 4, repsOrTime: '8 reps',
  },
  {
    id: 'highknees', icon: '🤸', name: 'High Knees',
    description: 'Fast-paced cardio drill',
    category: 'hiit', difficulty: 'beginner',
    muscles: ['Hip Flexors', 'Quads', 'Core'], equipment: 'None',
    statGains: { [PlayerStat.Agility]: 0.35, [PlayerStat.Endurance]: 0.2 },
    baseXp: 10, sets: 3, repsOrTime: '30 sec',
  },
  // FLEXIBILITY
  {
    id: 'hipflexor', icon: '🧎', name: 'Hip Flexor Stretch',
    description: 'Deep stretch for tight hips',
    category: 'flexibility', difficulty: 'beginner',
    muscles: ['Hip Flexors', 'Quads'], equipment: 'None',
    statGains: { [PlayerStat.Flexibility]: 0.5, [PlayerStat.Focus]: 0.1 },
    baseXp: 8, sets: 2, repsOrTime: '45 sec/side',
  },
  {
    id: 'spinaltwist', icon: '🌀', name: 'Seated Spinal Twist',
    description: 'Yoga pose for thoracic mobility',
    category: 'flexibility', difficulty: 'beginner',
    muscles: ['Spine', 'Obliques', 'Glutes'], equipment: 'Yoga mat',
    statGains: { [PlayerStat.Flexibility]: 0.5, [PlayerStat.Focus]: 0.1 },
    baseXp: 8, sets: 2, repsOrTime: '30 sec/side',
  },
  {
    id: 'worldsgreatest', icon: '🌍', name: "World's Greatest",
    description: 'Full-body mobility flow',
    category: 'flexibility', difficulty: 'novice',
    muscles: ['Full Body'], equipment: 'None',
    statGains: { [PlayerStat.Flexibility]: 0.4, [PlayerStat.Agility]: 0.15, [PlayerStat.Focus]: 0.1 },
    baseXp: 10, sets: 2, repsOrTime: '5 reps/side',
  },
  // MIND-BODY
  {
    id: 'sunsal', icon: '☀️', name: 'Sun Salutation',
    description: 'Yoga flow for body-mind harmony',
    category: 'mindbody', difficulty: 'novice',
    muscles: ['Full Body'], equipment: 'Yoga mat',
    statGains: { [PlayerStat.Focus]: 0.4, [PlayerStat.Flexibility]: 0.3, [PlayerStat.Vitality]: 0.1 },
    baseXp: 12, repsOrTime: '5 rounds',
  },
  {
    id: 'boxbreath', icon: '💨', name: 'Box Breathing',
    description: '4-4-4-4 breath for focus',
    category: 'mindbody', difficulty: 'beginner',
    muscles: ['Diaphragm', 'Mind'], equipment: 'None',
    statGains: { [PlayerStat.Focus]: 0.6, [PlayerStat.Vitality]: 0.1 },
    baseXp: 8, repsOrTime: '5-10 min',
  },
  {
    id: 'bodyscan', icon: '🧘', name: 'Body Scan Meditation',
    description: 'Mindfulness for recovery',
    category: 'mindbody', difficulty: 'beginner',
    muscles: ['Mind'], equipment: 'None',
    statGains: { [PlayerStat.Focus]: 0.5, [PlayerStat.Vitality]: 0.15 },
    baseXp: 10, repsOrTime: '10-15 min',
  },
];
