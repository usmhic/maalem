// One booking, and every action on it: paying, cancelling, confirming, reviewing, disputing, answering quotes, and the professional's accept, decline, start, complete and quote.
import { redirect } from '@sveltejs/kit';
import {
	failWith,
	formValues,
	perform as run,
	requireUser,
	toCentimes,
	unwrap
} from '#lib/server/api.ts';
import { localInputToIso } from '#lib/format.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params, url }) => {
	requireUser(locals, url);
	const booking = await unwrap(
		locals.api.GET('/api/v1/bookings/{reference}', { params: { path: { reference: params.ref } } })
	);
	return { booking, payment: url.searchParams.get('payment') };
};

const ref = (params: { ref: string }) => ({ params: { path: { reference: params.ref } } });

export const actions: Actions = {
	pay: async ({ locals, params }) => {
		const { data, error, response } = await locals.api.POST('/api/v1/bookings/{reference}/pay', {
			...ref(params),
			body: {}
		});
		if (!data) return failWith(response, error);
		redirect(303, data.checkout_url);
	},
	cancel: async ({ locals, params, request }) => {
		const { reason } = formValues(await request.formData());
		return run(
			locals.api.POST('/api/v1/bookings/{reference}/cancel', { ...ref(params), body: { reason } })
		);
	},
	confirm: async ({ locals, params }) =>
		run(locals.api.POST('/api/v1/bookings/{reference}/confirm-completion', ref(params))),
	review: async ({ locals, params, request }) => {
		const v = formValues(await request.formData());
		return run(
			locals.api.POST('/api/v1/bookings/{reference}/review', {
				...ref(params),
				body: { rating: Number(v.rating), comment: v.comment }
			})
		);
	},
	dispute: async ({ locals, params, request }) => {
		const v = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST(
			'/api/v1/bookings/{reference}/dispute',
			{
				...ref(params),
				body: { reason: v.reason as never, description: v.description }
			}
		);
		if (!data) return failWith(response, error);
		redirect(303, `/disputes/${data.id}`);
	},
	acceptQuote: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		const { data, error, response } = await locals.api.POST('/api/v1/quotes/{quote_id}/accept', {
			params: { path: { quote_id: Number(v.quote) } },
			body: { scheduled_start: localInputToIso(v.scheduled_start) }
		});
		if (!data) return failWith(response, error);
		redirect(303, `/bookings/${data.reference}`);
	},
	declineQuote: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return run(
			locals.api.POST('/api/v1/quotes/{quote_id}/decline', {
				params: { path: { quote_id: Number(v.quote) } }
			})
		);
	},
	// Professional actions
	accept: async ({ locals, params, request }) => {
		const v = formValues(await request.formData());
		return run(
			locals.api.POST('/api/v1/pro/bookings/{reference}/accept', {
				...ref(params),
				body: { amount: toCentimes(v.amount), note: v.note }
			})
		);
	},
	decline: async ({ locals, params, request }) => {
		const { reason } = formValues(await request.formData());
		return run(
			locals.api.POST('/api/v1/pro/bookings/{reference}/decline', {
				...ref(params),
				body: { reason }
			})
		);
	},
	start: async ({ locals, params }) =>
		run(locals.api.POST('/api/v1/pro/bookings/{reference}/start', ref(params))),
	complete: async ({ locals, params, request }) => {
		const { note } = formValues(await request.formData());
		return run(
			locals.api.POST('/api/v1/pro/bookings/{reference}/complete', {
				...ref(params),
				body: { note }
			})
		);
	},
	quote: async ({ locals, params, request }) => {
		const v = formValues(await request.formData());
		return run(
			locals.api.POST('/api/v1/pro/bookings/{reference}/quotes', {
				...ref(params),
				body: {
					title: v.title,
					description: v.description,
					amount: toCentimes(v.amount) ?? 0,
					estimated_duration_minutes: Number(v.duration) || 60,
					valid_days: Number(v.valid_days) || 7
				}
			})
		);
	}
};
