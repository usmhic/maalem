// One dispute for staff: its messages, an answer and the decision.
import { formValues, perform, toCentimes } from '#lib/server/api.ts';
import { disputeActions, loadDispute } from '#lib/server/views/dispute.ts';
import type { Actions } from './$types';

const RESOLUTIONS = ['release', 'partial_refund', 'full_refund'] as const;

export const load = loadDispute('/staff');

export const actions: Actions = {
	...disputeActions,
	resolve: async ({ locals, params, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/disputes/{dispute_id}/resolve', {
				params: { path: { dispute_id: Number(params.id) } },
				body: {
					resolution: RESOLUTIONS.find((r) => r === v.resolution) ?? 'release',
					refund_amount: toCentimes(v.refund_amount) ?? 0,
					note: v.note ?? ''
				}
			})
		);
	}
};
