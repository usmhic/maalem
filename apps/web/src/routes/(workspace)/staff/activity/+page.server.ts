// The log of what staff did.
import { pageNumber, unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const page = pageNumber(url);
	const activity = await unwrap(
		locals.api.GET('/api/v1/staff/activity', { params: { query: { page } } })
	);
	return { page, activity };
};
