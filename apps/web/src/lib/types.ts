import type { components } from '#lib/api/schema.ts';

type S = components['schemas'];
export type ProviderCard = S['ProviderCardOut'];
export type ProviderDetail = S['ProviderDetailOut'];
export type BookingListItem = S['BookingListOut'];
export type BookingDetail = S['BookingDetailOut'];
export type Category = S['CategoryOut'];
export type District = S['DistrictOut'];
export type Dispute = S['DisputeOut'];
export type Conversation = S['ConversationOut'];
export type Message = S['MessageOut'];
export type Notification = S['NotificationOut'];
export type StaffDay = S['DayOut'];
export type StaffAction = S['StaffActionOut'];

/** Shape returned by `failWith` in form actions. */
export interface FormFailure {
	error?: string;
	detail?: string;
	fields?: Record<string, string>;
	success?: boolean;
	[key: string]: unknown;
}
