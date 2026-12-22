// Switches the interface language (French, Arabic, English or Spanish) and remembers it in a cookie.
import { redirect } from '@sveltejs/kit';
import { isLang } from '#lib/i18n/index.ts';
import type { RequestHandler } from './$types';

export const POST: RequestHandler = async ({ request, cookies }) => {
	const form = await request.formData();
	const value = form.get('lang');
	const lang = isLang(value) ? value : 'fr';
	cookies.set('lang', lang, {
		path: '/',
		httpOnly: false,
		sameSite: 'lax',
		maxAge: 60 * 60 * 24 * 365
	});
	const target = form.get('next');
	const next = typeof target === 'string' ? target : '/';
	redirect(303, next.startsWith('/') && !next.startsWith('//') ? next : '/');
};
