import type { components } from '#lib/api/schema.ts';
import type { ApiClient } from './api.ts';
import { toCentimes, unwrap } from './api.ts';

type ProfileIn = components['schemas']['ProviderProfileIn'];
type Language = NonNullable<ProfileIn['languages']>[number];
type Mode = NonNullable<ProfileIn['consultation_mode']>;

const LANGUAGES: readonly Language[] = ['ar', 'fr', 'es', 'en', 'zgh'];
const MODES: readonly Mode[] = ['on_site', 'remote', 'both'];

/** Profile fields shared by the onboarding and the profile forms. */
export function profileBody(form: FormData) {
	const text = (name: string) => {
		const value = form.get(name);
		return typeof value === 'string' ? value.trim() : '';
	};
	const integer = (name: string) => Math.max(0, Math.trunc(Number(text(name)) || 0));
	const mode = text('consultation_mode') as Mode;
	return {
		display_name: text('display_name'),
		headline: text('headline'),
		bio: text('bio'),
		categories: form.getAll('categories').map(String),
		districts: form.getAll('districts').map(String),
		years_experience: integer('years_experience'),
		languages: form
			.getAll('languages')
			.map(String)
			.filter((l): l is Language => LANGUAGES.includes(l as Language)),
		accepts_consultations: form.get('accepts_consultations') === 'on',
		consultation_price: toCentimes(text('consultation_price')) ?? 0,
		consultation_mode: MODES.includes(mode) ? mode : 'on_site',
		consultation_duration_minutes: integer('consultation_duration_minutes') || 30
	} satisfies Omit<ProfileIn, 'city'>;
}

/** Categories, cities and the districts of `city` for the profile forms. */
export async function profileOptions(api: ApiClient, city: string) {
	const [categories, cities, districts] = await Promise.all([
		unwrap(api.GET('/api/v1/categories')),
		unwrap(api.GET('/api/v1/cities')),
		unwrap(api.GET('/api/v1/cities/{slug}/districts', { params: { path: { slug: city } } }))
	]);
	return { categories, cities, city, districts, languages: LANGUAGES };
}
