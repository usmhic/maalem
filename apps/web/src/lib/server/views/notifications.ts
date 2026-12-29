// The user's notifications, and marking them all read.
import { requireUser, unwrap } from '#lib/server/api.ts';
import type { Actions, ServerLoadEvent } from '@sveltejs/kit';

export const loadNotifications = async ({ locals, url }: ServerLoadEvent) => {
	requireUser(locals, url);
	return { notifications: await unwrap(locals.api.GET('/api/v1/notifications')) };
};

export const notificationActions: Actions = {
	readAll: async ({ locals }) => {
		await locals.api.POST('/api/v1/notifications/read-all');
		return { success: true };
	}
};
