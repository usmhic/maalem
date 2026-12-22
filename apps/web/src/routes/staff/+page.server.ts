// Staff back office: figures, professionals to review, disputes and payouts.
import { error } from '@sveltejs/kit';
import { formValues, perform, requireUser, toCentimes, unwrap } from '#lib/server/api.ts';
import type { components } from '#lib/api/schema.ts';
import type { Actions, PageServerLoad } from './$types';

type Resolution = components['schemas']['DisputeResolution'];
type ProviderStatus = 'pending' | 'approved' | 'suspended' | 'rejected';
const STATUSES: readonly ProviderStatus[] = ['pending', 'approved', 'suspended', 'rejected'];

export const load: PageServerLoad = async ({ locals, url }) => {
	const user = requireUser(locals, url);
	if (!user.roles.includes('staff')) error(403, { message: 'Forbidden', code: 'forbidden' });
	const requested = url.searchParams.get('providers') as ProviderStatus;
	const providerStatus = STATUSES.includes(requested) ? requested : 'pending';
	const [stats, providers, disputes, payouts] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/staff/stats')),
		unwrap(
			locals.api.GET('/api/v1/staff/providers', {
				params: { query: { status: providerStatus, page_size: 50 } }
			})
		),
		unwrap(locals.api.GET('/api/v1/staff/disputes')),
		unwrap(locals.api.GET('/api/v1/staff/payouts', { params: { query: { page_size: 50 } } }))
	]);
	return {
		stats,
		providers: providers.items,
		providerStatus,
		statuses: STATUSES,
		disputes,
		payouts: payouts.items
	};
};

const slug = (v: Record<string, string>) => ({ path: { slug: v.slug } });
const note = (v: Record<string, string>) => ({ note: v.note ?? '' });

export const actions: Actions = {
	approve: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(locals.api.POST('/api/v1/staff/providers/{slug}/approve', { params: slug(v) }));
	},
	setStatus: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		const status = v.status === 'suspended' ? 'suspended' : 'rejected';
		return perform(
			locals.api.POST('/api/v1/staff/providers/{slug}/status', {
				params: { ...slug(v), query: { status } },
				body: note(v)
			})
		);
	},
	verify: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/providers/{slug}/verify', {
				params: { ...slug(v), query: { verified: v.verified === 'true' } }
			})
		);
	},
	resolve: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		const resolution = (
			['full_refund', 'partial_refund', 'release'].includes(v.resolution) ? v.resolution : 'release'
		) as Resolution;
		return perform(
			locals.api.POST('/api/v1/staff/disputes/{dispute_id}/resolve', {
				params: { path: { dispute_id: Number(v.id) } },
				body: { resolution, refund_amount: toCentimes(v.refund_amount) ?? 0, note: v.note }
			})
		);
	},
	payoutPaid: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/payouts/{reference}/paid', {
				params: { path: { reference: v.reference } },
				body: note(v)
			})
		);
	},
	payoutReject: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/staff/payouts/{reference}/reject', {
				params: { path: { reference: v.reference } },
				body: note(v)
			})
		);
	}
};
