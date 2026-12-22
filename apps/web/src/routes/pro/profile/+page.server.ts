// Professional's public profile, payout account, picture and portfolio.
import { fail } from '@sveltejs/kit';
import { failWith, fileValue, formValues, multipart, perform, unwrap } from '#lib/server/api.ts';
import { profileBody, profileOptions } from '#lib/server/pro.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const [profile, options] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/pro/profile')),
		profileOptions(locals.api)
	]);
	return { profile, ...options };
};

const noFile = () => fail(400, { error: 'invalid_image', detail: '', fields: {} });

export const actions: Actions = {
	profile: async ({ locals, request }) =>
		perform(
			locals.api.PATCH('/api/v1/pro/profile', { body: profileBody(await request.formData()) })
		),
	payout: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.PATCH('/api/v1/pro/profile', {
				body: {
					payout_account_holder: v.payout_account_holder,
					payout_rib: v.payout_rib.replace(/\s/g, '')
				}
			})
		);
	},
	avatar: async ({ locals, request }) => {
		const form = await request.formData();
		const image = fileValue(form, 'image');
		if (!image) return noFile();
		const body = new FormData();
		body.set('image', image);
		const { data, error, response } = await locals.api.POST(
			'/api/v1/pro/profile/avatar',
			multipart(body)
		);
		return data ? { success: true } : failWith(response, error);
	},
	addPhoto: async ({ locals, request }) => {
		const form = await request.formData();
		const image = fileValue(form, 'image');
		if (!image) return noFile();
		const body = new FormData();
		body.set('image', image);
		const { caption, category } = formValues(form);
		body.set('caption', caption ?? '');
		body.set('category', category ?? '');
		const { data, error, response } = await locals.api.POST(
			'/api/v1/pro/portfolio',
			multipart(body)
		);
		return data ? { success: true } : failWith(response, error);
	},
	deletePhoto: async ({ locals, request }) => {
		const { id } = formValues(await request.formData());
		return perform(
			locals.api.DELETE('/api/v1/pro/portfolio/{image_id}', {
				params: { path: { image_id: Number(id) } }
			})
		);
	}
};
