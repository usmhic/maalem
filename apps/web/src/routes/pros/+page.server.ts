// Search page: professionals filtered by city, category, district, price, rating and more.
// Districts are offered once a city is chosen; without one, the search covers every city.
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
	const cities = await unwrap(locals.api.GET('/api/v1/cities'));
	const city = cities.find((c) => c.slug === q.get('city'))?.slug;
	const districts = city
		? await unwrap(
				locals.api.GET('/api/v1/cities/{slug}/districts', { params: { path: { slug: city } } })
			)
		: [];
	const filters = {
		q: q.get('q') || undefined,
		city,
		category: q.get('category') || undefined,
		district: districts.find((d) => d.slug === q.get('district'))?.slug,
		min_rating: Number(q.get('min_rating')) || undefined,
		max_price: maxPrice > 0 ? Math.round(maxPrice * 100) : undefined,
		available_on: q.get('available_on') || undefined,
		consultations: q.get('consultations') === 'on' || undefined,
		verified: q.get('verified') === 'on' || undefined,
		sort,
		page: Math.max(1, Number(q.get('page')) || 1)
	};
	const [results, categories] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/providers', { params: { query: filters } })),
		unwrap(locals.api.GET('/api/v1/categories'))
	]);
	return {
		results,
		categories,
		cities,
		districts,
		filters: { ...filters, max_price: maxPrice || undefined }
	};
};
