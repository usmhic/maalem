/**
 * Book a plumber in Tangier through the Maalem API, the way a third-party app would:
 * sign in, search, read the professional's prices and free slots, get a price
 * estimate, then send the booking request.
 *
 *   MAALEM_API_URL=http://localhost:8080 pnpm start
 *
 * It signs in as a demo customer, so the API needs the demo data
 * (`python manage.py seed_demo`). Every run creates one new pending request.
 */
import createClient from 'openapi-fetch';
import type { paths } from './schema.d.ts';

const baseUrl = (process.env.MAALEM_API_URL ?? 'http://localhost:8080').replace(/\/$/, '');
const email = process.env.MAALEM_EMAIL ?? 'omar@demo.maalem.ma';
const password = process.env.MAALEM_PASSWORD ?? 'maalem-demo';

const api = createClient<paths>({ baseUrl, headers: { 'Accept-Language': 'fr' } });

/** Stop with the API's error message (every error has the same shape). */
function fail(step: string, error: unknown): never {
	const detail = (error as { detail?: string } | undefined)?.detail ?? JSON.stringify(error);
	console.error(`${step} failed: ${detail}`);
	process.exit(1);
}

const mad = (centimes: number) => `${(centimes / 100).toFixed(2)} MAD`;

// 1. Sign in. The response carries a short-lived access token and a refresh token.
const login = await api.POST('/api/v1/auth/login', { body: { email, password } });
if (!login.data) fail('Sign-in', login.error);
const auth = { Authorization: `Bearer ${login.data.access_token}` };
console.log(`Signed in as ${login.data.user.full_name}.`);

// 2. Find plumbers, best rated first.
const search = await api.GET('/api/v1/providers', {
	params: { query: { category: 'plomberie', sort: 'rating' } },
});
if (!search.data) fail('Search', search.error);
const card = search.data.items[0];
if (!card) fail('Search', { detail: 'no plumber found' });
console.log(`Found ${search.data.count} plumber(s); picking ${card.display_name}.`);

// 3. Read the professional's services and pick one with a fixed price.
const detail = await api.GET('/api/v1/providers/{slug}', { params: { path: { slug: card.slug } } });
if (!detail.data) fail('Profile', detail.error);
const provider = detail.data;
const service = provider.services.find((s) => s.is_active && s.pricing_unit === 'fixed');
if (!service) fail('Services', { detail: 'no fixed-price service' });
console.log(`Service: ${service.title}, ${mad(service.price_amount ?? 0)}.`);

// 4. The first free slot in the next two weeks (times are ISO 8601 with their offset).
const availability = await api.GET('/api/v1/providers/{slug}/availability', {
	params: { path: { slug: provider.slug }, query: { kind: 'service', service_id: service.id, days: 14 } },
});
if (!availability.data) fail('Availability', availability.error);
const slot = availability.data.flatMap((day) => day.slots)[0];
if (!slot) fail('Availability', { detail: 'no free slot in the next two weeks' });
const district = provider.districts[0]?.slug;
if (!district) fail('Districts', { detail: 'the professional lists no district' });

const draft = {
	provider: provider.slug,
	kind: 'service' as const,
	service_id: service.id,
	quantity: 1,
	consultation_mode: '' as const,
	scheduled_start: slot,
	district,
	address_line: '12 rue de la Liberté',
	address_details: '2e étage',
	description: 'Le robinet de la cuisine fuit depuis hier soir.',
};

// 5. What the customer will pay: the professional's price plus the service fee.
const estimate = await api.POST('/api/v1/bookings/estimate', { body: draft, headers: auth });
if (!estimate.data) fail('Estimate', estimate.error);
const { fees } = estimate.data;
console.log(
	`Estimate: ${mad(fees.base_amount ?? 0)} + ${mad(fees.customer_fee ?? 0)} fee = ${mad(fees.total_amount ?? 0)}.`,
);

// 6. Send the request. The professional has a set time to accept it; the
//    customer pays once it is accepted (POST /bookings/{reference}/pay).
const booking = await api.POST('/api/v1/bookings', { body: draft, headers: auth });
if (!booking.data) fail('Booking', booking.error);
console.log(
	`Booked ${booking.data.reference} for ${new Date(slot).toLocaleString('fr-MA', { timeZone: 'Africa/Casablanca' })}: ${booking.data.status}.`,
);
