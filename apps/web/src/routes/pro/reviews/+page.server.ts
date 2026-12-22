// Reviews the professional received, and replying to them.
import { formValues, perform, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const page = Math.max(1, Number(url.searchParams.get('page')) || 1);
	return {
		reviews: await unwrap(locals.api.GET('/api/v1/pro/reviews', { params: { query: { page } } })),
		page
	};
};

export const actions: Actions = {
	reply: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/pro/reviews/{review_id}/reply', {
				params: { path: { review_id: Number(v.id) } },
				body: { reply: v.reply }
			})
		);
	}
};
