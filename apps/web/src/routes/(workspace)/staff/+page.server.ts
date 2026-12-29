// Overview of the back office: what waits, the last 30 days and what staff just did.
import { unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const [days, activity] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/staff/trend')),
		unwrap(locals.api.GET('/api/v1/staff/activity', { params: { query: { page_size: 5 } } }))
	]);
	return { days, activity: activity.items };
};
