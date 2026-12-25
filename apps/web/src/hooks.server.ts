// Runs on every request: sets the language, creates the API client from the session cookies and loads the signed-in user.
import type { Handle } from '@sveltejs/kit/hooks';
import { createApi } from '#lib/server/api.ts';
import { ACCESS_COOKIE, REFRESH_COOKIE } from '#lib/server/session.ts';
import { dir, negotiateLanguage } from '#lib/i18n/index.ts';

/** The visitor's address, or nothing when the server cannot tell (prerendering, tests). */
function clientAddress(event: Parameters<Handle>[0]['event']): string {
	try {
		return event.getClientAddress();
	} catch {
		return '';
	}
}

export const handle: Handle = async ({ event, resolve }) => {
	const { cookies, request } = event;
	const lang = negotiateLanguage(cookies.get('lang'), request.headers.get('accept-language'));
	event.locals.lang = lang;
	event.locals.api = createApi(
		cookies,
		lang,
		request.headers.get('user-agent') ?? '',
		clientAddress(event)
	);
	event.locals.user = null;

	if (cookies.get(ACCESS_COOKIE) || cookies.get(REFRESH_COOKIE)) {
		const { data } = await event.locals.api.GET('/api/v1/me');
		event.locals.user = data ?? null;
	}

	const response = await resolve(event, {
		transformPageChunk: ({ html }) =>
			html.replace('%maalem.lang%', lang).replace('%maalem.dir%', dir(lang))
	});
	response.headers.set('x-content-type-options', 'nosniff');
	// The address of the reset page holds a one-time token: never pass it on to another site.
	// (`no-referrer` would also blank the Origin header, and the form would be refused as cross-site.)
	const secretUrl = event.url.pathname === '/reset-password';
	response.headers.set(
		'referrer-policy',
		secretUrl ? 'same-origin' : 'strict-origin-when-cross-origin'
	);
	response.headers.set('permissions-policy', 'camera=(), microphone=(), geolocation=()');
	return response;
};
