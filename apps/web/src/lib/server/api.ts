/**
 * Server-side API client (backend-for-frontend).
 *
 * The browser only talks to the SvelteKit server; the server calls the Maalem API
 * with the user's access token taken from an httpOnly cookie, refreshing it
 * transparently when it has expired. Types come from the API's OpenAPI schema.
 */
import createClient from 'openapi-fetch';
import { error, fail, redirect, type Cookies } from '@sveltejs/kit';
import { API_URL } from '$app/env/private';
import type { paths } from '#lib/api/schema.ts';
import { ACCESS_COOKIE, REFRESH_COOKIE, clearTokens, storeTokens, type TokenPair } from './session';

export type ApiClient = ReturnType<typeof createApi>;

export interface ApiErrorBody {
	code: string;
	detail: string;
	errors?: { field: string; messages: string[] }[];
}

type Refreshed = { tokens: TokenPair } | { expired: boolean };

async function requestRefresh(refresh: string, address: string): Promise<Refreshed> {
	try {
		const response = await fetch(`${API_URL}/api/v1/auth/refresh`, {
			method: 'POST',
			headers: {
				'content-type': 'application/json',
				...(address ? { 'x-forwarded-for': address } : {})
			},
			body: JSON.stringify({ refresh_token: refresh })
		});
		if (response.ok) return { tokens: (await response.json()) as TokenPair };
		// Only a refused token ends the session: a busy or restarting API must not sign people out.
		return { expired: response.status === 401 };
	} catch {
		return { expired: false };
	}
}

// Two requests of one browser (two tabs, a page and its data) can need a refresh at the same time.
// A refresh token works once, and a second use revokes the session, so they share one call.
const refreshes = new Map<string, Promise<Refreshed>>();
const SHARED_FOR_MS = 30_000;

function refreshOnce(refresh: string, address: string): Promise<Refreshed> {
	const running = refreshes.get(refresh);
	if (running) return running;
	const started = requestRefresh(refresh, address);
	refreshes.set(refresh, started);
	void started.then((result) => {
		if ('tokens' in result) setTimeout(() => refreshes.delete(refresh), SHARED_FOR_MS).unref?.();
		else refreshes.delete(refresh);
	});
	return started;
}

async function refreshTokens(cookies: Cookies, address: string): Promise<string | null> {
	const refresh = cookies.get(REFRESH_COOKIE);
	if (!refresh) return null;
	const result = await refreshOnce(refresh, address);
	if ('tokens' in result) {
		storeTokens(cookies, result.tokens);
		return result.tokens.access_token;
	}
	if (result.expired) clearTokens(cookies);
	return null;
}

/**
 * The API client of one request. `address` is the visitor's: the API limits sign-ins per address,
 * and would otherwise count every visitor of the website as one.
 */
export function createApi(cookies: Cookies, lang: string, userAgent = '', address = '') {
	const send = async (request: Request): Promise<Response> => {
		const retry = request.clone();
		const prepare = (req: Request, token: string | undefined) => {
			req.headers.set('accept-language', lang);
			if (userAgent) req.headers.set('user-agent', `maalem-web (${userAgent.slice(0, 180)})`);
			if (address) req.headers.set('x-forwarded-for', address);
			if (token) req.headers.set('authorization', `Bearer ${token}`);
			return req;
		};
		let token = cookies.get(ACCESS_COOKIE);
		if (!token) token = (await refreshTokens(cookies, address)) ?? undefined;
		const response = await fetch(prepare(request, token));
		if (response.status !== 401 || !cookies.get(REFRESH_COOKIE)) return response;
		const fresh = await refreshTokens(cookies, address);
		return fresh ? fetch(prepare(retry, fresh)) : response;
	};
	return createClient<paths>({ baseUrl: API_URL, fetch: send });
}

/** Turn an API error into a form-action failure the page can display. */
export function failWith<T extends Record<string, unknown> = Record<never, never>>(
	response: Response,
	error: unknown,
	extra?: T
) {
	const body = (error ?? {}) as Partial<ApiErrorBody>;
	return fail(response.status || 500, {
		error: body.code ?? 'unknown_error',
		detail: body.detail ?? '',
		fields: Object.fromEntries((body.errors ?? []).map((e) => [e.field, e.messages.join(' ')])),
		...(extra as T)
	});
}

/** Form values as strings (empty string for missing values). */
export function formValues(data: FormData): Record<string, string> {
	const values: Record<string, string> = {};
	for (const [key, value] of data) if (typeof value === 'string') values[key] = value.trim();
	return values;
}

/** Convert a decimal MAD amount typed by a user ("250,50") to integer centimes. */
export function toCentimes(value: string | undefined): number | null {
	if (!value) return null;
	const number = Number(value.replace(/\s/g, '').replace(',', '.'));
	return Number.isFinite(number) && number >= 0 ? Math.round(number * 100) : null;
}

/** Data of a successful API call, or the matching SvelteKit error page. */
export async function unwrap<T>(
	call: Promise<{ data?: T; error?: unknown; response: Response }>
): Promise<NonNullable<T>> {
	const { data, error: body, response } = await call;
	if (response.ok && data !== undefined && data !== null) return data;
	const detail = (body as Partial<ApiErrorBody> | undefined) ?? {};
	error(response.status === 401 ? 401 : response.status || 500, {
		message: detail.detail ?? 'Error',
		code: detail.code
	});
}

/** Redirect anonymous visitors to the login page and come back afterwards. */
export function requireUser(locals: App.Locals, url: URL): NonNullable<App.Locals['user']> {
	if (!locals.user) redirect(303, `/login?next=${encodeURIComponent(url.pathname + url.search)}`);
	return locals.user;
}

/** Only staff see the back office. The API checks it again for every call. */
export function requireStaff(locals: App.Locals, url: URL): NonNullable<App.Locals['user']> {
	const user = requireUser(locals, url);
	if (!user.roles.includes('staff')) error(403, { message: 'Forbidden', code: 'forbidden' });
	return user;
}

/** The page of a list asked for with `?page=`. */
export const pageNumber = (url: URL): number =>
	Math.max(1, Math.trunc(Number(url.searchParams.get('page'))) || 1);

/** A filter of the address, if it is one of the values that exist. */
export function filterValue<T extends string>(
	url: URL,
	name: string,
	allowed: readonly T[]
): T | undefined {
	const value = url.searchParams.get(name);
	return allowed.find((item) => item === value);
}

/** Run an API call from a form action: `{ success: true }` or a displayable failure. */
export async function perform(
	call: Promise<{ data?: unknown; error?: unknown; response: Response }>,
	extra: Record<string, unknown> = {}
) {
	const { data, error, response } = await call;
	if (!data) return failWith(response, error, extra);
	return { success: true as const };
}

/** A file field, or null when the user picked nothing. */
export function fileValue(data: FormData, name: string): File | null {
	const value = data.get(name);
	return value instanceof File && value.size > 0 ? value : null;
}

/** openapi-fetch options sending a FormData body as-is (multipart upload). */
export function multipart(form: FormData) {
	return { body: form as never, bodySerializer: (body: unknown) => body as FormData };
}
