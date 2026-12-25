// Opened from the reset email: sets a new password with the token in the link.
import { redirect } from '@sveltejs/kit';
import { failWith, formValues } from '#lib/server/api.ts';
import { clearTokens } from '#lib/server/session.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = ({ url }) => {
	if (!url.searchParams.get('token')) redirect(303, '/forgot-password');
};

export const actions: Actions = {
	default: async ({ locals, request, cookies, url }) => {
		const v = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST('/api/v1/auth/password/reset', {
			body: { token: url.searchParams.get('token') ?? '', new_password: v.password }
		});
		if (!data) return failWith(response, error);
		// Every session of the account has just ended, this browser's included.
		clearTokens(cookies);
		redirect(303, '/login?reset');
	}
};
