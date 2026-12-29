// A dispute, seen by the professional.
import { disputeActions, loadDispute } from '#lib/server/views/dispute.ts';

export const load = loadDispute('/pro');
export const actions = disputeActions;
