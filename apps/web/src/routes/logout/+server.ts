// Signs out: revokes the refresh token and clears the session cookies.
import { redirect } from '@sveltejs/kit';
import { REFRESH_COOKIE, clearTokens } from '#lib/server/session.ts';
import type { RequestHandler } from './$types';

export const POST: RequestHandler = async ({ cookies, locals }) => {
	const refresh = cookies.get(REFRESH_COOKIE);
	if (refresh) await locals.api.POST('/api/v1/auth/logout', { body: { refresh_token: refresh } });
	clearTokens(cookies);
	redirect(303, '/');
};
