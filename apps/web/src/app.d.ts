// Types SvelteKit adds to every request: the signed-in user and the API client in `locals`.
import type { components } from '#lib/api/schema.ts';
import type { ApiClient } from '#lib/server/api.ts';
import type { Lang } from '#lib/i18n/index.ts';

declare global {
	namespace App {
		interface Error {
			code?: string;
		}
		interface Locals {
			lang: Lang;
			user: components['schemas']['MeOut'] | null;
			api: ApiClient;
		}
	}
}

export {};
