// Professional dashboard: figures, profile checklist and the latest requests.
import { unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const [dashboard, profile, requests] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/pro/dashboard')),
		unwrap(locals.api.GET('/api/v1/pro/profile')),
		unwrap(locals.api.GET('/api/v1/pro/bookings', { params: { query: { status: 'pending' } } }))
	]);
	return { dashboard, profile, requests: requests.items };
};
