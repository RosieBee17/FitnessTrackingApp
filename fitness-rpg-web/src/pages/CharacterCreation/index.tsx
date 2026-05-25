import { useState, type ReactNode } from 'react';
import { PixelBox } from '../../components/PixelBox';
import { PixelButton } from '../../components/PixelButton';
import { PixelSprite } from '../../components/PixelSprite';
import {
  ActivityLevel,
  ACTIVITY_LEVEL_DESC,
  ACTIVITY_LEVEL_LABELS,
  AvatarStyle,
  AVATAR_COLORS,
  AVATAR_DESC,
  AVATAR_LABELS,
  AVATAR_BONUS_STAT,
  ExperienceLevel,
  EXP_LEVEL_DESC,
  EXP_LEVEL_LABELS,
  FitnessGoal,
  FITNESS_GOAL_ICONS,
  FITNESS_GOAL_LABELS,
  STAT_LABELS,
} from '../../types/enums';
import { useGameStore } from '../../store/gameStore';
import type { UserProfile } from '../../types/models';

const STEPS = ['intro', 'name', 'avatar', 'goal', 'experience', 'activity', 'done'] as const;
type Step = (typeof STEPS)[number];

function DialogBox({ children }: { children: ReactNode }) {
  return (
    <PixelBox style={{ maxWidth: '520px', width: '100%', margin: '0 auto' }}>
      <div style={{ display: 'flex', alignItems: 'flex-start', gap: '12px' }}>
        <span style={{ fontSize: '12px', lineHeight: 1 }}>▶</span>
        <div style={{ fontSize: '9px', lineHeight: 2, color: 'var(--text)' }}>{children}</div>
      </div>
    </PixelBox>
  );
}

function StepLabel({ current }: { current: number }) {
  const total = STEPS.length - 2;
  const active = current > 0 && current < STEPS.length - 1 ? current : 0;
  if (!active) return null;
  return (
    <div style={{ fontSize: '7px', color: 'var(--text-dim)', textAlign: 'center', marginBottom: '16px' }}>
      STEP {Math.min(active, total)} / {total}
    </div>
  );
}

export function CharacterCreation() {
  const completeOnboarding = useGameStore((s) => s.completeOnboarding);
  const [step, setStep] = useState<Step>('intro');
  const [name, setName] = useState('');
  const [avatar, setAvatar] = useState<AvatarStyle>(AvatarStyle.Warrior);
  const [goal, setGoal] = useState<FitnessGoal>(FitnessGoal.BuildConsistency);
  const [exp, setExp] = useState<ExperienceLevel>(ExperienceLevel.Beginner);
  const [activity, setActivity] = useState<ActivityLevel>(ActivityLevel.Sedentary);
  const [nameError, setNameError] = useState('');

  const stepIndex = STEPS.indexOf(step);
  const next = () => setStep(STEPS[stepIndex + 1]);
  const back = () => setStep(STEPS[stepIndex - 1]);

  function handleNameNext() {
    const trimmed = name.trim();
    if (!trimmed) { setNameError('Name cannot be empty!'); return; }
    if (trimmed.length > 16) { setNameError('Max 16 characters!'); return; }
    setNameError('');
    next();
  }

  function handleFinish() {
    const id = `user_${Date.now()}`;
    const profile: UserProfile = {
      id,
      name: name.trim(),
      fitnessGoal: goal,
      experienceLevel: exp,
      activityLevel: activity,
      dateCreated: new Date().toISOString(),
    };
    completeOnboarding(profile, avatar);
  }

  return (
    <div style={{
      minHeight: '100vh',
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      justifyContent: 'flex-start',
      paddingTop: 'clamp(40px, 12vh, 120px)',
      paddingBottom: '40px',
      paddingLeft: '16px',
      paddingRight: '16px',
      background: 'var(--bg)',
      gap: '24px',
      animation: 'fadeInUp 0.3s ease',
    }}>
      <StepLabel current={stepIndex} />

      {step === 'intro' && <IntroScreen onStart={next} />}
      {step === 'name' && (
        <NameScreen
          name={name}
          error={nameError}
          onChange={setName}
          onNext={handleNameNext}
          onBack={back}
        />
      )}
      {step === 'avatar' && (
        <AvatarScreen value={avatar} onChange={setAvatar} onNext={next} onBack={back} />
      )}
      {step === 'goal' && (
        <GoalScreen value={goal} onChange={setGoal} onNext={next} onBack={back} />
      )}
      {step === 'experience' && (
        <ExpScreen value={exp} onChange={setExp} onNext={next} onBack={back} />
      )}
      {step === 'activity' && (
        <ActivityScreen value={activity} onChange={setActivity} onNext={next} onBack={back} />
      )}
      {step === 'done' && (
        <DoneScreen
          name={name.trim()}
          avatar={avatar}
          goal={goal}
          exp={exp}
          activity={activity}
          onConfirm={handleFinish}
          onBack={back}
        />
      )}
    </div>
  );
}

