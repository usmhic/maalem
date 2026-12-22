// Environment variables the server reads at runtime (see docs/configuration.md).
import { defineEnvVars } from '@sveltejs/kit/env';

export const variables = defineEnvVars({
	API_URL: {
		description:
			'Base URL of the Maalem API, reachable from the web server (e.g. http://api:8000).',
		schema: (value) => (value || 'http://localhost:8000').replace(/\/$/, '')
	}
});
