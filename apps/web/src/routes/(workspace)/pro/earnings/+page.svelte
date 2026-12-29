<script lang="ts">
	import { enhance } from '$app/forms';
	import { translator } from '#lib/i18n/index.ts';
	import { date, mad } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import Pager from '#lib/components/Pager.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const s = $derived(data.summary);
	const canRequest = $derived(s.payout_account_ready && s.available >= data.minimum);
</script>

<div class="page stack">
	<PageHead {t} title={t('pro.earnings')} />
	{#if form?.success}
		<p class="alert" role="status">{t('proArea.payoutRequested')}</p>
	{:else}
		<FormError {form} {t} />
	{/if}

	<section class="grid figures">
		{#each [['pro.available', s.available], ['pro.held', s.held], ['pro.payoutPending', s.payout_pending], ['pro.paidOut', s.paid_out]] as const as [key, value] (key)}
			<div class="card stack-sm">
				<span class="small muted">{t(key)}</span>
				<strong class="figure num">{mad(value, data.lang)}</strong>
			</div>
		{/each}
	</section>

	<section class="card stack-sm">
		{#if !s.payout_account_ready}
			<p class="alert alert-warn">
				<a href="/pro/profile#payout">{t('proArea.payoutAccountMissing')}</a>
			</p>
		{/if}
		<form method="post" action="?/payout" class="row" use:enhance>
			<button class="btn" disabled={!canRequest}>{t('pro.requestPayout')}</button>
			<span class="small muted">
				{t('pro.payoutMin', { amount: mad(data.minimum, data.lang) })}
			</span>
		</form>
	</section>

	<section class="card stack-sm">
		<h2>{t('pro.earningsList')}</h2>
		{#if data.earnings.items.length}
			<div class="scroll">
				<table class="small table-cards">
					<thead>
						<tr>
							<th scope="col">{t('common.date')}</th>
							<th scope="col">{t('bookings.reference')}</th>
							<th scope="col" class="end">{t('proArea.gross')}</th>
							<th scope="col" class="end">{t('pro.commission')}</th>
							<th scope="col" class="end">{t('pro.net')}</th>
							<th scope="col">{t('common.status')}</th>
						</tr>
					</thead>
					<tbody>
						{#each data.earnings.items as e (e.booking_reference)}
							<tr>
								<td class="num" data-label={t('common.date')}>{date(e.created_at, data.lang)}</td>
								<td data-label={t('bookings.reference')}>
									<a href="/pro/bookings/{e.booking_reference}">{e.booking_title}</a>
								</td>
								<td class="num end" data-label={t('proArea.gross')}>
									{mad(e.gross_amount, data.lang)}
								</td>
								<td class="num end" data-label={t('pro.commission')}>
									−{mad(e.commission, data.lang)}
								</td>
								<td class="num end" data-label={t('pro.net')}>
									<strong>{mad(e.amount, data.lang)}</strong>
								</td>
								<td data-label={t('common.status')}>
									<span>
										{t(`earningStatus.${e.status}`)}
										{#if e.status === 'held' && e.available_at}<br /><span class="muted num">
												{date(e.available_at, data.lang)}
											</span>{/if}
									</span>
								</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
			<Pager page={data.page} count={data.earnings.count} {t} />
		{:else}
			<p class="muted">{t('proArea.noEarnings')}</p>
		{/if}
	</section>

	<section class="card stack-sm">
		<h2>{t('pro.payouts')}</h2>
		{#if data.payouts.length}
			<ul class="list">
				{#each data.payouts as p (p.reference)}
					<li class="spread small">
						<span>
							<span class="num">{date(p.created_at, data.lang)}</span> · {p.reference} · RIB …{p.rib_last4}{#if p.note}<br
								/><span class="muted">{p.note}</span>{/if}
						</span>
						<span>
							<strong class="num">{mad(p.amount, data.lang)}</strong>
							<span
								class="badge"
								class:badge-success={p.status === 'paid'}
								class:badge-danger={p.status === 'rejected'}
							>
								{t(`payoutStatus.${p.status}`)}
							</span>
						</span>
					</li>
				{/each}
			</ul>
		{:else}
			<p class="muted">{t('proArea.noPayouts')}</p>
		{/if}
	</section>
</div>

<style>
	.figures {
		grid-template-columns: repeat(auto-fill, minmax(min(100%, 9rem), 1fr));
	}
	.figure {
		font-size: 1.4rem;
	}
	.scroll {
		overflow-x: auto;
	}
	.end {
		text-align: end;
	}
</style>
