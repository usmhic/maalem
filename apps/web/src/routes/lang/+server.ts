// Switches the interface language (French or Arabic) and remembers it in a cookie.
import { redirect } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

export const POST: RequestHandler = async ({ request, cookies }) => {
	const form = await request.formData();
	const lang = form.get('lang') === 'ar' ? 'ar' : 'fr';
	cookies.set('lang', lang, {
		path: '/',
		httpOnly: false,
		sameSite: 'lax',
		maxAge: 60 * 60 * 24 * 365
	});
	const value = form.get('next');
	const next = typeof value === 'string' ? value : '/';
	redirect(303, next.startsWith('/') && !next.startsWith('//') ? next : '/');
};
