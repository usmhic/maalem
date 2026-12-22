// Search page: professionals filtered by category, district, price, rating and more.
import { unwrap } from '#lib/server/api.ts';
import type { PageServerLoad } from './$types';

const SORTS = ['recommended', 'rating', 'price', 'reviews', 'newest'] as const;
type Sort = (typeof SORTS)[number];

export const load: PageServerLoad = async ({ locals, url }) => {
	const q = url.searchParams;
	const sort = (SORTS as readonly string[]).includes(q.get('sort') ?? '')
		? (q.get('sort') as Sort)
		: 'recommended';
	const maxPrice = Number(q.get('max_price'));
	const filters = {
		q: q.get('q') || undefined,
		category: q.get('category') || undefined,
		district: q.get('district') || undefined,
		min_rating: Number(q.get('min_rating')) || undefined,
		max_price: maxPrice > 0 ? Math.round(maxPrice * 100) : undefined,
		available_on: q.get('available_on') || undefined,
		consultations: q.get('consultations') === 'on' || undefined,
		verified: q.get('verified') === 'on' || undefined,
		sort,
		page: Math.max(1, Number(q.get('page')) || 1)
	};
	const [results, categories, districts] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/providers', { params: { query: filters } })),
		unwrap(locals.api.GET('/api/v1/categories')),
		unwrap(
			locals.api.GET('/api/v1/cities/{slug}/districts', { params: { path: { slug: 'tanger' } } })
		)
	]);
	return {
		results,
		categories,
		districts,
		filters: { ...filters, max_price: maxPrice || undefined }
	};
};
