// One dispute and its messages; the form adds a message.
import { failWith, formValues, requireUser, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params, url }) => {
	requireUser(locals, url);
	const dispute = await unwrap(
		locals.api.GET('/api/v1/disputes/{dispute_id}', {
			params: { path: { dispute_id: Number(params.id) } }
		})
	);
	return { dispute };
};

export const actions: Actions = {
	default: async ({ locals, params, request }) => {
		const { body } = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST(
			'/api/v1/disputes/{dispute_id}/messages',
			{
				params: { path: { dispute_id: Number(params.id) } },
				body: { body }
			}
		);
		if (!data) return failWith(response, error);
		return { success: true };
	}
};
