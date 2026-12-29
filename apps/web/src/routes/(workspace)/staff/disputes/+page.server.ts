// Disputes that wait for a decision.
import { unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => ({
	disputes: await unwrap(locals.api.GET('/api/v1/staff/disputes'))
});
