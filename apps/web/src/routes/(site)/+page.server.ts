// Home page: search by service and city, the cities served, categories and featured pros.
import { unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const recommended = (city?: string) =>
		unwrap(
			locals.api.GET('/api/v1/providers', { params: { query: { sort: 'recommended', city } } })
		);
	const [categories, cities, near] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/categories')),
		unwrap(locals.api.GET('/api/v1/cities')),
		recommended(locals.user?.city ?? undefined)
	]);
	// A city that just opened has nobody yet: show the others.
	const top = near.items.length ? near : await recommended();
	return { categories, cities, top: top.items.slice(0, 6) };
};
