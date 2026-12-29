// Accounts: finding one, suspending it, and choosing who is staff.
import { filterValue, formValues, pageNumber, perform, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const page = pageNumber(url);
	const query = {
		page,
		q: url.searchParams.get('q') ?? '',
		role: filterValue(url, 'role', ['customer', 'provider', 'staff']),
		state: filterValue(url, 'state', ['active', 'suspended'])
	};
	return {
		page,
		users: await unwrap(locals.api.GET('/api/v1/staff/users', { params: { query } }))
	};
};

const user = (v: Record<string, string>) => ({ path: { user_id: Number(v.id) } });

export const actions: Actions = {
	suspend: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/users/{user_id}/suspend', {
				params: user(v),
				body: { note: v.note ?? '' }
			})
		);
	},
	restore: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(locals.api.POST('/api/v1/staff/users/{user_id}/restore', { params: user(v) }));
	},
	setStaff: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/users/{user_id}/staff', {
				params: { ...user(v), query: { is_staff: v.is_staff === 'true' } }
			})
		);
	}
};
