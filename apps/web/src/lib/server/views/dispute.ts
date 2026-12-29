// One dispute and its messages; the form adds a message.
import { redirect } from '@sveltejs/kit';
import { AREAS, type Area } from '#lib/home.ts';
import { failWith, formValues, requireUser, unwrap } from '#lib/server/api.ts';
import type { Actions, ServerLoadEvent } from '@sveltejs/kit';

type Params = { id: string };

/** Loads the dispute, and sends everyone to their own space. */
export const loadDispute =
	(area: Area) =>
	async ({ locals, params, url }: ServerLoadEvent<Params>) => {
		requireUser(locals, url);
		const dispute = await unwrap(
			locals.api.GET('/api/v1/disputes/{dispute_id}', {
				params: { path: { dispute_id: Number(params.id) } }
			})
		);
		const own = AREAS[dispute.viewer_role];
		if (own !== area) redirect(303, `${own}/disputes/${params.id}`);
		return { dispute };
	};

export const disputeActions: Actions<Params> = {
	reply: async ({ locals, params, request }) => {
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
