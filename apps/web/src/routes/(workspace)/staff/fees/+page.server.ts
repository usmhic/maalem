// Fee policies: what the platform earns, where and on what.
import { unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const [policies, cities, categories] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/staff/fees')),
		unwrap(locals.api.GET('/api/v1/staff/cities')),
		unwrap(locals.api.GET('/api/v1/staff/categories'))
	]);
	return { policies, cities, categories };
};
