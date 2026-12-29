<script lang="ts">
	import { enhance } from '$app/forms';
	import { translator } from '#lib/i18n/index.ts';
	import { mad } from '#lib/format.ts';
	import CategoryIcon from '#lib/components/CategoryIcon.svelte';
	import FormError from '#lib/components/FormError.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const keep =
		() =>
		({ update }: { update: (o?: { reset?: boolean }) => Promise<void> }) =>
			update({ reset: false });
</script>

{#snippet fields(s?: (typeof data.services)[number])}
	<div class="field">
		<label for="title-{s?.id ?? 'new'}">{t('pro.serviceTitle')}</label>
		<input
			id="title-{s?.id ?? 'new'}"
			name="title"
			required
			maxlength="120"
			value={s?.title ?? ''}
		/>
	</div>
	<div class="field">
		<label for="desc-{s?.id ?? 'new'}">{t('pro.serviceDescription')}</label>
		<textarea id="desc-{s?.id ?? 'new'}" name="description" rows="2" maxlength="1000"
			>{s?.description ?? ''}</textarea
		>
	</div>
	<div class="grid three">
		<div class="field">
			<label for="unit-{s?.id ?? 'new'}">{t('pro.pricingUnit')}</label>
			<select id="unit-{s?.id ?? 'new'}" name="pricing_unit" value={s?.pricing_unit ?? 'fixed'}>
				{#each data.units as u (u)}<option value={u}>{t(`units.${u}`)}</option>{/each}
			</select>
		</div>
		<div class="field">
			<label for="price-{s?.id ?? 'new'}">{t('pro.price')}</label>
			<input
				id="price-{s?.id ?? 'new'}"
				name="price"
				inputmode="decimal"
				value={s?.price_amount != null ? s.price_amount / 100 : ''}
			/>
		</div>
		<div class="field">
			<label for="dur-{s?.id ?? 'new'}">{t('pro.duration')}</label>
			<input
				id="dur-{s?.id ?? 'new'}"
				name="duration"
				type="number"
				min="15"
				step="15"
				value={s?.estimated_duration_minutes ?? 60}
			/>
		</div>
	</div>
	<label class="check">
		<input type="checkbox" name="is_active" checked={s?.is_active ?? true} />
		{t('pro.active')}
	</label>
{/snippet}

<div class="page stack narrow">
	<PageHead {t} title={t('pro.services')} />
	<FormError {form} {t} />

	{#if data.services.length}
		<ul class="list">
			{#each data.services as s (s.id)}
				<li class="card stack-sm">
					<div class="spread">
						<strong class="row"><CategoryIcon icon={s.category.icon} size={18} />{s.title}</strong>
						<span class="badge" class:badge-success={s.is_active}>
							{s.is_active ? t('pro.active') : t('pro.hidden')}
						</span>
					</div>
					<span class="small muted">
						{s.category.name} ·
						{s.pricing_unit === 'on_quote'
							? t('units.on_quote')
							: `${mad(s.price_amount, data.lang)} ${s.pricing_unit === 'fixed' ? '' : t(`units.${s.pricing_unit}`)}`}
						· {t('common.minutes', { n: s.estimated_duration_minutes })}
					</span>
					<details>
						<summary>{t('common.edit')}</summary>
						<form method="post" action="?/update" class="stack-sm" use:enhance={keep}>
							<input type="hidden" name="id" value={s.id} />
							{@render fields(s)}
							<div class="row">
								<button class="btn">{t('common.save')}</button>
								<button class="btn btn-danger" formaction="?/remove" formnovalidate>
									{t('common.delete')}
								</button>
							</div>
						</form>
					</details>
				</li>
			{/each}
		</ul>
	{:else}
		<p class="card empty">{t('proArea.noServices')}</p>
	{/if}

	<form method="post" action="?/create" class="card stack" use:enhance>
		<h2>{t('pro.addService')}</h2>
		<div class="field">
			<label for="category">{t('book.category')}</label>
			<select id="category" name="category" required>
				{#each data.categories as c (c.slug)}<option value={c.slug}>{c.name}</option>{/each}
			</select>
		</div>
		{@render fields()}
		<button class="btn">{t('common.add')}</button>
	</form>
</div>

<style>
	.narrow > * {
		max-inline-size: 48rem;
	}
	.three {
		grid-template-columns: repeat(auto-fit, minmax(10rem, 1fr));
	}
</style>
