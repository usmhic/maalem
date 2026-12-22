// Runs on every request: sets the language, creates the API client from the session cookies and loads the signed-in user.
import type { Handle } from '@sveltejs/kit/hooks';
import { createApi } from '#lib/server/api.ts';
import { ACCESS_COOKIE, REFRESH_COOKIE } from '#lib/server/session.ts';
import { negotiateLanguage } from '#lib/i18n/index.ts';

export const handle: Handle = async ({ event, resolve }) => {
	const { cookies, request } = event;
	const lang = negotiateLanguage(cookies.get('lang'), request.headers.get('accept-language'));
	event.locals.lang = lang;
	event.locals.api = createApi(cookies, lang, request.headers.get('user-agent') ?? '');
	event.locals.user = null;

	if (cookies.get(ACCESS_COOKIE) || cookies.get(REFRESH_COOKIE)) {
		const { data } = await event.locals.api.GET('/api/v1/me');
		event.locals.user = data ?? null;
	}

	const response = await resolve(event, {
		transformPageChunk: ({ html }) =>
			html.replace('%maalem.lang%', lang).replace('%maalem.dir%', lang === 'ar' ? 'rtl' : 'ltr')
	});
	response.headers.set('x-content-type-options', 'nosniff');
	response.headers.set('referrer-policy', 'strict-origin-when-cross-origin');
	response.headers.set('permissions-policy', 'camera=(), microphone=(), geolocation=()');
	return response;
};
