// One conversation: loads its messages, marks it read, and sends a message.
import { failWith, formValues, requireUser, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params, url }) => {
	requireUser(locals, url);
	const path = { conversation_id: Number(params.id) };
	const [conversation, messages] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/conversations/{conversation_id}', { params: { path } })),
		unwrap(
			locals.api.GET('/api/v1/conversations/{conversation_id}/messages', {
				params: { path, query: { limit: 100 } }
			})
		)
	]);
	await locals.api.POST('/api/v1/conversations/{conversation_id}/read', { params: { path } });
	return { conversation, messages };
};

export const actions: Actions = {
	default: async ({ locals, params, request }) => {
		const { body } = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST(
			'/api/v1/conversations/{conversation_id}/messages',
			{
				params: { path: { conversation_id: Number(params.id) } },
				body: { body }
			}
		);
		if (!data) return failWith(response, error);
		return { sent: true };
	}
};
