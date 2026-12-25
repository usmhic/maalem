// Asks for an email with a link to choose a new password.
import { failWith, formValues } from '#lib/server/api.ts';
import type { Actions } from './$types';

export const actions: Actions = {
	default: async ({ locals, request }) => {
		const { email } = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST('/api/v1/auth/password/forgot', {
			body: { email }
		});
		if (!data) return failWith(response, error, { email });
		return { sentTo: email };
	}
};
