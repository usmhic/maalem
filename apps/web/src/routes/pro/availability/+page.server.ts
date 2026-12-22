// Professional's weekly hours and time off.
import { fail } from '@sveltejs/kit';
import { formValues, perform, unwrap } from '#lib/server/api.ts';
import { localInputToIso } from '#lib/format.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const [rules, timeOff] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/pro/availability')),
		unwrap(locals.api.GET('/api/v1/pro/time-off'))
	]);
	return { rules, timeOff };
};

export const actions: Actions = {
	hours: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		const rules = [];
		for (let weekday = 0; weekday < 7; weekday++) {
			for (let i = 0; i < 3; i++) {
				const start_time = v[`d${weekday}s${i}`];
				const end_time = v[`d${weekday}e${i}`];
				if (start_time && end_time) rules.push({ weekday, start_time, end_time });
			}
		}
		return perform(locals.api.PUT('/api/v1/pro/availability', { body: { rules } }));
	},
	addTimeOff: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		if (!v.starts_at || !v.ends_at)
			return fail(400, { error: 'validation_error', detail: '', fields: {} });
		return perform(
			locals.api.POST('/api/v1/pro/time-off', {
				body: {
					starts_at: localInputToIso(v.starts_at),
					ends_at: localInputToIso(v.ends_at),
					reason: v.reason
				}
			})
		);
	},
	removeTimeOff: async ({ locals, request }) => {
		const { id } = formValues(await request.formData());
		return perform(
			locals.api.DELETE('/api/v1/pro/time-off/{time_off_id}', {
				params: { path: { time_off_id: Number(id) } }
			})
		);
	}
};
