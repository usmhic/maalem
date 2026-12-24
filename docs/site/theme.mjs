// Maalem's own pictures: the folding rule that opens into the M, and a booking slid along it.
const notches = (x) =>
  [28, 34.5, 41]
    .map((y, i) => `M${x - 4.6} ${y}h${i === 1 ? 5 : 3.2}M${x + 4.6} ${y}h-${i === 1 ? 5 : 3.2}`)
    .join('');
const bar = (d, colour) => `<path class="bar ${colour}" d="${d}"/>`;
const pin = (x, y) => `<circle cx="${x}" cy="${y}" r="1.9"/>`;

// Four bars, each hinged on the one before, so turning a joint carries the rest along.
export const hero = () => `<div class="rule" aria-hidden="true"><svg viewBox="6 8 52 48">
${bar('M15.5 47V18.5', 'leg')}<path class="notch" d="${notches(15.5)}"/>
<g class="joint j1">${bar('M15.5 18.5L32 38.5', 'arm')}
<g class="joint j2">${bar('M32 38.5L48.5 18.5', 'arm')}
<g class="joint j3">${bar('M48.5 18.5V47', 'leg')}<path class="notch" d="${notches(48.5)}"/>${pin(48.5, 18.5)}</g>
${pin(32, 38.5)}</g>
${pin(15.5, 18.5)}</g>
</svg></div>`;

export const play = ({ c, escape }) => {
  const { stops, people, slider } = c.play;
  return `<div class="job">
<div class="money">${people.map((name, i) => `<div><span>${name}</span><b data-amount="${i}"></b></div>`).join('')}</div>
<div class="stop" aria-live="polite">${stops.map(([title, text], i) => `<div${i === 2 ? '' : ' hidden'}><h3>${title}</h3><p>${text}</p></div>`).join('')}</div>
<div class="ruler"><input type="range" min="0" max="${stops.length - 1}" value="2" aria-label="${escape(slider)}" data-names="${escape(JSON.stringify(stops.map(([title]) => title)))}">
<div class="marks" aria-hidden="true">${stops.map((_, i) => `<i>${i + 1}</i>`).join('')}</div></div></div>`;
};
