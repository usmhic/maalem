<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { dateTime, mad } from '#lib/format.ts';
	import Pager from '#lib/components/Pager.svelte';
	import StatusBadge from '#lib/components/StatusBadge.svelte';
	import Filters from '#lib/components/workspace/Filters.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page stack">
	<PageHead {t} title={t('staff.bookings')} text={t('staff.bookingsText')} />
	<Filters
		{t}
		search={t('staff.searchBookings')}
		choices={[
			{
				name: 'status',
				label: t('common.status'),
				options: data.statuses.map((value) => ({ value, label: t(`status.${value}`) }))
			}
		]}
	/>
	{#if data.bookings.items.length}
		<ul class="list">
			{#each data.bookings.items as b (b.reference)}
				<li>
					<a class="card card-link stack-sm" href="/staff/bookings/{b.reference}">
						<div class="spread">
							<strong dir="auto">{b.title}</strong>
							<StatusBadge status={b.status} {t} />
						</div>
						<span class="small">
							{b.customer_name} → {b.provider_name} · {b.category} · {b.city}
						</span>
						<div class="spread small">
							<span class="num">{dateTime(b.scheduled_start, data.lang)}</span>
							<span class="muted num">
								{b.reference}{b.base_amount === null ? '' : ` · ${mad(b.base_amount, data.lang)}`}
							</span>
						</div>
					</a>
				</li>
			{/each}
		</ul>
		<Pager page={data.page} count={data.bookings.count} size={50} {t} />
	{:else}
		<p class="card empty">{t('workspace.noMatch')}</p>
	{/if}
</div>
