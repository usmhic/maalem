// Booking a professional: free slots, price estimate and the booking request.
import { error, redirect } from '@sveltejs/kit';
import { failWith, formValues, unwrap } from '#lib/server/api.ts';
import type { Actions, PageServerLoad } from './$types';

function parse(url: URL) {
	const q = url.searchParams;
	const kind: 'service' | 'consultation' =
		q.get('kind') === 'consultation' ? 'consultation' : 'service';
	return {
		kind,
		serviceId: Number(q.get('service')) || undefined,
		category: q.get('category') || undefined,
		quantity: Math.min(500, Math.max(1, Number(q.get('quantity')) || 1)),
		start: /^\d{4}-\d{2}-\d{2}$/.test(q.get('start') ?? '')
			? (q.get('start') as string)
			: undefined,
		slot: q.get('slot') || undefined
	};
}

export const load: PageServerLoad = async ({ locals, params, url }) => {
	const choice = parse(url);
	const provider = await unwrap(
		locals.api.GET('/api/v1/providers/{slug}', { params: { path: { slug: params.slug } } })
	);
	const service = provider.services.find((s) => s.id === choice.serviceId) ?? null;
	if (choice.kind === 'service' && !service) error(404, 'Unknown service');
	if (choice.kind === 'consultation' && !provider.accepts_consultations)
		error(404, 'No consultations');
	const category = choice.category ?? provider.categories[0]?.slug;

	const days = await unwrap(
		locals.api.GET('/api/v1/providers/{slug}/availability', {
			params: {
				path: { slug: params.slug },
				query: {
					kind: choice.kind,
					service_id: service?.id,
					quantity: choice.quantity,
					start: choice.start,
					days: 7
				}
			}
		})
	);

	let estimate = null;
	if (locals.user && choice.slot) {
		const { data } = await locals.api.POST('/api/v1/bookings/estimate', {
			body: {
				provider: params.slug,
				kind: choice.kind,
				service_id: service?.id ?? null,
				category: choice.kind === 'consultation' ? category : null,
				quantity: choice.quantity,
				scheduled_start: choice.slot
			}
		});
		estimate = data ?? null;
	}
	const districts = await unwrap(
		locals.api.GET('/api/v1/cities/{slug}/districts', {
			params: { path: { slug: provider.city.slug } }
		})
	);
	return { provider, service, choice: { ...choice, category }, days, estimate, districts };
};

export const actions: Actions = {
	default: async ({ locals, params, request, url }) => {
		if (!locals.user) redirect(303, `/login?next=${encodeURIComponent(url.pathname + url.search)}`);
		const choice = parse(url);
		const v = formValues(await request.formData());
		const {
			data,
			error: body,
			response
		} = await locals.api.POST('/api/v1/bookings', {
			body: {
				provider: params.slug,
				kind: choice.kind,
				service_id: choice.serviceId ?? null,
				category: choice.kind === 'consultation' ? v.category || null : null,
				quantity: choice.quantity,
				scheduled_start: v.scheduled_start,
				district: v.district,
				address_line: v.address_line,
				address_details: v.address_details,
				description: v.description,
				consultation_mode: (v.consultation_mode as 'on_site' | 'remote' | '') || ''
			}
		});
		if (!data) return failWith(response, body);
		redirect(303, `/bookings/${data.reference}`);
	}
};
