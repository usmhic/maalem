// Home page: search by service and city, the cities served, categories and featured pros.
import { unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const [categories, cities, top] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/categories')),
		unwrap(locals.api.GET('/api/v1/cities')),
		unwrap(locals.api.GET('/api/v1/providers', { params: { query: { sort: 'recommended' } } }))
	]);
	return { categories, cities, top: top.items.slice(0, 6) };
};
