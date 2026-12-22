import { describe, expect, it } from 'vitest';
import { localInputToIso, mad } from './format';
import { errorMessage, negotiateLanguage, translator } from './i18n';

describe('format', () => {
	it('formats MAD amounts from centimes', () => {
		expect(mad(25000, 'fr')).toMatch(/250/);
		expect(mad(25050, 'fr')).toMatch(/250,50/);
		expect(mad(null, 'fr')).toBe('—');
		expect(mad(25000, 'en')).toMatch(/250/);
		expect(mad(25050, 'es')).toMatch(/250,50/);
	});

	it('converts Moroccan local time to an ISO string with offset', () => {
		expect(localInputToIso('2026-12-20T10:00')).toMatch(/^2026-12-20T10:00:00[+-]\d{2}:\d{2}$/);
	});
});

describe('i18n', () => {
	it('negotiates the language', () => {
		expect(negotiateLanguage(undefined, 'ar-MA,fr;q=0.8')).toBe('ar');
		expect(negotiateLanguage('fr', 'ar')).toBe('fr');
		expect(negotiateLanguage(undefined, 'en-US')).toBe('en');
		expect(negotiateLanguage(undefined, 'es-ES,es;q=0.9')).toBe('es');
		expect(negotiateLanguage(undefined, 'de-DE')).toBe('fr');
		expect(negotiateLanguage('en', 'ar')).toBe('en');
	});

	it('translates with parameters and falls back', () => {
		const t = translator('ar');
		expect(t('common.reviews', { n: 3 })).toBe('3 تقييم');
		expect(t('does.not.exist')).toBe('does.not.exist');
		expect(errorMessage(t, 'slot_unavailable')).toContain('الموعد');
		expect(errorMessage(t, 'unknown_code', 'Detail')).toBe('Detail');
	});

	it('has the same keys in every language', () => {
		const keys = (obj: object, prefix = ''): string[] =>
			Object.entries(obj).flatMap(([k, v]) =>
				v && typeof v === 'object' && !Array.isArray(v)
					? keys(v as object, `${prefix}${k}.`)
					: [`${prefix}${k}`]
			);
		const french = keys(translator('fr').dict).sort();
		for (const lang of ['ar', 'en', 'es'] as const) {
			expect(keys(translator(lang).dict).sort()).toEqual(french);
		}
	});
});
