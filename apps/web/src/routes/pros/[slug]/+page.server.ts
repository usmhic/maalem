// A professional's public profile and reviews, and sending them a message.
import { redirect } from '@sveltejs/kit';
import { failWith, formValues, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params }) => {
	const path = { slug: params.slug };
	const [provider, reviews] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/providers/{slug}', { params: { path } })),
		unwrap(locals.api.GET('/api/v1/providers/{slug}/reviews', { params: { path } }))
	]);
	return { provider, reviews: reviews.items };
};

export const actions: Actions = {
	message: async ({ locals, params, request, url }) => {
		if (!locals.user) redirect(303, `/login?next=${encodeURIComponent(url.pathname)}`);
		const { body } = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST('/api/v1/conversations', {
			body: { provider: params.slug, body }
		});
		if (!data) return failWith(response, error);
		redirect(303, `/messages/${data.id}`);
	}
};
