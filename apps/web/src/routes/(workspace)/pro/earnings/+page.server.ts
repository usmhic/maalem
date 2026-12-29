// Professional's earnings, payouts and payout requests.
import { perform, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const page = Math.max(1, Number(url.searchParams.get('page')) || 1);
	const [summary, earnings, payouts, config] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/pro/earnings/summary')),
		unwrap(locals.api.GET('/api/v1/pro/earnings', { params: { query: { page } } })),
		unwrap(locals.api.GET('/api/v1/pro/payouts', { params: { query: { page_size: 10 } } })),
		unwrap(locals.api.GET('/api/v1/config'))
	]);
	return { summary, earnings, payouts: payouts.items, minimum: config.payout_minimum_amount, page };
};

export const actions: Actions = {
	payout: async ({ locals }) => perform(locals.api.POST('/api/v1/pro/payouts'))
};
