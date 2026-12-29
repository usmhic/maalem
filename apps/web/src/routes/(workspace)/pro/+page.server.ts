// Professional dashboard: the state of the profile, what is left to set up, figures and requests.
import { perform, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const [profile, requests] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/pro/profile')),
		unwrap(locals.api.GET('/api/v1/pro/bookings', { params: { query: { status: 'pending' } } }))
	]);
	return { profile, requests: requests.items };
};

export const actions: Actions = {
	submit: ({ locals }) => perform(locals.api.POST('/api/v1/pro/profile/submit'))
};
