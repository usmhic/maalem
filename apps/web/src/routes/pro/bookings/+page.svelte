<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import BookingList from '#lib/components/BookingList.svelte';
	import Pager from '#lib/components/Pager.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const tabs = [
		['pending', '?status=pending', 'proArea.filterPending'],
		['active', '?scope=active', 'bookings.active'],
		['past', '?scope=past', 'bookings.past']
	] as const;
</script>

<div class="page stack">
	<h1>{t('pro.bookings')}</h1>
	<nav class="tabs" aria-label={t('pro.bookings')}>
		{#each tabs as [key, href, label] (key)}
			<a {href} aria-current={data.tab === key ? 'page' : undefined}>{t(label)}</a>
		{/each}
	</nav>
	<BookingList items={data.bookings.items} {t} base="/bookings" />
	<Pager page={data.page} count={data.bookings.count} {t} />
</div>
