// Professional's space: sends those without a profile to the onboarding, and loads the figures its
// menu and dashboard show.
import { redirect } from '@sveltejs/kit';
import { requireUser, unwrap } from '#lib/server/api.ts';
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ locals, url }) => {
	const user = requireUser(locals, url);
	if (!user.roles.includes('provider')) redirect(303, '/pro/onboarding');
	const [dashboard, messages] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/pro/dashboard')),
		unwrap(locals.api.GET('/api/v1/conversations'))
	]);
	const unreadMessages = messages
		.filter((c) => c.viewer_role === 'provider')
		.reduce((sum, c) => sum + c.unread_count, 0);
	return { dashboard, unreadMessages };
};
