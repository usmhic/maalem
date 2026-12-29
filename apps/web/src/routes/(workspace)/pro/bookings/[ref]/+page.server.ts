// A booking, seen by its professional.
import { bookingActions, loadBooking } from '#lib/server/views/booking.ts';

export const load = loadBooking('/pro');
export const actions = bookingActions;
