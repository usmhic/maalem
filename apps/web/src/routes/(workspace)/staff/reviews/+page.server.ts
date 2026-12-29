// Reviews: finding the ones that break the rules, and hiding them.
import { filterValue, formValues, pageNumber, perform, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const page = pageNumber(url);
	const rating = filterValue(url, 'rating', ['1', '2', '3', '4']);
	const shown = filterValue(url, 'shown', ['true', 'false']);
	const query = {
		page,
		q: url.searchParams.get('q') ?? '',
		...(rating ? { max_rating: Number(rating) } : {}),
		...(shown ? { published: shown === 'true' } : {})
	};
	return {
		page,
		reviews: await unwrap(locals.api.GET('/api/v1/staff/reviews', { params: { query } }))
	};
};

export const actions: Actions = {
	publish: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/reviews/{review_id}/publish', {
				params: { path: { review_id: Number(v.id) }, query: { published: v.published === 'true' } }
			})
		);
	}
};
