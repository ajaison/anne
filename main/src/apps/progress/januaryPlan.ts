export type StudySession = {
  id: string;
  date: string;
  time: string;
  track: string;
  topic: string;
  minutes: number | null;
};

export const firstMonday = '2027-01-11';
export const lastSunday = '2027-01-24';
export const storageKey = 'anne:study-plan:v1';
const installedKey = 'anne:study-plan:jan-2027';

const schedule = [
  ['11', 'React / TypeScript', 'Render an equipment list from typed props. Add a new item and check its location.'],
  ['13', 'Java', 'Methods and scope · parameters, returns and block scope. Write a fee method and test the threshold.'],
  ['15', 'React / TypeScript', 'Use stable equipment IDs as keys. Reorder the list and explain what happens to row state.'],
  ['16', 'Flexible review', 'Rebuild the fee method from memory. Trace argument order, copied values and shared objects.'],
  ['18', 'React / TypeScript', 'Add a controlled search input. Filter the equipment list and show an empty state.'],
  ['20', 'Java', 'Methods and scope · instance calls, overloads and varargs. Predict which fee overload runs.'],
  ['22', 'React / TypeScript', 'Type the selection handler. Keep the selected ID in state and derive the selected equipment.'],
  ['23', 'Flexible review', 'Trace recursion and review missed method calls. Test a recursive total against a loop, including empty input.'],
];

export const januarySessions: StudySession[] = schedule.map(([day, track, topic]) => ({
  id: 'jan-2027-' + day, date: '2027-01-' + day, time: '07:00', track, topic, minutes: null,
}));

export function loadPlan(storage: Pick<Storage, 'getItem'>): StudySession[] {
  const stored: unknown = JSON.parse(storage.getItem(storageKey) ?? '[]');
  if (!Array.isArray(stored) || !stored.every(item => item && typeof item.id === 'string' &&
    /^\d{4}-\d{2}-\d{2}$/.test(item.date) && typeof item.time === 'string' &&
    typeof item.track === 'string' && typeof item.topic === 'string' &&
    (item.minutes === null || (Number.isInteger(item.minutes) && item.minutes > 0)))) {
    throw new Error('Invalid saved plan');
  }
  if (storage.getItem(installedKey)) return stored;
  return [...stored, ...januarySessions.filter(next => !stored.some(item =>
    item.id === next.id || (item.date === next.date && item.time === next.time)))];
}

export function savePlan(storage: Pick<Storage, 'setItem'>, sessions: StudySession[]) {
  storage.setItem(storageKey, JSON.stringify(sessions));
  storage.setItem(installedKey, 'yes');
}
