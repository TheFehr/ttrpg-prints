// Picks the divider grooves of a player's card box from their card counts.
// Left column: Action in front, Reaction behind. Right: Bonus in front, Other (Special +
// Passive) behind. Each column has 62.1 mm of depth to share between its two compartments.
export const CARD = 0.65;   // default mm per sleeved card (an estimate: stack ten and measure)
export const DIV = 1.2;     // mm per tabbed divider
export const DIVIDERS = 3;  // tabbed dividers per compartment (default)
export const SLACK = 3;     // mm of play per compartment (default)
export const FIRST = 6;     // front compartment depth at groove 0
export const PITCH = 3;     // mm between grooves
export const TOTAL = 62.1;  // front + back depth
export const K_AUTO_MAX = 16; // the last groove of the box

// o: { card: mm per card as the player has them, dividers: tabbed dividers per compartment, slack: mm of play }
const need = (n, o = {}) => n * (o.card ?? CARD) + (o.dividers ?? DIVIDERS) * DIV + (o.slack ?? SLACK);

// front, back: card counts. Picks the groove that leaves the most room, in cards, in the
// tighter of the two compartments, so neither one runs out first.
export function planColumn(front, back, o = {}, kMax = K_AUTO_MAX) {
  let best = null;
  for (let k = 0; k <= kMax; k++) {
    const col = columnAt(k, front, back, o);
    const room = Math.min(col.front_spare, col.back_spare);
    if (!best || room > best.room) best = { room, col };
  }
  return best.col;
}

export function columnAt(k, front, back, o = {}) {
  const card = o.card ?? CARD;
  const df = FIRST + PITCH * k, db = TOTAL - df;
  return {
    k, front_mm: df, back_mm: db,
    front_spare: Math.floor((df - need(front, o)) / card),   // more cards that would fit
    back_spare: Math.floor((db - need(back, o)) / card),
  };
}

// counts: { action, bonus, reaction, special, passive }
export function planBox(counts, opts = {}) {
  const other = (counts.special || 0) + (counts.passive || 0);
  return {
    left: planColumn(counts.action || 0, counts.reaction || 0, opts),
    right: planColumn(counts.bonus || 0, other, opts),
    other,
  };
}
