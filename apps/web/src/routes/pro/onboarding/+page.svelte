<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import ProfileFields from '#lib/components/ProfileFields.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const values = $derived({
		display_name: data.user?.full_name ?? '',
		headline: '',
		bio: '',
		categories: [],
		districts: [],
		years_experience: 0,
		languages: [data.lang],
		accepts_consultations: false,
		consultation_price: 0,
		consultation_mode: 'on_site',
		consultation_duration_minutes: 30
	});
</script>

<div class="page stack narrow">
	<h1>{t('pro.onboardingTitle')}</h1>
	<p class="muted">{t('pro.onboardingIntro')}</p>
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
		<ProfileFields
			{t}
			{values}
			categories={data.categories}
			districts={data.districts}
			languages={data.languages}
		/>
		<button class="btn">{t('pro.create')}</button>
	</form>
</div>

<style>
	.narrow {
		max-inline-size: 48rem;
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
