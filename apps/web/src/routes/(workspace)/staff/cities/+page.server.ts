// Cities, open to users or not. Administrators add them.
import { redirect } from '@sveltejs/kit';
import { failWith, formValues, unwrap } from '#lib/server/api.ts';
import { namesOf } from '#lib/server/staff.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => ({
	cities: await unwrap(locals.api.GET('/api/v1/staff/cities'))
});

export const actions: Actions = {
	add: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST('/api/v1/staff/cities', {
			body: { ...namesOf(v), country: v.country.toUpperCase(), timezone: v.timezone, sort_order: 0 }
		});
		if (!data) return failWith(response, error);
		redirect(303, `/staff/cities/${data.slug}`);
	}
};
