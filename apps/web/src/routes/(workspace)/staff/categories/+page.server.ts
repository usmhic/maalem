// Service categories, offered or not. Administrators change them.
import { formValues, perform, toCentimes, unwrap } from '#lib/server/api.ts';
import { descriptionsOf, namesOf } from '#lib/server/staff.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => ({
	categories: await unwrap(locals.api.GET('/api/v1/staff/categories'))
});

const categoryOf = (v: Record<string, string>) => ({
	...namesOf(v),
	...descriptionsOf(v),
	icon: v.icon || 'handyman',
	consultation_price_max: toCentimes(v.consultation_price_max) ?? 20000,
	sort_order: Math.max(0, Math.trunc(Number(v.sort_order)) || 0)
});

export const actions: Actions = {
	add: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(locals.api.POST('/api/v1/staff/categories', { body: categoryOf(v) }));
	},
	edit: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.PATCH('/api/v1/staff/categories/{slug}', {
				params: { path: { slug: v.slug } },
				body: v.is_active ? { is_active: v.is_active === 'true' } : categoryOf(v)
			})
		);
	}
};