/* ── Individual step screens ────────────────────────────────────────────── */

function IntroScreen({ onStart }: { onStart: () => void }) {
  return (
    <div style={{ textAlign: 'center', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '32px' }}>
      <div>
        <div style={{ fontSize: '22px', color: 'var(--gold)', letterSpacing: '4px', marginBottom: '8px' }}>
          FITNESS
        </div>
        <div style={{ fontSize: '22px', color: 'var(--text)', letterSpacing: '4px' }}>
          RPG
        </div>
      </div>

      <div style={{
        display: 'flex',
        gap: '24px',
        justifyContent: 'center',
        padding: '16px',
        filter: 'drop-shadow(0 0 12px var(--blue))',
      }}>
        {Object.values(AvatarStyle).map((s) => (
          <PixelSprite key={s} avatarStyle={s} size={5} />
        ))}
      </div>

      <DialogBox>
        Welcome, Trainer!{'\n'}
        A new adventure awaits.{'\n'}
        Will you rise to become{'\n'}
        an S-Rank fitness hero?
      </DialogBox>

      <PixelButton variant="gold" onClick={onStart} style={{ fontSize: '10px', padding: '12px 24px' }}>
        ▶ PRESS START
      </PixelButton>
    </div>
  );
}

function NameScreen({
  name, error, onChange, onNext, onBack,
}: {
  name: string;
  error: string;
  onChange: (v: string) => void;
  onNext: () => void;
  onBack: () => void;
}) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px', width: '100%', maxWidth: '520px' }}>
      <DialogBox>What is your name, Trainer?</DialogBox>
      <PixelBox>
        <input
          value={name}
          onChange={(e) => onChange(e.target.value)}
          onKeyDown={(e) => e.key === 'Enter' && onNext()}
          maxLength={16}
          placeholder="ENTER NAME..."
          autoFocus
          style={{
            width: '100%',
            background: '#0a1228',
            border: '2px solid var(--border-blue)',
            color: 'var(--text)',
            fontSize: '11px',
            padding: '10px 12px',
            outline: 'none',
            borderRadius: 0,
            letterSpacing: '2px',
            textTransform: 'uppercase',
          }}
        />
        {error && (
          <div style={{ fontSize: '8px', color: 'var(--red)', marginTop: '8px' }}>✗ {error}</div>
        )}
        <div style={{ fontSize: '7px', color: 'var(--text-dim)', marginTop: '8px' }}>
          {name.length}/16 CHARACTERS
        </div>
      </PixelBox>
      <NavButtons onBack={onBack} onNext={onNext} nextLabel="CONFIRM ▶" />
    </div>
  );
}

