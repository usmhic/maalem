// Becoming a professional: creates the profile, which staff then review.
import { redirect } from '@sveltejs/kit';
import { failWith } from '#lib/server/api.ts';
import { profileBody, profileOptions } from '#lib/server/pro.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => profileOptions(locals.api);

export const actions: Actions = {
	default: async ({ locals, request }) => {
		const { data, error, response } = await locals.api.POST('/api/v1/pro/profile', {
			body: { ...profileBody(await request.formData()), city: 'tanger' }
		});
		if (!data) return failWith(response, error);
		redirect(303, '/pro');
	}
};
