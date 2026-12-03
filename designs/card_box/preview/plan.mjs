// Picks the divider grooves of a player's card box from their card counts.
// Left column: Action in front, Reaction behind. Right: Bonus in front, Other (Special +
// Passive) behind. Each column has 62.1 mm of depth to share between its two compartments.
export const CARD = 0.65;   // mm per sleeved card (estimate, measure ten to check)
export const DIV = 1.2;     // mm per tabbed divider, three per compartment
export const SLACK = 3;     // mm of play per compartment
export const FIRST = 6;     // front compartment depth at groove 0
export const PITCH = 3;     // mm between grooves
export const TOTAL = 62.1;  // front + back depth
export const K_AUTO_MAX = 14; // the automatic choice stops here; the box has grooves up to 16

const need = (n) => n * CARD + 3 * DIV + SLACK;

// front, back: card counts. Returns the groove and what it leaves in each compartment.
export function planColumn(front, back, kMax = K_AUTO_MAX) {
  const nf = need(front), nb = need(back);
  const ideal = nf + ((TOTAL - nf - nb) * nf) / (nf + nb);   // share spare room in proportion
  const k = Math.max(0, Math.min(kMax, Math.round((ideal - FIRST) / PITCH)));
  return columnAt(k, front, back);
}

export function columnAt(k, front, back) {
  const df = FIRST + PITCH * k, db = TOTAL - df;
  return {
    k, front_mm: df, back_mm: db,
    front_spare: Math.floor((df - need(front)) / CARD),   // more cards that would fit
    back_spare: Math.floor((db - need(back)) / CARD),
  };
}

// counts: { action, bonus, reaction, special, passive }
export function planBox(counts) {
  const other = (counts.special || 0) + (counts.passive || 0);
  return {
    left: planColumn(counts.action || 0, counts.reaction || 0),
    right: planColumn(counts.bonus || 0, other),
    other,
  };
}
