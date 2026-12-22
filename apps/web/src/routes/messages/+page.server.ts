// The user's conversations.
import { requireUser, unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	requireUser(locals, url);
	return { conversations: await unwrap(locals.api.GET('/api/v1/conversations')) };
};
