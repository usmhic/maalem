// A booking, seen by its customer.
import { bookingActions, loadBooking } from '#lib/server/views/booking.ts';

export const load = loadBooking('');
export const actions = bookingActions;
