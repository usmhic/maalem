// Back office: for staff only, with the figures its menu and overview show.
import { requireStaff, unwrap } from '#lib/server/api.ts';
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ locals, url }) => {
	const user = requireStaff(locals, url);
	return {
		stats: await unwrap(locals.api.GET('/api/v1/staff/stats')),
		isAdmin: user.roles.includes('admin')
	};
};
