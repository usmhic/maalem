// Requests and bookings the professional received, filtered by status.
import { unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const pending = url.searchParams.get('status') === 'pending';
	const scope = pending ? 'all' : url.searchParams.get('scope') === 'past' ? 'past' : 'active';
	const page = Math.max(1, Number(url.searchParams.get('page')) || 1);
	const query = { scope, page, ...(pending ? { status: 'pending' } : {}) } as const;
	const bookings = await unwrap(locals.api.GET('/api/v1/pro/bookings', { params: { query } }));
	return { bookings, tab: pending ? 'pending' : scope, page };
};
