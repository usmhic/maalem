// One booking for staff: both sides, the money and the history. Staff can cancel it.
import { formValues, perform, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

const ref = (params: { ref: string }) => ({ params: { path: { reference: params.ref } } });

export const load: PageServerLoad = async ({ locals, params }) => ({
	booking: await unwrap(locals.api.GET('/api/v1/staff/bookings/{reference}', ref(params)))
});

export const actions: Actions = {
	cancel: async ({ locals, params, request }) => {
		const { note } = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/bookings/{reference}/cancel', {
				...ref(params),
				body: { reason: note ?? '' }
			})
		);
	}
};
