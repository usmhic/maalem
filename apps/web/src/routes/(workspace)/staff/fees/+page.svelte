<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { mad, percent } from '#lib/format.ts';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const nameOf = (items: { slug: string; name: string }[], slug: string | null) =>
		items.find((item) => item.slug === slug)?.name;
	const rate = (share: string, fixed: number) =>
		[Number(share) && percent(share, data.lang), fixed && mad(fixed, data.lang)]
			.filter(Boolean)
			.join(' + ') || percent(0, data.lang);
</script>

<div class="page stack">
	<PageHead {t} title={t('staff.fees')} text={t('staff.feesText')}>
		{#if data.isAdmin}
			<a class="btn" href="/staff/fees/new">{t('staff.addFee')}</a>
		{/if}
	</PageHead>
	<ul class="list">
		{#each data.policies as p (p.id)}
			<li class="card stack-sm">
				<div class="spread">
					<span class="row">
						<strong dir="auto">{p.name}</strong>
						<span class={['badge', p.is_active && 'badge-success']}>
							{t(p.is_active ? 'staff.applies' : 'staff.paused')}
						</span>
					</span>
					{#if data.isAdmin}
						<a class="btn btn-secondary" href="/staff/fees/{p.id}">{t('common.edit')}</a>
					{/if}
				</div>
				<span class="small muted">
					{nameOf(data.cities, p.city) ?? t('staff.everyCity')} ·
					{nameOf(data.categories, p.category) ?? t('staff.everyCategory')} ·
					{p.booking_kind ? t(`kind.${p.booking_kind}`) : t('staff.everyKind')}
				</span>
				<dl class="summary">
					<dt>{t('staff.customerFee')}</dt>
					<dd>{rate(p.customer_fee_percent, p.customer_fee_fixed)}</dd>
					<dt>{t('staff.commission')}</dt>
					<dd>{rate(p.provider_commission_percent, p.provider_commission_fixed)}</dd>
				</dl>
			</li>
		{:else}
			<li class="card empty">{t('staff.noFee')}</li>
		{/each}
	</ul>
</div>
