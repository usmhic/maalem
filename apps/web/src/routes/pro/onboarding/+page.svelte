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
	<form method="post" class="card stack">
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
</style>
