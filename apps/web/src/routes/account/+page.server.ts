// Account page: profile, payments, password change, signing out everywhere and deleting the account.
import { redirect } from '@sveltejs/kit';
import { failWith, formValues, requireUser, unwrap } from '#lib/server/api.ts';
import { clearTokens } from '#lib/server/session.ts';
import { isLang } from '#lib/i18n/index.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const user = requireUser(locals, url);
	const payments = await unwrap(locals.api.GET('/api/v1/payments'));
	return { me: user, payments: payments.items };
};

export const actions: Actions = {
	profile: async ({ locals, request, cookies }) => {
		const v = formValues(await request.formData());
		const lang = isLang(v.preferred_language) ? v.preferred_language : 'fr';
		const { data, error, response } = await locals.api.PATCH('/api/v1/me', {
			body: { full_name: v.full_name, phone: v.phone, preferred_language: lang }
		});
		if (!data) return failWith(response, error);
		cookies.set('lang', lang, {
			path: '/',
			httpOnly: false,
			sameSite: 'lax',
			maxAge: 60 * 60 * 24 * 365
		});
		return { success: true };
	},
	password: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST('/api/v1/me/password', {
			body: { current_password: v.current_password, new_password: v.new_password }
		});
		if (!data) return failWith(response, error);
		redirect(303, '/login');
	},
	logoutAll: async ({ locals, cookies }) => {
		await locals.api.POST('/api/v1/me/logout-all');
		clearTokens(cookies);
		redirect(303, '/');
	},
	delete: async ({ locals, cookies }) => {
		const { data, error, response } = await locals.api.DELETE('/api/v1/me');
		if (!data) return failWith(response, error);
		clearTokens(cookies);
		redirect(303, '/');
	}
};
