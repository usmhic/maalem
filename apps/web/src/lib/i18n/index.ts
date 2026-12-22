import fr from './fr';
import ar from './ar';
import en from './en';
import es from './es';

export type Lang = 'fr' | 'ar' | 'en' | 'es';
export type Dictionary = typeof fr;

const dictionaries: Record<Lang, Dictionary> = { fr, ar, en, es };

/** Every interface language, each named in itself, in the order the language menu shows them. */
export const LANGUAGES: readonly { code: Lang; name: string }[] = [
	{ code: 'fr', name: 'Français' },
	{ code: 'ar', name: 'العربية' },
	{ code: 'en', name: 'English' },
	{ code: 'es', name: 'Español' }
];

export const isLang = (value: unknown): value is Lang =>
	LANGUAGES.some((language) => language.code === value);

/** Text direction of a language: Arabic is written right to left. */
export const dir = (lang: Lang): 'rtl' | 'ltr' => (lang === 'ar' ? 'rtl' : 'ltr');

export function negotiateLanguage(cookie: string | undefined, acceptLanguage: string | null): Lang {
	if (isLang(cookie)) return cookie;
	const preferred = (acceptLanguage ?? '')
		.split(',')
		.map((part) => part.trim().slice(0, 2).toLowerCase());
	return preferred.find(isLang) ?? 'fr';
}

type Params = Record<string, string | number>;

/** Translator: `t('book.title', { name })`. Unknown keys fall back to French, then to the key. */
export function translator(lang: Lang) {
	const lookup = (dict: unknown, key: string): unknown =>
		key
			.split('.')
			.reduce<unknown>((node, part) => (node as Record<string, unknown> | undefined)?.[part], dict);
	const t = (key: string, params: Params = {}): string => {
		const value = lookup(dictionaries[lang], key) ?? lookup(fr, key);
		if (typeof value !== 'string') return key;
		return value.replace(/\{(\w+)\}/g, (_, name: string) => String(params[name] ?? `{${name}}`));
	};
	return Object.assign(t, { dict: dictionaries[lang], lang });
}

export type Translator = ReturnType<typeof translator>;

/** Message for an API error code, falling back to the API's own detail. */
export function errorMessage(t: Translator, code: string | undefined, detail?: string): string {
	if (!code) return '';
	const message = t(`errors.${code}`);
	return message === `errors.${code}` ? detail || t('errors.generic') : message;
}
