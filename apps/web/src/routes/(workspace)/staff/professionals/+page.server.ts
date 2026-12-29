// Professionals: reviewing new profiles, marking checked identities, suspending.
import { filterValue, formValues, pageNumber, perform, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

const STATUSES = ['pending', 'approved', 'rejected', 'suspended', 'all'] as const;

export const load: PageServerLoad = async ({ locals, url }) => {
	const page = pageNumber(url);
	const status = filterValue(url, 'status', STATUSES) ?? 'pending';
	const query = { page, status, q: url.searchParams.get('q') ?? '' };
	const [providers, categories, cities] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/staff/providers', { params: { query } })),
		unwrap(locals.api.GET('/api/v1/staff/categories')),
		unwrap(locals.api.GET('/api/v1/staff/cities'))
	]);
	const names = (items: { slug: string; name: string }[]) =>
		Object.fromEntries(items.map((item) => [item.slug, item.name]));
	return {
		page,
		status,
		statuses: STATUSES,
		providers,
		categories: names(categories),
		cities: names(cities)
	};
};

const slug = (v: Record<string, string>) => ({ path: { slug: v.slug } });

export const actions: Actions = {
	approve: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(locals.api.POST('/api/v1/staff/providers/{slug}/approve', { params: slug(v) }));
	},
	refuse: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		const status = v.status === 'suspended' ? 'suspended' : 'rejected';
		return perform(
			locals.api.POST('/api/v1/staff/providers/{slug}/status', {
				params: { ...slug(v), query: { status } },
				body: { note: v.note ?? '' }
			})
		);
	},
	verify: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/providers/{slug}/verify', {
				params: { ...slug(v), query: { verified: v.verified === 'true' } }
			})
		);
	}
};
