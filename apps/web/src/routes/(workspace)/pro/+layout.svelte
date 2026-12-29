<script lang="ts">
	import Bell from '@lucide/svelte/icons/bell';
	import CircleUserRound from '@lucide/svelte/icons/circle-user-round';
	import Clock from '@lucide/svelte/icons/clock';
	import House from '@lucide/svelte/icons/house';
	import IdCard from '@lucide/svelte/icons/id-card';
	import Inbox from '@lucide/svelte/icons/inbox';
	import LayoutDashboard from '@lucide/svelte/icons/layout-dashboard';
	import MessageSquare from '@lucide/svelte/icons/message-square';
	import Star from '@lucide/svelte/icons/star';
	import Wallet from '@lucide/svelte/icons/wallet';
	import Wrench from '@lucide/svelte/icons/wrench';
	import { translator } from '#lib/i18n/index.ts';
	import Shell, { type Section } from '#lib/components/workspace/Shell.svelte';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();
	const t = $derived(translator(data.lang));
	const sections = $derived<Section[]>([
		{ href: '/pro', label: t('pro.dashboard'), icon: LayoutDashboard },
		{
			href: '/pro/bookings',
			label: t('pro.bookings'),
			icon: Inbox,
			count: data.dashboard.pending_requests
		},
		{
			href: '/pro/messages',
			label: t('nav.messages'),
			icon: MessageSquare,
			count: data.unreadMessages
		},
		{ href: '/pro/services', label: t('pro.services'), icon: Wrench },
		{ href: '/pro/availability', label: t('pro.availability'), icon: Clock },
		{ href: '/pro/profile', label: t('pro.profile'), icon: IdCard },
		{ href: '/pro/earnings', label: t('pro.earnings'), icon: Wallet },
		{ href: '/pro/reviews', label: t('pro.reviews'), icon: Star }
	]);
	const links = $derived<Section[]>([
		{ href: '/pro/notifications', label: t('nav.notifications'), icon: Bell, count: data.unread },
		{ href: '/', label: t('workspace.site'), icon: House },
		{ href: '/account', label: t('nav.account'), icon: CircleUserRound }
	]);
</script>

<Shell {t} title={t('nav.pro')} {sections} {links}>{@render children()}</Shell>
