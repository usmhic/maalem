// Becoming a professional: creates the profile, which staff then review. The city comes
// first (`?city=`), because the districts offered depend on it.
import { redirect } from '@sveltejs/kit';
import { failWith, unwrap } from '#lib/server/api.ts';
import { profileBody, profileOptions } from '#lib/server/pro.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const [cities, config] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/cities')),
		unwrap(locals.api.GET('/api/v1/config'))
	]);
	const wanted = url.searchParams.get('city') ?? locals.user?.city ?? config.default_city;
	const city = cities.some((c) => c.slug === wanted) ? wanted : config.default_city;
	return profileOptions(locals.api, city);
};

export const actions: Actions = {
	default: async ({ locals, request }) => {
		const form = await request.formData();
		const city = form.get('city');
		const { data, error, response } = await locals.api.POST('/api/v1/pro/profile', {
			body: { ...profileBody(form), city: typeof city === 'string' ? city : null }
		});
		if (!data) return failWith(response, error);
		redirect(303, '/pro');
	}
};
