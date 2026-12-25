import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import type { Cookies } from '@sveltejs/kit';

vi.mock('$app/env/private', () => ({ API_URL: 'http://api.test' }));

const { createApi } = await import('./api.ts');

/** Just enough of SvelteKit's cookie jar. */
function jar(values: Record<string, string>): Cookies {
	return {
		get: (name: string) => values[name],
		set: (name: string, value: string) => void (values[name] = value),
		delete: (name: string) => void delete values[name]
	} as unknown as Cookies;
}

const json = (body: unknown, status = 200) =>
	new Response(JSON.stringify(body), {
		status,
		headers: { 'content-type': 'application/json' }
	});

describe('session refresh', () => {
	let refresh: () => Response | Promise<Response>;
	let calls: { url: string; headers: Headers }[];

	beforeEach(() => {
		calls = [];
		vi.stubGlobal('fetch', async (input: Request | string, init?: RequestInit) => {
			const request = new Request(input, init);
			calls.push({ url: request.url, headers: request.headers });
			if (request.url.endsWith('/auth/refresh')) return refresh();
			return request.headers.get('authorization') === 'Bearer fresh'
				? json({ id: 1 })
				: json({ code: 'not_authenticated', detail: '' }, 401);
		});
	});
	afterEach(() => vi.unstubAllGlobals());

	it('uses a refresh token once when two requests need it together', async () => {
		refresh = () => json({ access_token: 'fresh', refresh_token: 'next', expires_in: 60 });
		const [a, b] = [jar({ maalem_rt: 'shared' }), jar({ maalem_rt: 'shared' })];
		const results = await Promise.all([
			createApi(a, 'fr').GET('/api/v1/me'),
			createApi(b, 'fr').GET('/api/v1/me')
		]);
		expect(results.map((r) => r.response.status)).toEqual([200, 200]);
		expect(calls.filter((c) => c.url.endsWith('/auth/refresh'))).toHaveLength(1);
		expect([a.get('maalem_rt'), b.get('maalem_rt')]).toEqual(['next', 'next']);
	});

	it.each([429, 503])('keeps the session when the API answers %i', async (status) => {
		refresh = () => json({}, status);
		const cookies = jar({ maalem_rt: `busy-${status}` });
		await createApi(cookies, 'fr').GET('/api/v1/me');
		expect(cookies.get('maalem_rt')).toBe(`busy-${status}`);
	});

	it('ends the session when the token is refused', async () => {
		refresh = () => json({ code: 'invalid_refresh_token', detail: '' }, 401);
		const cookies = jar({ maalem_rt: 'revoked' });
		await createApi(cookies, 'fr').GET('/api/v1/me');
		expect(cookies.get('maalem_rt')).toBeUndefined();
	});

	it("passes on the visitor's address, so sign-in limits count each person", async () => {
		refresh = () => json({ access_token: 'fresh', refresh_token: 'n', expires_in: 60 });
		await createApi(jar({ maalem_rt: 'addr' }), 'fr', '', '203.0.113.7').GET('/api/v1/me');
		expect(calls.map((c) => c.headers.get('x-forwarded-for'))).toEqual([
			'203.0.113.7',
			'203.0.113.7'
		]);
	});
});
