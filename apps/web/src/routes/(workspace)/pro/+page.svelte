<script lang="ts">
	import { enhance } from '$app/forms';
	import { translator } from '#lib/i18n/index.ts';
	import { mad } from '#lib/format.ts';
	import BookingList from '#lib/components/BookingList.svelte';
	import FormError from '#lib/components/FormError.svelte';
	import Stars from '#lib/components/Stars.svelte';
	import Figure from '#lib/components/workspace/Figure.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import SetupSteps from '#lib/components/workspace/SetupSteps.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const d = $derived(data.dashboard);
	const earnings = $derived(d.earnings as Record<string, number>);
	const stats = $derived([
		['pro.pendingRequests', d.pending_requests, '/pro/bookings?status=pending'],
		['pro.awaitingPayment', d.awaiting_payment, '/pro/bookings?scope=active'],
		['pro.upcoming', d.upcoming, '/pro/bookings?scope=active'],
		['pro.completed', d.completed, '/pro/bookings?scope=past'],
		['pro.openDisputes', d.open_disputes, '/pro/bookings?scope=active']
	] as const);
</script>

<div class="page stack sections">
	<div class="stack">
		<PageHead {t} title={data.profile.display_name}>
			{#if d.status === 'approved'}
				<Stars value={d.rating_avg} count={d.rating_count} newLabel={t('common.newPro')} />
				<a class="link" href="/pros/{data.profile.slug}">{t('proArea.viewPublic')} ›</a>
			{/if}
		</PageHead>
		{#if d.status !== 'approved'}
			<div class="alert alert-warn stack-sm" role="status">
				<p>{t(`pro.status_${d.status}`)}</p>
				{#if d.status === 'rejected'}
					<form method="post" action="?/submit" class="row" use:enhance>
						<a class="btn btn-secondary" href="/pro/profile">{t('pro.correctProfile')}</a>
						<button class="btn">{t('pro.sendAgain')}</button>
					</form>
				{/if}
			</div>
		{/if}
		<FormError {form} {t} />
		<SetupSteps {t} checklist={d.profile_checklist as Record<string, boolean>} />
	</div>

	<section class="stack-sm">
		<div class="spread">
			<h2>{t('pro.pendingRequests')}</h2>
			<a class="link" href="/pro/bookings?status=pending">{t('common.seeAll')}</a>
		</div>
		{#if data.requests.length}
			<BookingList items={data.requests.slice(0, 5)} {t} base="/pro/bookings" />
		{:else}
			<p class="card empty">{t('pro.noRequests')}</p>
		{/if}
	</section>

	<section class="stack-sm">
		<h2>{t('pro.activity')}</h2>
		<div class="grid figures">
			{#each stats as [key, value, href] (key)}<Figure label={t(key)} {value} {href} />{/each}
			<Figure
				label={t('pro.available')}
				value={mad(earnings.available, data.lang)}
				href="/pro/earnings"
			/>
			<Figure label={t('pro.held')} value={mad(earnings.held, data.lang)} href="/pro/earnings" />
		</div>
	</section>
</div>

<style>
	.figures {
		gap: 0.75rem;
		grid-template-columns: repeat(auto-fill, minmax(min(100%, 9.5rem), 1fr));
	}
</style>
