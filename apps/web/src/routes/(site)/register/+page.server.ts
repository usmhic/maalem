// Sign-up page. People say whether they look for a professional or are one, and continue there.
import { redirect } from '@sveltejs/kit';
import { failWith, formValues, unwrap } from '#lib/server/api.ts';
import { storeTokens } from '#lib/server/session.ts';
import { landingPath, nextPath } from '#lib/home.ts';
import type { Actions, PageServerLoad } from './$types';

const ONBOARDING = '/pro/onboarding';

export const load: PageServerLoad = async ({ locals, url }) => {
	if (locals.user) redirect(303, landingPath(url, locals.user));
	const [cities, config] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/cities')),
		unwrap(locals.api.GET('/api/v1/config'))
	]);
	return {
		next: nextPath(url),
		role: nextPath(url)?.startsWith(ONBOARDING) ? 'provider' : 'customer',
		cities,
		city: config.default_city
	};
};

export const actions: Actions = {
	default: async ({ locals, request, cookies, url }) => {
		const v = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST('/api/v1/auth/register', {
			body: {
				full_name: v.full_name,
				email: v.email,
				password: v.password,
				phone: v.phone,
				city: v.city || null,
				preferred_language: locals.lang
			}
		});
		if (!data) return failWith(response, error, { values: { ...v, password: '' } });
		storeTokens(cookies, data);
		if (v.role === 'provider') redirect(303, ONBOARDING);
		const next = nextPath(url);
		redirect(303, next && !next.startsWith(ONBOARDING) ? next : '/');
	}
};
