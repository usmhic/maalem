// Money staff move by hand: transfers professionals asked for, and refunds the gateway cannot make.
import { filterValue, formValues, pageNumber, perform, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

const PAYOUTS = ['requested', 'paid', 'rejected'] as const;

export const load: PageServerLoad = async ({ locals, url }) => {
	const page = pageNumber(url);
	if (url.searchParams.get('view') === 'refunds') {
		const refunds = await unwrap(
			locals.api.GET('/api/v1/staff/refunds', { params: { query: { page } } })
		);
		return { page, view: 'refunds', refunds, payouts: null };
	}
	const view = filterValue(url, 'view', PAYOUTS) ?? 'requested';
	const payouts = await unwrap(
		locals.api.GET('/api/v1/staff/payouts', { params: { query: { page, status: view } } })
	);
	return { page, view, payouts, refunds: null };
};

const payout = (v: Record<string, string>) => ({
	params: { path: { reference: v.reference } },
	body: { note: v.note ?? '' }
});

export const actions: Actions = {
	paid: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(locals.api.POST('/api/v1/staff/payouts/{reference}/paid', payout(v)));
	},
	reject: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(locals.api.POST('/api/v1/staff/payouts/{reference}/reject', payout(v)));
	},
	refunded: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/refunds/{refund_id}/done', {
				params: { path: { refund_id: Number(v.id) } },
				body: { note: v.note ?? '' }
			})
		);
	}
};
