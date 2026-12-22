// Home page: service categories and featured professionals.
import { unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const [categories, top] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/categories')),
		unwrap(locals.api.GET('/api/v1/providers', { params: { query: { sort: 'recommended' } } }))
	]);
	return { categories, top: top.items.slice(0, 6) };
};
