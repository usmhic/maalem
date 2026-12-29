<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { mad } from '#lib/format.ts';
	import ActivityList from '#lib/components/workspace/ActivityList.svelte';
	import DaysChart from '#lib/components/workspace/DaysChart.svelte';
	import Figure from '#lib/components/workspace/Figure.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const s = $derived(data.stats);
	const waiting = $derived(
		[
			{ key: 'staff.toReview', n: s.providers_pending, href: '/staff/professionals' },
			{ key: 'staff.openDisputes', n: s.open_disputes, href: '/staff/disputes' },
			{
				key: 'staff.toTransfer',
				n: s.payouts_requested,
				href: '/staff/payments',
				note: mad(s.payouts_requested_amount, data.lang)
			},
			{
				key: 'staff.toRefund',
				n: s.refunds_to_process,
				href: '/staff/payments?view=refunds'
			}
		].filter((item) => item.n)
	);
</script>

<div class="page stack sections">
	<PageHead {t} title={t('staff.overview')} />

	<section class="stack-sm">
		<h2>{t('staff.waiting')}</h2>
		{#if waiting.length}
			<div class="grid figures">
				{#each waiting as item (item.key)}
					<Figure label={t(item.key)} value={item.n} note={item.note} href={item.href} />
				{/each}
			</div>
		{:else}
			<p class="card empty">{t('staff.nothing')}</p>
		{/if}
	</section>

	<section class="stack-sm">
		<h2>{t('staff.lastDays')}</h2>
		<div class="grid figures">
			<Figure
				label={t('staff.bookings')}
				value={s.bookings_last_30_days}
				note={t('staff.ofWhichDone', { n: s.completed_last_30_days })}
			/>
			<Figure label={t('staff.volume')} value={mad(s.gross_volume_last_30_days, data.lang)} />
			<Figure label={t('staff.revenue')} value={mad(s.platform_revenue_last_30_days, data.lang)} />
			<Figure
				label={t('staff.newAccounts')}
				value={s.accounts_last_30_days}
				note={t('staff.accountsInAll', { n: s.accounts })}
			/>
		</div>
		<DaysChart {t} days={data.days} />
	</section>

	<section class="stack-sm">
		<div class="spread">
			<h2>{t('staff.activity')}</h2>
			<a class="link" href="/staff/activity">{t('common.seeAll')}</a>
		</div>
		<ActivityList {t} items={data.activity} />
	</section>
</div>

<style>
	.figures {
		gap: 0.75rem;
		grid-template-columns: repeat(auto-fit, minmax(min(100%, 9.5rem), 1fr));
	}
</style>
