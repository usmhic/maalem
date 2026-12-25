// Sign-in page; on success the tokens are kept in HTTP-only cookies.
import { redirect } from '@sveltejs/kit';
import { failWith, formValues } from '#lib/server/api.ts';
import { storeTokens } from '#lib/server/session.ts';
import type { Actions, PageServerLoad } from './$types';

const safeNext = (url: URL) => {
	const next = url.searchParams.get('next') ?? '/';
	return next.startsWith('/') && !next.startsWith('//') ? next : '/';
};

export const load: PageServerLoad = ({ locals, url }) => {
	if (locals.user) redirect(303, safeNext(url));
	return { next: safeNext(url), reset: url.searchParams.has('reset') };
};

export const actions: Actions = {
	default: async ({ locals, request, cookies, url }) => {
		const v = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST('/api/v1/auth/login', {
			body: { email: v.email, password: v.password }
		});
		if (!data) return failWith(response, error, { email: v.email });
		storeTokens(cookies, data);
		redirect(303, safeNext(url));
	}
};
