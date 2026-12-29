<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import TradeFields from '#lib/components/TradeFields.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const values = $derived(form?.values ?? {});
</script>

<svelte:head><title>{t('pro.onboardingTitle')} · {t('meta.name')}</title></svelte:head>

<div class="page stack narrow">
	<h1>{t('pro.onboardingTitle')}</h1>
	<p class="muted">{t('pro.onboardingIntro')}</p>
	<ol class="steps list">
		{#each [1, 2, 3] as step (step)}
			<li aria-current={step === 1 ? 'step' : undefined}>
				<span class="num" aria-hidden="true">{step}</span>
				<span><strong>{t(`pro.step${step}`)}</strong><br />{t(`pro.step${step}Text`)}</span>
			</li>
		{/each}
	</ol>
	<FormError {form} {t} />
	<form method="get" class="card city-picker" data-sveltekit-noscroll>
		<div class="field">
			<label for="city">{t('pro.city')}</label>
			<select
				id="city"
				name="city"
				value={data.city}
				onchange={(event) => event.currentTarget.form?.requestSubmit()}
			>
				{#each data.cities as c (c.slug)}<option value={c.slug}>{c.name}</option>{/each}
			</select>
		</div>
		<noscript><button class="btn btn-secondary">{t('common.confirm')}</button></noscript>
	</form>
	<form method="post" class="card stack">
		<input type="hidden" name="city" value={data.city} />
		<div class="field">
			<label for="display_name">{t('pro.displayName')}</label>
			<input
				id="display_name"
				name="display_name"
				required
				minlength="2"
				maxlength="120"
				value={values.display_name ?? data.user?.full_name ?? ''}
			/>
		</div>
		<TradeFields {t} categories={data.categories} districts={data.districts} />
		<div class="field">
			<label for="headline">
				{t('pro.headline')} <span class="hint">({t('common.optional')})</span>
			</label>
			<input
				id="headline"
				name="headline"
				maxlength="160"
				placeholder={t('pro.headlineExample')}
				value={values.headline ?? ''}
			/>
		</div>
		<button class="btn">{t('pro.create')}</button>
	</form>
</div>

<style>
	.narrow {
		max-inline-size: 48rem;
	}
	.steps {
		grid-template-columns: repeat(auto-fit, minmax(13rem, 1fr));
		gap: 0.75rem 1.25rem;
		font-size: 0.9rem;
		color: var(--ink-500);
	}
	.steps li {
		display: flex;
		gap: 0.65rem;
	}
	.steps strong {
		color: var(--ink-900);
	}
	.steps .num {
		display: grid;
		place-items: center;
		flex: none;
		inline-size: 1.75rem;
		block-size: 1.75rem;
		border-radius: 50%;
		background: var(--blue-100);
		color: var(--blue-900);
		font-weight: 700;
	}
	.steps [aria-current] .num {
		background: var(--blue-700);
		color: #fff;
	}
	.city-picker {
		display: flex;
		align-items: end;
		gap: 0.75rem;
	}
	.city-picker .field {
		flex: 1;
	}
</style>
