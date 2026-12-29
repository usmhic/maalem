<script lang="ts">
	import Banknote from '@lucide/svelte/icons/banknote';
	import CalendarCheck from '@lucide/svelte/icons/calendar-check';
	import CircleUserRound from '@lucide/svelte/icons/circle-user-round';
	import Clock from '@lucide/svelte/icons/clock';
	import Hammer from '@lucide/svelte/icons/hammer';
	import House from '@lucide/svelte/icons/house';
	import LayoutDashboard from '@lucide/svelte/icons/layout-dashboard';
	import MapPin from '@lucide/svelte/icons/map-pin';
	import Percent from '@lucide/svelte/icons/percent';
	import Scale from '@lucide/svelte/icons/scale';
	import Star from '@lucide/svelte/icons/star';
	import Users from '@lucide/svelte/icons/users';
	import Wrench from '@lucide/svelte/icons/wrench';
	import { translator } from '#lib/i18n/index.ts';
	import Shell, { type Section } from '#lib/components/workspace/Shell.svelte';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();
	const t = $derived(translator(data.lang));
	const s = $derived(data.stats);
	const sections = $derived<Section[]>([
		{ href: '/staff', label: t('staff.overview'), icon: LayoutDashboard },
		{
			href: '/staff/professionals',
			label: t('staff.professionals'),
			icon: Hammer,
			count: s.providers_pending
		},
		{ href: '/staff/people', label: t('staff.accounts'), icon: Users },
		{ href: '/staff/bookings', label: t('staff.bookings'), icon: CalendarCheck },
		{ href: '/staff/disputes', label: t('staff.disputes'), icon: Scale, count: s.open_disputes },
		{
			href: '/staff/payments',
			label: t('staff.payments'),
			icon: Banknote,
			count: s.payouts_requested + s.refunds_to_process
		},
		{ href: '/staff/reviews', label: t('staff.reviews'), icon: Star },
		{ href: '/staff/cities', label: t('staff.cities'), icon: MapPin },
		{ href: '/staff/categories', label: t('staff.categories'), icon: Wrench },
		{ href: '/staff/fees', label: t('staff.fees'), icon: Percent },
		{ href: '/staff/activity', label: t('staff.activity'), icon: Clock }
	]);
	const links = $derived<Section[]>([
		{ href: '/', label: t('workspace.site'), icon: House },
		{ href: '/account', label: t('nav.account'), icon: CircleUserRound }
	]);
</script>

<Shell {t} title={t('nav.staff')} {sections} {links}>{@render children()}</Shell>
