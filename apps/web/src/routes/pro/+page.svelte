<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { mad } from '#lib/format.ts';
	import BookingList from '#lib/components/BookingList.svelte';
	import Stars from '#lib/components/Stars.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const d = $derived(data.dashboard);
	const earnings = $derived(d.earnings as Record<string, number>);
	const checklist = $derived(Object.entries(d.profile_checklist as Record<string, boolean>));
	const todo = $derived(checklist.filter(([, done]) => !done));
	const CHECK_LINKS: Record<string, string> = {
		bio: '/pro/profile',
		avatar: '/pro/profile#avatar',
		services: '/pro/services',
		availability: '/pro/availability',
		portfolio: '/pro/profile#portfolio',
		payout_account: '/pro/profile#payout'
	};
	const stats = $derived([
		['pro.pendingRequests', d.pending_requests, '/pro/bookings?status=pending'],
		['pro.awaitingPayment', d.awaiting_payment, '/pro/bookings?scope=active'],
		['pro.upcoming', d.upcoming, '/pro/bookings?scope=active'],
		['pro.completed', d.completed, '/pro/bookings?scope=past'],
		['pro.openDisputes', d.open_disputes, '/pro/bookings?scope=active']
	] as const);
</script>

<div class="page stack">
	<div class="spread">
		<h1>{data.profile.display_name}</h1>
		{#if d.status === 'approved'}<a class="link" href="/pros/{data.profile.slug}">
				{t('proArea.viewPublic')} ›
			</a>{/if}
	</div>
	<p class="alert" class:alert-warn={d.status !== 'approved'} role="status">
		{t(`pro.status_${d.status}`)}
	</p>

	<section class="grid stats">
		{#each stats as [key, value, href] (key)}
			<a class="card card-link stack-sm" {href}>
				<span class="small muted">{t(key)}</span>
				<strong class="figure num">{value}</strong>
			</a>
		{/each}
		<div class="card stack-sm">
			<span class="small muted">{t('proArea.rating')}</span>
			<span>
				<Stars value={d.rating_avg} count={d.rating_count} newLabel={t('common.newPro')} />
			</span>
		</div>
	</section>

	<section class="grid stats">
		<a class="card card-link stack-sm" href="/pro/earnings">
			<span class="small muted">{t('pro.available')}</span>
			<strong class="figure num">{mad(earnings.available, data.lang)}</strong>
		</a>
		<a class="card card-link stack-sm" href="/pro/earnings">
			<span class="small muted">{t('pro.held')}</span>
			<strong class="figure num">{mad(earnings.held, data.lang)}</strong>
		</a>
	</section>

	{#if todo.length}
		<section class="card stack-sm">
			<h2>{t('pro.checklist')}</h2>
			<ul class="list todo">
				{#each checklist as [key, done] (key)}
					<li class="check">
						<span class="tick" class:done aria-hidden="true">{done ? '✓' : ''}</span>
						{#if done}<s class="muted">{t(`pro.check_${key}`)}</s>{:else}<a href={CHECK_LINKS[key]}>
								{t(`pro.check_${key}`)}
							</a>{/if}
					</li>
				{/each}
			</ul>
		</section>
	{/if}

	<section class="stack-sm">
		<div class="spread">
			<h2>{t('pro.pendingRequests')}</h2>
			<a class="link" href="/pro/bookings?status=pending">{t('common.seeAll')}</a>
		</div>
		<BookingList items={data.requests.slice(0, 5)} {t} base="/bookings" />
	</section>
</div>

<style>
	.stats {
		grid-template-columns: repeat(auto-fit, minmax(min(100%, 8.5rem), 1fr));
	}
	.todo {
		gap: 0;
	}
	.tick {
		display: grid;
		place-items: center;
		flex: none;
		inline-size: 1.4rem;
		block-size: 1.4rem;
		border: 2px solid var(--gray-300);
		border-radius: 50%;
		font-size: 0.8rem;
		font-weight: 700;
	}
	.tick.done {
		border-color: var(--green-100);
		background: var(--green-100);
		color: var(--green-700);
	}
	.list .check a {
		padding-block: 0.4rem;
	}
	.figure {
		font-size: 1.6rem;
	}
</style>
