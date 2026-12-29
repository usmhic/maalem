// One city and its districts. Administrators open, close and rename them.
import { formValues, perform, unwrap } from '#lib/server/api.ts';
import { namesOf } from '#lib/server/staff.ts';
import type { Actions, PageServerLoad } from './$types';

const city = (params: { slug: string }) => ({ params: { path: { slug: params.slug } } });

export const load: PageServerLoad = async ({ locals, params }) => ({
	city: await unwrap(locals.api.GET('/api/v1/staff/cities/{slug}', city(params)))
});

export const actions: Actions = {
	rename: async ({ locals, params, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.PATCH('/api/v1/staff/cities/{slug}', { ...city(params), body: namesOf(v) })
		);
	},
	open: async ({ locals, params, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.PATCH('/api/v1/staff/cities/{slug}', {
				...city(params),
				body: { is_active: v.is_active === 'true' }
			})
		);
	},
	addDistrict: async ({ locals, params, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/cities/{slug}/districts', {
				...city(params),
				body: namesOf(v)
			})
		);
	},
	district: async ({ locals, params, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.PATCH('/api/v1/staff/cities/{slug}/districts/{district_id}', {
				params: { path: { slug: params.slug, district_id: Number(v.id) } },
				body: v.is_active ? { is_active: v.is_active === 'true' } : namesOf(v)
			})
		);
	}
};
