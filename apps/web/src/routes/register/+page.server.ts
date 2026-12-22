// Sign-up page for customers; on success the user is signed in.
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
	return { next: safeNext(url) };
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
				preferred_language: locals.lang
			}
		});
		if (!data) return failWith(response, error, { values: { ...v, password: '' } });
		storeTokens(cookies, data);
		redirect(303, safeNext(url));
	}
};
