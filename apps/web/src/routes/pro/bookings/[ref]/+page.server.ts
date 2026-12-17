import { redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';

// Professionals and customers share the booking page; it adapts to the viewer's role.
export const load: PageServerLoad = ({ params }) => redirect(308, `/bookings/${params.ref}`);
