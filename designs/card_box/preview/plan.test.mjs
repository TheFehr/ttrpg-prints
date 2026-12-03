// node plan.test.mjs  -- the planner must agree with plan_splits.py for the five decks.
import assert from 'node:assert/strict';
import { planBox } from './plan.mjs';

const decks = {
  Esha: [{ action: 45, bonus: 4, reaction: 1, special: 2, passive: 21 }, 14, 4],
  Pixie: [{ action: 24, bonus: 1, reaction: 1, special: 0, passive: 2 }, 14, 8],
  Zarkhos: [{ action: 26, bonus: 4, reaction: 4, special: 2, passive: 16 }, 13, 5],
  Illazora: [{ action: 36, bonus: 5, reaction: 3, special: 4, passive: 13 }, 14, 5],
  Sariel: [{ action: 52, bonus: 8, reaction: 5, special: 7, passive: 13 }, 14, 6],
};
for (const [name, [counts, left, right]] of Object.entries(decks)) {
  const p = planBox(counts);
  assert.equal(p.left.k, left, `${name} left`);
  assert.equal(p.right.k, right, `${name} right`);
  assert.ok(p.left.front_spare >= 0 && p.left.back_spare >= 0 && p.right.front_spare >= 0 && p.right.back_spare >= 0, `${name} fits`);
}
console.log('planner agrees with plan_splits.py for all five decks');
