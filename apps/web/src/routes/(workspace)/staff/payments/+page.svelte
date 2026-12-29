<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { date, mad } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import Pager from '#lib/components/Pager.svelte';
	import FormDialog from '#lib/components/workspace/FormDialog.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import Tabs from '#lib/components/workspace/Tabs.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const tabs = $derived([
		{ value: 'requested', href: '?view=requested', label: t('staff.toTransfer') },
		{ value: 'refunds', href: '?view=refunds', label: t('staff.toRefund') },
		{ value: 'paid', href: '?view=paid', label: t('staff.transferred') },
		{ value: 'rejected', href: '?view=rejected', label: t('staff.refusedTransfers') }
	]);
</script>

<div class="page stack">
	<PageHead {t} title={t('staff.payments')} text={t('staff.paymentsText')} />
	<Tabs label={t('staff.payments')} {tabs} current={data.view} />
	<FormError {form} {t} />

	{#if data.payouts?.items.length}
		<ul class="list rows">
			{#each data.payouts.items as p (p.reference)}
				<li class="card">
					<div class="stack-sm">
						<span>
							<strong class="num">{mad(p.amount, data.lang)}</strong> ·
							<bdi>{p.provider_name}</bdi>
						</span>
						<span class="small">
							<bdi>{p.account_holder}</bdi> · <span class="num rib" dir="ltr">{p.rib}</span>
						</span>
						<span class="small muted num">
							{p.reference} · {date(p.processed_at ?? p.created_at, data.lang)}
						</span>
						{#if p.note}<span class="small muted" dir="auto">{p.note}</span>{/if}
					</div>
					{#if p.status === 'requested'}
						<div class="row">
							<FormDialog
								{t}
								action="paid"
								values={{ reference: p.reference }}
								label={t('staff.markPaid')}
								title={t('staff.markPaidTitle', { amount: mad(p.amount, data.lang) })}
								text={t('staff.markPaidText', { name: p.provider_name })}
								note={t('staff.bankRef')}
								tone="primary"
							/>
							<FormDialog
								{t}
								action="reject"
								values={{ reference: p.reference }}
								label={t('staff.refuse')}
								title={t('staff.refuseTransferTitle')}
								text={t('staff.refuseTransferText', { name: p.provider_name })}
								note={t('staff.noteToThem')}
								tone="danger"
							/>
						</div>
					{/if}
				</li>
			{/each}
		</ul>
	{:else if data.refunds?.items.length}
		<ul class="list rows">
			{#each data.refunds.items as r (r.id)}
				<li class="card">
					<div class="stack-sm">
						<span>
							<strong class="num">{mad(r.amount, data.lang)}</strong> · <bdi>{r.customer_name}</bdi>
						</span>
						<span class="small">
							<a class="num" href="/staff/bookings/{r.booking_reference}">{r.booking_reference}</a>
							· <span class="num">{r.payment_reference}</span> · {r.gateway}
						</span>
						<span class="small muted">
							{date(r.created_at, data.lang)}{#if r.reason}
								· <bdi>{r.reason}</bdi>{/if}
						</span>
					</div>
					<FormDialog
						{t}
						action="refunded"
						values={{ id: r.id }}
						label={t('staff.markRefunded')}
						title={t('staff.markRefundedTitle', { amount: mad(r.amount, data.lang) })}
						text={t('staff.markRefundedText', { name: r.customer_name })}
						note={t('staff.refundRef')}
						tone="primary"
					/>
				</li>
			{/each}
		</ul>
	{:else}
		<p class="card empty">{t('staff.nothing')}</p>
	{/if}
	<Pager page={data.page} count={(data.payouts ?? data.refunds)?.count ?? 0} size={50} {t} />
</div>

<style>
	.rib {
		letter-spacing: 0.04em;
		white-space: nowrap;
	}
</style>
