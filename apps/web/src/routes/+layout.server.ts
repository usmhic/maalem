// Data every page needs: the signed-in user, the language and the unread notification count.
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ locals }) => {
	let unread = 0;
	if (locals.user) {
		const { data } = await locals.api.GET('/api/v1/notifications/unread-count');
		unread = data?.unread ?? 0;
	}
	return { lang: locals.lang, user: locals.user, unread };
};
