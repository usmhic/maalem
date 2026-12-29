// A dispute, seen by the customer.
import { disputeActions, loadDispute } from '#lib/server/views/dispute.ts';

export const load = loadDispute('');
export const actions = disputeActions;