function AvatarScreen({
  value, onChange, onNext, onBack,
}: {
  value: AvatarStyle;
  onChange: (v: AvatarStyle) => void;
  onNext: () => void;
  onBack: () => void;
}) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px', width: '100%', maxWidth: '560px' }}>
      <DialogBox>Choose your class, Trainer!</DialogBox>
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px' }}>
        {Object.values(AvatarStyle).map((s) => {
          const selected = value === s;
          const bonusStat = AVATAR_BONUS_STAT[s];
          return (
            <button
              key={s}
              onClick={() => onChange(s)}
              style={{
                background: selected ? '#1a2a5a' : 'var(--bg-panel)',
                border: `3px solid ${selected ? 'var(--gold)' : 'var(--border-dark)'}`,
                color: 'var(--text)',
                cursor: 'pointer',
                padding: '16px',
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                gap: '10px',
                boxShadow: selected ? '0 0 0 1px var(--gold)' : '3px 3px 0 #000014',
                transition: 'border-color 0.1s',
              }}
            >
              <PixelSprite avatarStyle={s} size={5} />
              <div style={{ fontSize: '9px', color: selected ? 'var(--gold)' : 'var(--text)' }}>
                {AVATAR_LABELS[s]}
              </div>
              <div style={{ fontSize: '7px', color: 'var(--text-dim)', textAlign: 'center', lineHeight: 1.8 }}>
                {AVATAR_DESC[s]}
              </div>
              <div style={{ fontSize: '7px', color: AVATAR_COLORS[s].primary }}>
                ★ BONUS: {STAT_LABELS[bonusStat]}
              </div>
            </button>
          );
        })}
      </div>
      <NavButtons onBack={onBack} onNext={onNext} />
    </div>
  );
}

function GoalScreen({
  value, onChange, onNext, onBack,
}: {
  value: FitnessGoal;
  onChange: (v: FitnessGoal) => void;
  onNext: () => void;
  onBack: () => void;
}) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px', width: '100%', maxWidth: '520px' }}>
      <DialogBox>What is your primary quest?</DialogBox>
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '8px' }}>
        {Object.values(FitnessGoal).map((g) => (
          <OptionButton
            key={g}
            selected={value === g}
            onClick={() => onChange(g)}
            icon={FITNESS_GOAL_ICONS[g]}
            label={FITNESS_GOAL_LABELS[g]}
          />
        ))}
      </div>
      <NavButtons onBack={onBack} onNext={onNext} />
    </div>
  );
}

function ExpScreen({
  value, onChange, onNext, onBack,
}: {
  value: ExperienceLevel;
  onChange: (v: ExperienceLevel) => void;
  onNext: () => void;
  onBack: () => void;
}) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px', width: '100%', maxWidth: '520px' }}>
      <DialogBox>What is your current power level?</DialogBox>
      <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
        {Object.values(ExperienceLevel).map((e) => (
          <button
            key={e}
            onClick={() => onChange(e)}
            style={{
              background: value === e ? '#1a2a5a' : 'var(--bg-panel)',
              border: `3px solid ${value === e ? 'var(--border-blue)' : 'var(--border-dark)'}`,
              color: 'var(--text)',
              cursor: 'pointer',
              padding: '12px 16px',
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              boxShadow: value === e ? 'none' : '2px 2px 0 #000014',
            }}
          >
            <span style={{ fontSize: '9px' }}>{EXP_LEVEL_LABELS[e]}</span>
            <span style={{ fontSize: '7px', color: 'var(--text-dim)' }}>{EXP_LEVEL_DESC[e]}</span>
          </button>
        ))}
      </div>
      <NavButtons onBack={onBack} onNext={onNext} />
    </div>
  );
}

function ActivityScreen({
  value, onChange, onNext, onBack,
}: {
  value: ActivityLevel;
  onChange: (v: ActivityLevel) => void;
  onNext: () => void;
  onBack: () => void;
}) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px', width: '100%', maxWidth: '520px' }}>
      <DialogBox>How active is your daily life?</DialogBox>
      <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
        {Object.values(ActivityLevel).map((a) => (
          <button
            key={a}
            onClick={() => onChange(a)}
            style={{
              background: value === a ? '#1a2a5a' : 'var(--bg-panel)',
              border: `3px solid ${value === a ? 'var(--border-blue)' : 'var(--border-dark)'}`,
              color: 'var(--text)',
              cursor: 'pointer',
              padding: '12px 16px',
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              boxShadow: value === a ? 'none' : '2px 2px 0 #000014',
            }}
          >
            <span style={{ fontSize: '9px' }}>{ACTIVITY_LEVEL_LABELS[a]}</span>
            <span style={{ fontSize: '7px', color: 'var(--text-dim)' }}>{ACTIVITY_LEVEL_DESC[a]}</span>
          </button>
        ))}
      </div>
      <NavButtons onBack={onBack} onNext={onNext} />
    </div>
  );
}

