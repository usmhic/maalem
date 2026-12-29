<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import BookingList from '#lib/components/BookingList.svelte';
	import Pager from '#lib/components/Pager.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page stack">
	<h1>{t('bookings.title')}</h1>
	<nav class="tabs" aria-label={t('bookings.title')}>
		<a href="?scope=active" aria-current={data.scope === 'active' ? 'page' : undefined}>
			{t('bookings.active')}
		</a>
		<a href="?scope=past" aria-current={data.scope === 'past' ? 'page' : undefined}>
			{t('bookings.past')}
		</a>
	</nav>
	<BookingList items={data.bookings.items} {t} base="/bookings" />
	<Pager page={data.page} count={data.bookings.count} {t} />
</div>
