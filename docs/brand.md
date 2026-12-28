# Brand

<img src="../brand/logo.svg" alt="Maalem" height="56"> &nbsp;&nbsp; <img src="../brand/logo-ar.svg" alt="معلم" height="56">

A *maalem* (معلم) is a master of a trade: the person you call because they do it properly.
The identity comes from the job, not from technology: the tool in their pocket, the blue of
their work clothes and the yellow of their rule.

## Logo

The mark is a carpenter's folding rule, opened into the M of Maalem. The pins are the
joints; the notches on the outer legs are the graduations.

| File in [`brand/`](../brand) | Use it for |
| --- | --- |
| `logo.svg`, `logo-dark.svg` | The name beside the mark, on light and dark backgrounds |
| `logo-ar.svg`, `logo-ar-dark.svg` | The same in Arabic, with the mark on the right |
| `icon.svg` | The mark on its tile: app icon, favicon, avatar |
| `mark.svg` | The mark alone, on `blue-700` only: the pins and notches are that blue. `make_icons.py` changes them for the night |
| `social.svg` | The picture shown when a page is shared |

- The name is *Maalem* in French, English and Spanish, and *معلم* in Arabic.
- Leave a quarter of the mark's height clear around the logo, and do not show it under 16 px
  high.
- Do not change its colours, turn it, or close the rule.
- The letters in the files are outlines, so they need no font installed.

### On phones

| Where | What |
| --- | --- |
| Android icon | The mark on the brand's blue, cut to the phone's own shape; in one colour for themed icons |
| iPhone and iPad icon | Light, dark (`blue-900`) and tinted |
| While the app starts | The mark on `blue-700`, or `blue-900` at night. The joints of the rule take the same blue |
| In the app | The mark on the blue header, the icon on the sign-in pages and above the tabs of a tablet |

After changing a file, redraw the icons with the command in
[development](development.md#generated-files).

## Colour

The values live in [`apps/web/src/app.css`](../apps/web/src/app.css) and
[`apps/mobile/lib/theme.dart`](../apps/mobile/lib/theme.dart). Keep the two the same.

| Token | Hex | Used for |
| --- | --- | --- |
| `blue-900` | `#16265c` | Hover on main buttons, text on light blue |
| `blue-700` | `#233f94` | The brand colour (*bleu de travail*): main buttons, links, the header of the home page |
| `blue-600` | `#3557bf` | Focus rings, the verified badge |
| `blue-100`, `blue-50` | `#dde5f8`, `#f0f3fc` | Avatars, notices, selected items |
| `rule-400` | `#ffc533` | The accent: the one main action on a blue background, and the rule's edge |
| `ink-900`, `ink-700`, `ink-500` | `#0f172a`, `#334155`, `#526176` | Text |
| `green-700`, `amber-600`, `clay-600` | `#166534`, `#9a5b00`, `#b42318` | Done, waiting, problem. Always with words, never colour alone |

Contrast, for [WCAG 2.2](https://www.w3.org/TR/WCAG22/) AA (4.5:1): white on `blue-700` is
9.5:1, `ink-900` on `rule-400` is 11.3:1, `blue-900` on `blue-100` is 11.3:1. Never write
yellow on white.

The mobile app also has a night version of each. Red and amber are too dark to read there, so problems use
`#ffb4a9`, waiting and stars `rule-400`, and pages, bars and cards `#020617`, `#0f172a` and `#1e293b`.
A test checks the contrast of every pair.

## Type

[IBM Plex Sans](https://github.com/IBM/plex) and IBM Plex Sans Arabic are one family drawn
for both scripts, so *Youssef Plomberie* inside an Arabic sentence looks at home. Both are
self-hosted: the web app through [Fontsource](https://fontsource.org), the mobile app in
`assets/fonts`. The mobile app needs only the Arabic files, which also hold the Latin letters.

On the project website, titles use a louder pair: [Zilla Slab](https://fontsource.org/fonts/zilla-slab), sturdy
like a painted shop sign, and [Changa](https://fontsource.org/fonts/changa) in Arabic, on large areas of
yellow. The apps keep IBM Plex, which stays clear at small sizes.

Headings are bold with slightly tighter letters; Arabic never gets negative letter spacing,
which would break its joins, and has taller lines.

## Icons

Service categories use line icons, never emoji, which look different on every phone:
[Lucide](https://lucide.dev/) on the web (`CategoryIcon.svelte`) and Material icons in the
mobile app (`categoryIcons` in `lib/format.dart`). A new category needs its key in both.