function DoneScreen({
  name, avatar, goal, exp, activity, onConfirm, onBack,
}: {
  name: string;
  avatar: AvatarStyle;
  goal: FitnessGoal;
  exp: ExperienceLevel;
  activity: ActivityLevel;
  onConfirm: () => void;
  onBack: () => void;
}) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px', width: '100%', maxWidth: '520px' }}>
      <DialogBox>
        {name.toUpperCase()}, your journey begins!{'\n'}
        The path to S-Rank awaits.
      </DialogBox>

      <PixelBox style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
        <div style={{ display: 'flex', justifyContent: 'center', marginBottom: '8px' }}>
          <PixelSprite avatarStyle={avatar} size={6} />
        </div>
        <SummaryRow label="CLASS" value={AVATAR_LABELS[avatar]} />
        <SummaryRow label="GOAL" value={`${FITNESS_GOAL_ICONS[goal]} ${FITNESS_GOAL_LABELS[goal]}`} />
        <SummaryRow label="EXP" value={EXP_LEVEL_LABELS[exp]} />
        <SummaryRow label="ACTIVITY" value={ACTIVITY_LEVEL_LABELS[activity]} />
        <div style={{ borderTop: '1px solid var(--border-dark)', paddingTop: '12px', textAlign: 'center' }}>
          <div style={{ fontSize: '7px', color: 'var(--text-dim)' }}>STARTING RANK</div>
          <div style={{ fontSize: '16px', color: '#9e9e9e', marginTop: '4px' }}>E</div>
        </div>
      </PixelBox>

      <NavButtons onBack={onBack} onNext={onConfirm} nextLabel="BEGIN ADVENTURE ▶" nextVariant="gold" />
    </div>
  );
}

/* ── Shared sub-components ───────────────────────────────────────────────── */

function SummaryRow({ label, value }: { label: string; value: string }) {
  return (
    <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '8px', padding: '4px 0', borderBottom: '1px solid var(--border-dark)' }}>
      <span style={{ color: 'var(--text-dim)' }}>{label}</span>
      <span style={{ color: 'var(--text)' }}>{value}</span>
    </div>
  );
}

function OptionButton({
  selected, onClick, icon, label,
}: {
  selected: boolean;
  onClick: () => void;
  icon: string;
  label: string;
}) {
  return (
    <button
      onClick={onClick}
      style={{
        background: selected ? '#1a2a5a' : 'var(--bg-panel)',
        border: `3px solid ${selected ? 'var(--border-blue)' : 'var(--border-dark)'}`,
        color: selected ? 'var(--text)' : 'var(--text-dim)',
        cursor: 'pointer',
        padding: '12px 8px',
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: '6px',
        boxShadow: selected ? 'none' : '2px 2px 0 #000014',
      }}
    >
      <span style={{ fontSize: '18px' }}>{icon}</span>
      <span style={{ fontSize: '8px' }}>{label}</span>
    </button>
  );
}

function NavButtons({
  onBack, onNext, nextLabel = 'NEXT ▶', nextVariant = 'primary',
}: {
  onBack: () => void;
  onNext: () => void;
  nextLabel?: string;
  nextVariant?: 'primary' | 'gold';
}) {
  return (
    <div style={{ display: 'flex', gap: '12px', justifyContent: 'space-between' }}>
      <PixelButton variant="secondary" onClick={onBack}>◀ BACK</PixelButton>
      <PixelButton variant={nextVariant} onClick={onNext}>{nextLabel}</PixelButton>
    </div>
  );
}
