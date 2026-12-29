<script lang="ts">
	import { enhance } from '$app/forms';
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	// After a refused save, what was typed.
	const p = $derived(form?.policy ?? data.policy);
	const money = (centimes: number | null | undefined) =>
		centimes === null || centimes === undefined ? '' : String(centimes / 100);
</script>

{#snippet field(name: string, label: string, value: string, hint = '')}
	<div class="field">
		<label for={name}>{label}</label>
		{#if hint}<span class="hint">{hint}</span>{/if}
		<input id={name} {name} inputmode="decimal" {value} />
	</div>
{/snippet}

<div class="page stack">
	<a class="link" href="/staff/fees">‹ {t('staff.fees')}</a>
	<PageHead {t} title={data.policy?.name ?? t('staff.addFee')} text={t('staff.feeText')} />
	<FormError {form} {t} />
	<form
		method="post"
		class="stack"
		use:enhance={() =>
			({ update }) =>
				update({ reset: false })}
	>
		<input type="hidden" name="valid_from" value={p?.valid_from ?? ''} />
		<input type="hidden" name="valid_until" value={p?.valid_until ?? ''} />
		<section class="card stack">
			<h2>{t('staff.feeWhere')}</h2>
			<div class="field">
				<label for="name">{t('staff.feeName')}</label>
				<input id="name" name="name" required minlength="2" maxlength="120" value={p?.name ?? ''} />
			</div>
			<div class="grid three">
				<div class="field">
					<label for="city">{t('search.city')}</label>
					<select id="city" name="city" value={p?.city ?? ''}>
						<option value="">{t('staff.everyCity')}</option>
						{#each data.cities as c (c.slug)}<option value={c.slug}>{c.name}</option>{/each}
					</select>
				</div>
				<div class="field">
					<label for="category">{t('staff.trade')}</label>
					<select id="category" name="category" value={p?.category ?? ''}>
						<option value="">{t('staff.everyCategory')}</option>
						{#each data.categories as c (c.slug)}<option value={c.slug}>{c.name}</option>{/each}
					</select>
				</div>
				<div class="field">
					<label for="kind">{t('staff.kind')}</label>
					<select id="kind" name="booking_kind" value={p?.booking_kind ?? ''}>
						<option value="">{t('staff.everyKind')}</option>
						<option value="service">{t('kind.service')}</option>
						<option value="consultation">{t('kind.consultation')}</option>
					</select>
				</div>
			</div>
			<label class="check">
				<input type="checkbox" name="is_active" checked={p?.is_active ?? true} />
				{t('staff.feeActive')}
			</label>
		</section>
		<section class="card stack">
			<h2>{t('staff.customerFee')}</h2>
			<p class="muted small">{t('staff.customerFeeText')}</p>
			<div class="grid three">
				{@render field('customer_fee_percent', t('staff.percent'), p?.customer_fee_percent ?? '5')}
				{@render field('customer_fee_fixed', t('staff.fixed'), money(p?.customer_fee_fixed ?? 0))}
				{@render field('customer_fee_min', t('staff.atLeast'), money(p?.customer_fee_min ?? 0))}
				{@render field('customer_fee_max', t('staff.atMost'), money(p?.customer_fee_max))}
			</div>
		</section>
		<section class="card stack">
			<h2>{t('staff.commission')}</h2>
			<p class="muted small">{t('staff.commissionText')}</p>
			<div class="grid three">
				{@render field(
					'provider_commission_percent',
					t('staff.percent'),
					p?.provider_commission_percent ?? '10'
				)}
				{@render field(
					'provider_commission_fixed',
					t('staff.fixed'),
					money(p?.provider_commission_fixed ?? 0)
				)}
			</div>
		</section>
		<section class="card stack">
			<h2>{t('staff.feeRules')}</h2>
			<div class="grid three">
				{@render field(
					'free_cancellation_hours',
					t('staff.freeHours'),
					String(p?.free_cancellation_hours ?? 24)
				)}
				{@render field(
					'late_cancellation_provider_percent',
					t('staff.latePercent'),
					p?.late_cancellation_provider_percent ?? '20'
				)}
				{@render field(
					'dispute_window_hours',
					t('staff.disputeHours'),
					String(p?.dispute_window_hours ?? 48)
				)}
				{@render field(
					'priority',
					t('staff.priority'),
					String(p?.priority ?? 0),
					t('staff.priorityText')
				)}
			</div>
		</section>
		<button class="btn">{t('common.save')}</button>
	</form>
</div>

<style>
	.three {
		grid-template-columns: repeat(auto-fit, minmax(min(100%, 13rem), 1fr));
	}
</style>
