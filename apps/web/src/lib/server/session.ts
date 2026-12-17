import type { Cookies } from '@sveltejs/kit';

export const ACCESS_COOKIE = 'maalem_at';
export const REFRESH_COOKIE = 'maalem_rt';
const REFRESH_MAX_AGE = 60 * 60 * 24 * 30;

export interface TokenPair {
	access_token: string;
	refresh_token: string;
	expires_in: number;
}

/** Tokens live in httpOnly cookies: page scripts can never read them. */
export function storeTokens(cookies: Cookies, tokens: TokenPair): void {
	const common = { path: '/', httpOnly: true, sameSite: 'lax' as const };
	cookies.set(ACCESS_COOKIE, tokens.access_token, { ...common, maxAge: tokens.expires_in });
	cookies.set(REFRESH_COOKIE, tokens.refresh_token, { ...common, maxAge: REFRESH_MAX_AGE });
}

export function clearTokens(cookies: Cookies): void {
	cookies.delete(ACCESS_COOKIE, { path: '/' });
	cookies.delete(REFRESH_COOKIE, { path: '/' });
}
