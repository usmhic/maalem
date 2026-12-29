// Becoming a professional: only what staff need to review the profile. The rest is set up from the
// dashboard. The city comes first (`?city=`), because the districts offered depend on it.
import { redirect } from '@sveltejs/kit';
import { failWith, formValues, requireUser, unwrap } from '#lib/server/api.ts';
import { profileOptions } from '#lib/server/pro.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const user = requireUser(locals, url);
	if (user.roles.includes('provider')) redirect(303, '/pro');
	const [cities, config] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/cities')),
		unwrap(locals.api.GET('/api/v1/config'))
	]);
	const wanted = url.searchParams.get('city') ?? user.city ?? config.default_city;
	const city = cities.some((c) => c.slug === wanted) ? wanted : config.default_city;
	return profileOptions(locals.api, city);
};

export const actions: Actions = {
	default: async ({ locals, request }) => {
		const form = await request.formData();
		const v = formValues(form);
		const { data, error, response } = await locals.api.POST('/api/v1/pro/profile', {
			body: {
				display_name: v.display_name,
				headline: v.headline,
				bio: '',
				years_experience: 0,
				city: v.city || null,
				categories: form.getAll('categories').map(String),
				districts: form.getAll('districts').map(String),
				languages: [locals.lang],
				accepts_consultations: false,
				consultation_price: 0,
				consultation_mode: 'on_site',
				consultation_duration_minutes: 30
			}
		});
		if (!data) return failWith(response, error, { values: v });
		redirect(303, '/pro');
	}
};
