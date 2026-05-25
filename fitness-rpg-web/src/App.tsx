import './index.css';
import { useGameStore } from './store/gameStore';
import { CharacterCreation } from './pages/CharacterCreation';
import { Dashboard } from './pages/Dashboard';

export default function App() {
  const isOnboarded = useGameStore((s) => s.isOnboarded);
  return isOnboarded ? <Dashboard /> : <CharacterCreation />;
}
