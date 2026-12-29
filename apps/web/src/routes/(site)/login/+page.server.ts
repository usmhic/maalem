// Sign-in page. The tokens are kept in HTTP-only cookies, and everyone goes to their own space.
import { redirect } from '@sveltejs/kit';
import { failWith, formValues } from '#lib/server/api.ts';
import { storeTokens } from '#lib/server/session.ts';
import { landingPath, nextPath } from '#lib/home.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = ({ locals, url }) => {
	if (locals.user) redirect(303, landingPath(url, locals.user));
	return { next: nextPath(url), reset: url.searchParams.has('reset') };
};

export const actions: Actions = {
	default: async ({ locals, request, cookies, url }) => {
		const v = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST('/api/v1/auth/login', {
			body: { email: v.email, password: v.password }
		});
		if (!data) return failWith(response, error, { email: v.email });
		storeTokens(cookies, data);
		redirect(303, landingPath(url, data.user));
	}
};
