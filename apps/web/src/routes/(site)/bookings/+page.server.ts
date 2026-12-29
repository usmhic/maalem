// The customer's bookings, filtered by status.
import { requireUser, unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	requireUser(locals, url);
	const scope = url.searchParams.get('scope') === 'past' ? 'past' : 'active';
	const page = Math.max(1, Number(url.searchParams.get('page')) || 1);
	const bookings = await unwrap(
		locals.api.GET('/api/v1/bookings', { params: { query: { scope, page } } })
	);
	return { bookings, scope, page };
};
