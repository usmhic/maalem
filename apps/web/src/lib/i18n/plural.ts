/** The forms of a text that counts something, by CLDR plural category; `other` is the fallback. */
export type Plural = { other: string } & Partial<Record<Intl.LDMLPluralRule, string>>;

/** Marks an entry of a dictionary as plural, so languages may have different categories. */
export const plural = (forms: Plural): Plural => forms;
