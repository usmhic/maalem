import type { Lang } from './i18n';

const TIME_ZONE = 'Africa/Casablanca';
const LOCALES: Record<Lang, string> = { fr: 'fr-MA', ar: 'ar-MA', en: 'en-GB', es: 'es-ES' };
const locale = (lang: Lang) => LOCALES[lang];

/** Amounts are integer centimes of MAD. */
export function mad(centimes: number | null | undefined, lang: Lang): string {
	if (centimes === null || centimes === undefined) return '—';
	return new Intl.NumberFormat(locale(lang), {
		style: 'currency',
		currency: 'MAD',
		minimumFractionDigits: centimes % 100 === 0 ? 0 : 2,
		maximumFractionDigits: 2
	}).format(centimes / 100);
}

/** A share the API gives as a decimal text, such as "2.50", as "2.5%". */
export function percent(value: string | number, lang: Lang): string {
	return new Intl.NumberFormat(locale(lang), {
		style: 'percent',
		maximumFractionDigits: 2
	}).format(Number(value) / 100);
}

export function dateTime(value: string | Date | null | undefined, lang: Lang): string {
	if (!value) return '—';
	return new Intl.DateTimeFormat(locale(lang), {
		timeZone: TIME_ZONE,
		weekday: 'short',
		day: 'numeric',
		month: 'short',
		hour: '2-digit',
		minute: '2-digit'
	}).format(new Date(value));
}

export function date(value: string | Date | null | undefined, lang: Lang): string {
	if (!value) return '—';
	return new Intl.DateTimeFormat(locale(lang), { timeZone: TIME_ZONE, dateStyle: 'medium' }).format(
		new Date(value)
	);
}

export function time(value: string | Date, lang: Lang): string {
	return new Intl.DateTimeFormat(locale(lang), {
		timeZone: TIME_ZONE,
		hour: '2-digit',
		minute: '2-digit'
	}).format(new Date(value));
}

/** A day without a time, such as "2026-12-20", as "20 Dec". No time zone moves it. */
export function day(isoDate: string, lang: Lang): string {
	return new Intl.DateTimeFormat(locale(lang), {
		timeZone: 'UTC',
		day: 'numeric',
		month: 'short'
	}).format(new Date(`${isoDate}T00:00:00Z`));
}

export function dayLabel(isoDate: string, lang: Lang): string {
	return new Intl.DateTimeFormat(locale(lang), {
		timeZone: 'UTC',
		weekday: 'short',
		day: 'numeric',
		month: 'short'
	}).format(new Date(`${isoDate}T00:00:00Z`));
}

/** "2026-12-20T10:00" typed in a datetime-local input (Moroccan time, Africa/Casablanca) -> ISO string with offset. */
export function localInputToIso(value: string): string {
	if (!value) return value;
	const probe = new Date(`${value}:00Z`);
	const parts = new Intl.DateTimeFormat('en-US', {
		timeZone: TIME_ZONE,
		timeZoneName: 'longOffset'
	}).formatToParts(probe);
	const offset = parts.find((p) => p.type === 'timeZoneName')?.value.replace('GMT', '') || '+00:00';
	return `${value}:00${offset === '' ? '+00:00' : offset}`;
}
