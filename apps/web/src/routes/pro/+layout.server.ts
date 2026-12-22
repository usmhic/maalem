// Professional area: only for signed-in users, and sends those without a profile to onboarding.
import { redirect } from '@sveltejs/kit';
import { requireUser } from '#lib/server/api.ts';
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = ({ locals, url }) => {
	const user = requireUser(locals, url);
	const isProvider = user.roles.includes('provider');
	const onboarding = url.pathname === '/pro/onboarding';
	if (!isProvider && !onboarding) redirect(303, '/pro/onboarding');
	if (isProvider && onboarding) redirect(303, '/pro');
	return { isProvider };
};
