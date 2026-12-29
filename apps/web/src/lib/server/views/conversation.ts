// One conversation: loads its messages, marks it read, and sends a message.
import { redirect } from '@sveltejs/kit';
import { failWith, formValues, requireUser, unwrap } from '#lib/server/api.ts';
import type { Actions, ServerLoadEvent } from '@sveltejs/kit';
import { AREAS, type Area } from '#lib/home.ts';

type Params = { id: string };

/** Loads the conversation, and sends professionals to their own space. */
export const loadConversation =
	(area: Area) =>
	async ({ locals, params, url }: ServerLoadEvent<Params>) => {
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
		const own = AREAS[conversation.viewer_role === 'provider' ? 'provider' : 'customer'];
		if (own !== area) redirect(303, `${own}/messages/${params.id}`);
		await locals.api.POST('/api/v1/conversations/{conversation_id}/read', { params: { path } });
		return { conversation, messages };
	};

export const conversationActions: Actions<Params> = {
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
