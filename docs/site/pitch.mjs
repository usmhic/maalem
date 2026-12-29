// Maalem's pitch, laid out like the paperwork of a well-run workshop: a yellow rule, a job sheet, a
// measured plan and an invoice that adds up.
import * as theme from './theme.mjs';
import { actions, figures, list, screens, sides, step } from './parts.mjs';

export const pitch = (ctx) => {
  const { site, c, code, t } = ctx;
  const mad = new Intl.NumberFormat(`${code}-MA-u-nu-latn`, { style: 'currency', currency: 'MAD' });
  return `
<section class="bench"><div class="wrap"><div><h1>${c.hero.title}</h1><p class="lead">${c.hero.lead}</p>${actions(ctx)}</div>${theme.hero()}</div><div class="tape" aria-hidden="true"></div></section>

<section class="problem wrap"><h2>${c.problem.title}</h2><p>${c.problem.text}</p></section>

<section class="who graph" id="who"><div class="wrap"><div class="sheet"><h2>${c.cases.title}</h2>
${c.cases.items.map(({ who, title, points }) => `<article><h3>${who}</h3><p>${title}</p>${list(points)}</article>`).join('')}</div></div></section>

<section class="plan" id="how"><div class="wrap"><header class="head"><h2>${c.steps.title}</h2><p>${c.steps.lead}</p></header>
<ol>${c.steps.items.map(([title, text], i) => `<li><div class="plan-text"><h3>${title}</h3><p>${text}</p></div><div class="plan-shot">${step(ctx, i)}</div></li>`).join('')}</ol></div></section>

${sides(ctx)}

${screens(ctx)}

<section class="play" id="demo"><div class="wrap"><div class="play-text"><h2>${c.play.title}</h2><p>${c.play.text}</p></div>${theme.play(ctx)}</div></section>

<section class="model graph" id="model"><div class="wrap"><header><h2>${c.model.title}</h2><p>${c.model.text}</p></header>
<div class="invoice"><dl>${c.model.items.map((label, i) => `<div><dt>${label}</dt><dd><bdi>${mad.format(site.invoice[i])}</bdi></dd></div>`).join('')}</dl><p>${c.model.note}</p></div></div></section>

<section class="wrap market"><h2>${c.market.title}</h2><dl>${figures(ctx)}</dl></section>

<section class="today"><div class="wrap"><h2>${c.today.title}</h2>
<div class="lists">${[c.today.done, c.today.next].map(([title, items]) => `<div><h3>${title}</h3>${list(items)}</div>`).join('')}</div></div></section>

<section class="ask"><div class="wrap"><div><h2>${c.ask.title}</h2><p>${c.ask.text}</p></div><a class="button" href="${site.contact}">${t.contact}</a></div></section>`;
};
