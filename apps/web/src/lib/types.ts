import type { components } from '#lib/api/schema.ts';

type S = components['schemas'];
export type ProviderCard = S['ProviderCardOut'];
export type ProviderDetail = S['ProviderDetailOut'];
export type BookingListItem = S['BookingListOut'];
export type BookingDetail = S['BookingDetailOut'];
export type Category = S['CategoryOut'];
export type District = S['DistrictOut'];

/** Shape returned by `failWith` in form actions. */
export interface FormFailure {
	error?: string;
	detail?: string;
	fields?: Record<string, string>;
	success?: boolean;
	[key: string]: unknown;
}
