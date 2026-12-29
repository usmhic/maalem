// Every booking of the platform.
import { filterValue, pageNumber, unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

const STATUSES = [
	'pending',
	'awaiting_payment',
	'confirmed',
	'in_progress',
	'completed',
	'disputed',
	'cancelled',
	'declined',
	'expired',
	'refunded'
] as const;

export const load: PageServerLoad = async ({ locals, url }) => {
	const page = pageNumber(url);
	const query = {
		page,
		status: filterValue(url, 'status', STATUSES),
		q: url.searchParams.get('q') ?? ''
	};
	const bookings = await unwrap(locals.api.GET('/api/v1/staff/bookings', { params: { query } }));
	return { page, bookings, statuses: STATUSES };
};
