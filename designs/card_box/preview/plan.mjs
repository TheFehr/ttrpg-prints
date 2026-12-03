// Picks the divider grooves of a player's card box from their card counts.
// Left column: Action in front, Reaction behind. Right: Bonus in front, Other (Special +
// Passive) behind. Each column has 62.1 mm of depth to share between its two compartments.
export const CARD = 0.65;   // default mm per sleeved card (an estimate: stack ten and measure)
export const DIV = 1.2;     // mm per tabbed divider, three per compartment
export const SLACK = 3;     // mm of play per compartment
export const FIRST = 6;     // front compartment depth at groove 0
export const PITCH = 3;     // mm between grooves
export const TOTAL = 62.1;  // front + back depth
export const K_AUTO_MAX = 14; // the automatic choice stops here; the box has grooves up to 16

// opts.card: mm per card as the player has them (sleeved or not, their paper)
const need = (n, card = CARD) => n * card + 3 * DIV + SLACK;

// front, back: card counts. Returns the groove and what it leaves in each compartment.
export function planColumn(front, back, kMax = K_AUTO_MAX, card = CARD) {
  const nf = need(front, card), nb = need(back, card);
  const ideal = nf + ((TOTAL - nf - nb) * nf) / (nf + nb);   // share spare room in proportion
  const k = Math.max(0, Math.min(kMax, Math.round((ideal - FIRST) / PITCH)));
  return columnAt(k, front, back, card);
}

export function columnAt(k, front, back, card = CARD) {
  const df = FIRST + PITCH * k, db = TOTAL - df;
  return {
    k, front_mm: df, back_mm: db,
    front_spare: Math.floor((df - need(front, card)) / card),   // more cards that would fit
    back_spare: Math.floor((db - need(back, card)) / card),
  };
}

// counts: { action, bonus, reaction, special, passive }
export function planBox(counts, opts = {}) {
  const card = opts.card || CARD;
  const other = (counts.special || 0) + (counts.passive || 0);
  return {
    left: planColumn(counts.action || 0, counts.reaction || 0, K_AUTO_MAX, card),
    right: planColumn(counts.bonus || 0, other, K_AUTO_MAX, card),
    other,
  };
}
