// Adding a fee policy (`/staff/fees/new`) or changing one. Administrators only.
import { error as fail, redirect } from '@sveltejs/kit';
import { failWith, formValues, toCentimes, unwrap } from '#lib/server/api.ts';
import type { components } from '#lib/api/schema.ts';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params }) => {
	if (!locals.user?.roles.includes('admin')) fail(403, { message: 'Forbidden', code: 'forbidden' });
	const [policies, cities, categories] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/staff/fees')),
		unwrap(locals.api.GET('/api/v1/staff/cities')),
		unwrap(locals.api.GET('/api/v1/staff/categories'))
	]);
	const policy = policies.find((p) => String(p.id) === params.id);
	if (!policy && params.id !== 'new') fail(404, { message: 'Not found', code: 'not_found' });
	return { policy: policy ?? null, cities, categories };
};

const policyOf = (v: Record<string, string>) => {
	const percent = (name: string) => (v[name] || '0').replace(',', '.');
	const money = (name: string) => toCentimes(v[name]) ?? 0;
	const whole = (name: string, otherwise: number) =>
		v[name] ? Math.trunc(Number(v[name])) : otherwise;
	return {
		name: v.name,
		is_active: v.is_active === 'on',
		priority: whole('priority', 0),
		city: v.city || null,
		category: v.category || null,
		booking_kind:
			v.booking_kind === 'service' || v.booking_kind === 'consultation'
				? v.booking_kind
				: ('' as const),
		valid_from: v.valid_from || null,
		valid_until: v.valid_until || null,
		customer_fee_percent: percent('customer_fee_percent'),
		customer_fee_fixed: money('customer_fee_fixed'),
		customer_fee_min: money('customer_fee_min'),
		customer_fee_max: toCentimes(v.customer_fee_max),
		provider_commission_percent: percent('provider_commission_percent'),
		provider_commission_fixed: money('provider_commission_fixed'),
		free_cancellation_hours: whole('free_cancellation_hours', 24),
		late_cancellation_provider_percent: percent('late_cancellation_provider_percent'),
		dispute_window_hours: whole('dispute_window_hours', 48)
	} satisfies components['schemas']['FeePolicyIn'];
};

export const actions: Actions = {
	default: async ({ locals, params, request }) => {
		const body = policyOf(formValues(await request.formData()));
		const { data, error, response } =
			params.id === 'new'
				? await locals.api.POST('/api/v1/staff/fees', { body })
				: await locals.api.PUT('/api/v1/staff/fees/{policy_id}', {
						params: { path: { policy_id: Number(params.id) } },
						body
					});
		if (!data) return failWith(response, error, { policy: body });
		redirect(303, '/staff/fees');
	}
};
