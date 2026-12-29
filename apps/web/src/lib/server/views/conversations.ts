// The user's conversations.
import { requireUser, unwrap } from '#lib/server/api.ts';
import type { ServerLoadEvent } from '@sveltejs/kit';
import type { Area } from '#lib/home.ts';

/** In the professional's space, only the conversations with customers. */
export const loadConversations =
	(area: Area) =>
	async ({ locals, url }: ServerLoadEvent) => {
		requireUser(locals, url);
		const conversations = await unwrap(locals.api.GET('/api/v1/conversations'));
		return {
			conversations: area
				? conversations.filter((c) => c.viewer_role === 'provider')
				: conversations
		};
	};
