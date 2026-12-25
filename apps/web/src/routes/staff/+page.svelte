<script lang="ts">
	import { enhance } from '$app/forms';
	import { translator } from '#lib/i18n/index.ts';
	import { date, dateTime, mad } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const s = $derived(data.stats);
	const figures = $derived([
		['staff.bookings', String(s.bookings_last_30_days)],
		['staff.completed', String(s.completed_last_30_days)],
		['staff.volume', mad(s.gross_volume_last_30_days, data.lang)],
		['staff.revenue', mad(s.platform_revenue_last_30_days, data.lang)],
		['staff.pendingProviders', String(s.providers_pending)],
		['staff.disputes', String(s.open_disputes)],
		['staff.payouts', `${s.payouts_requested} · ${mad(s.payouts_requested_amount, data.lang)}`]
	] as const);
</script>

<div class="page stack">
	<h1>{t('staff.title')}</h1>
	<FormError {form} {t} />

	<section class="stack-sm">
		<h2>{t('staff.stats')}</h2>
		<div class="grid figures">
			{#each figures as [key, value] (key)}
				<div class="card stack-sm">
					<span class="small muted">{t(key)}</span><strong class="num">{value}</strong>
				</div>
			{/each}
		</div>
	</section>

	<section class="stack-sm">
		<h2>{t('staffArea.providers')}</h2>
		<nav class="tabs" aria-label={t('staffArea.providers')}>
			{#each data.statuses as status (status)}
				<a
					href="?providers={status}"
					aria-current={data.providerStatus === status ? 'page' : undefined}
				>
					{t(`providerStatus.${status}`)}
				</a>
			{/each}
		</nav>
		{#if data.providers.length}
			<ul class="list">
				{#each data.providers as p (p.slug)}
					<li class="card stack-sm">
						<div class="spread">
							<strong>
								{p.display_name}{#if p.is_verified}
									<span class="badge badge-success">{t('common.verified')}</span>{/if}
							</strong>
							<span class="small muted">
								{t('staffArea.since', { date: date(p.created_at, data.lang) })}
							</span>
						</div>
						<span class="small">
							{p.categories.join(', ')} · {p.city} · {p.email} · <span dir="ltr">{p.phone}</span>
						</span>
						<span class="small muted">
							{t('common.jobs', { n: p.completed_jobs })} · ★ {p.rating_avg.toFixed(1)} ({p.rating_count})
						</span>
						<div class="row">
							{#if p.status === 'approved'}<a class="btn btn-secondary" href="/pros/{p.slug}">
									{t('proArea.viewPublic')}
								</a>{/if}
							{#if p.status !== 'approved'}
								<form method="post" action="?/approve" use:enhance>
									<input type="hidden" name="slug" value={p.slug} /><button class="btn">
										{t('staff.approve')}
									</button>
								</form>
							{/if}
							<form method="post" action="?/verify" use:enhance>
								<input type="hidden" name="slug" value={p.slug} />
								<input type="hidden" name="verified" value={String(!p.is_verified)} />
								<button class="btn btn-secondary">
									{p.is_verified ? t('staffArea.unverify') : t('staff.verify')}
								</button>
							</form>
							{#if p.status === 'pending' || p.status === 'approved'}
								<form method="post" action="?/setStatus" class="row" use:enhance>
									<input type="hidden" name="slug" value={p.slug} />
									<input
										type="hidden"
										name="status"
										value={p.status === 'pending' ? 'rejected' : 'suspended'}
									/>
									<input name="note" placeholder={t('staff.note')} aria-label={t('staff.note')} />
									<button class="btn btn-danger">
										{p.status === 'pending' ? t('staff.reject') : t('staffArea.suspend')}
									</button>
								</form>
							{/if}
						</div>
					</li>
				{/each}
			</ul>
		{:else}
			<p class="card empty">{t('staff.nothing')}</p>
		{/if}
	</section>

	<section class="stack-sm">
		<h2>{t('staff.disputes')}</h2>
		{#if data.disputes.length}
			<ul class="list">
				{#each data.disputes as d (d.id)}
					<li class="card stack-sm">
						<div class="spread">
							<a href="/bookings/{d.booking_reference}">
								<strong>{d.booking_reference}</strong> · {d.booking_title}
							</a>
							<span class="small muted num">{dateTime(d.created_at, data.lang)}</span>
						</div>
						<span class="small">
							{t(`disputeReasons.${d.reason}`)} · {t('staffArea.openedBy', {
								role: t(`staffArea.${d.opened_by_role}`)
							})} · <a href="/disputes/{d.id}">{t('bookings.viewDispute')}</a>
						</span>
						<p class="small" style="white-space: pre-line">{d.description}</p>
						<details>
							<summary>{t('staff.resolve')}</summary>
							<form method="post" action="?/resolve" class="stack-sm" use:enhance>
								<input type="hidden" name="id" value={d.id} />
								<div class="field">
									<label for="res-{d.id}">{t('disputes.resolution')}</label>
									<select id="res-{d.id}" name="resolution">
										<option value="release">{t('disputes.release')}</option>
										<option value="partial_refund">{t('disputes.partial_refund')}</option>
										<option value="full_refund">{t('disputes.full_refund')}</option>
									</select>
								</div>
								<div class="field">
									<label for="amt-{d.id}">{t('staff.refundAmount')}</label><input
										id="amt-{d.id}"
										name="refund_amount"
										inputmode="decimal"
									/>
								</div>
								<div class="field">
									<label for="note-{d.id}">{t('staff.note')}</label><textarea
										id="note-{d.id}"
										name="note"
										maxlength="2000"></textarea>
								</div>
								<button class="btn">{t('staff.resolve')}</button>
							</form>
						</details>
					</li>
				{/each}
			</ul>
		{:else}
			<p class="card empty">{t('staff.nothing')}</p>
		{/if}
	</section>

	<section class="stack-sm">
		<h2>{t('staff.payouts')}</h2>
		{#if data.payouts.length}
			<ul class="list">
				{#each data.payouts as p (p.reference)}
					<li class="card stack-sm">
						<div class="spread">
							<strong>
								{p.provider_name} · <span class="num">{mad(p.amount, data.lang)}</span>
							</strong>
							<span class="small muted num">{p.reference} · {date(p.created_at, data.lang)}</span>
						</div>
						<span class="small">
							{p.account_holder} · <span class="num" dir="ltr">{p.rib}</span>
						</span>
						<div class="row">
							<form method="post" action="?/payoutPaid" class="row" use:enhance>
								<input type="hidden" name="reference" value={p.reference} />
								<input
									name="note"
									placeholder={t('staffArea.bankRef')}
									aria-label={t('staffArea.bankRef')}
								/>
								<button class="btn">{t('staff.markPaid')}</button>
							</form>
							<form method="post" action="?/payoutReject" class="row" use:enhance>
								<input type="hidden" name="reference" value={p.reference} />
								<input name="note" placeholder={t('staff.note')} aria-label={t('staff.note')} />
								<button class="btn btn-danger">{t('staff.rejectPayout')}</button>
							</form>
						</div>
					</li>
				{/each}
			</ul>
		{:else}
			<p class="card empty">{t('staff.nothing')}</p>
		{/if}
	</section>
</div>

<style>
	.figures {
		grid-template-columns: repeat(auto-fill, minmax(min(100%, 9rem), 1fr));
	}
</style>
