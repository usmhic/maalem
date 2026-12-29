// Professional's services: adding, editing and removing them.
import { formValues, perform, toCentimes, unwrap } from '#lib/server/api.ts';
import type { components } from '#lib/api/schema.ts';
import type { Actions, PageServerLoad } from './$types';

type Unit = components['schemas']['ServiceIn']['pricing_unit'];
const UNITS: readonly Unit[] = ['fixed', 'hourly', 'per_sqm', 'on_quote'];

export const load: PageServerLoad = async ({ locals }) => {
	const [services, profile] = await Promise.all([
		unwrap(locals.api.GET('/api/v1/pro/services')),
		unwrap(locals.api.GET('/api/v1/pro/profile'))
	]);
	return { services, categories: profile.categories, units: UNITS };
};

function fields(v: Record<string, string>) {
	const unit = (UNITS.includes(v.pricing_unit as Unit) ? v.pricing_unit : 'fixed') as Unit;
	return {
		title: v.title,
		description: v.description,
		pricing_unit: unit,
		price_amount: unit === 'on_quote' ? null : toCentimes(v.price),
		estimated_duration_minutes: Math.max(15, Number(v.duration) || 60),
		is_active: v.is_active === 'on'
	};
}

const id = (v: Record<string, string>) => ({ params: { path: { service_id: Number(v.id) } } });

export const actions: Actions = {
	create: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.POST('/api/v1/pro/services', { body: { ...fields(v), category: v.category } })
		);
	},
	update: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(
			locals.api.PATCH('/api/v1/pro/services/{service_id}', { ...id(v), body: fields(v) })
		);
	},
	remove: async ({ locals, request }) => {
		const v = formValues(await request.formData());
		return perform(locals.api.DELETE('/api/v1/pro/services/{service_id}', id(v)));
	}
};
