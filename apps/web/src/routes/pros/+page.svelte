<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import ProviderCard from '#lib/components/ProviderCard.svelte';
	import Pager from '#lib/components/Pager.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const f = $derived(data.filters);
</script>

<div class="page stack">
	<h1>{t('search.title')}</h1>
	<form class="card filters" method="get" data-sveltekit-keepfocus>
		<div class="field">
			<label for="q">{t('search.keywords')}</label>
			<input id="q" name="q" value={f.q ?? ''} placeholder={t('home.searchPlaceholder')} />
		</div>
		<div class="field">
			<label for="category">{t('search.category')}</label>
			<select id="category" name="category" value={f.category ?? ''}>
				<option value="">{t('search.allCategories')}</option>
				{#each data.categories as c (c.slug)}<option value={c.slug}>{c.name}</option>{/each}
			</select>
		</div>
		<div class="field">
			<label for="city">{t('search.city')}</label>
			<select
				id="city"
				name="city"
				value={f.city ?? ''}
				onchange={(event) => {
					// The districts belong to the city: reload them for the new one.
					const form = event.currentTarget.form;
					const district = form?.elements.namedItem('district');
					if (district instanceof HTMLSelectElement) district.value = '';
					form?.requestSubmit();
				}}
			>
				<option value="">{t('search.allCities')}</option>
				{#each data.cities as c (c.slug)}<option value={c.slug}>{c.name}</option>{/each}
			</select>
		</div>
		{#if data.districts.length}
			<div class="field">
				<label for="district">{t('search.district')}</label>
				<select id="district" name="district" value={f.district ?? ''}>
					<option value="">{t('search.allDistricts')}</option>
					{#each data.districts as d (d.slug)}<option value={d.slug}>{d.name}</option>{/each}
				</select>
			</div>
		{/if}
		<div class="field">
			<label for="sort">{t('search.sort')}</label>
			<select id="sort" name="sort" value={f.sort}>
				<option value="recommended">{t('search.sortRecommended')}</option>
				<option value="rating">{t('search.sortRating')}</option>
				<option value="price">{t('search.sortPrice')}</option>
				<option value="reviews">{t('search.sortReviews')}</option>
				<option value="newest">{t('search.sortNewest')}</option>
			</select>
		</div>
		<details class="more">
			<summary>{t('search.apply')}…</summary>
			<div class="grid">
				<div class="field">
					<label for="min_rating">{t('search.minRating')}</label>
					<select id="min_rating" name="min_rating" value={String(f.min_rating ?? '')}>
						<option value="">—</option>
						<option value="3">3+</option>
						<option value="4">4+</option>
						<option value="4.5">4.5+</option>
					</select>
				</div>
				<div class="field">
					<label for="max_price">{t('search.maxPrice')}</label>
					<input
						id="max_price"
						name="max_price"
						type="number"
						min="0"
						inputmode="numeric"
						value={f.max_price ?? ''}
					/>
				</div>
				<div class="field">
					<label for="available_on">{t('search.availableOn')}</label>
					<input id="available_on" name="available_on" type="date" value={f.available_on ?? ''} />
				</div>
				<label class="check">
					<input type="checkbox" name="consultations" checked={!!f.consultations} />
					{t('search.consultations')}
				</label>
				<label class="check">
					<input type="checkbox" name="verified" checked={!!f.verified} />
					{t('search.verified')}
				</label>
			</div>
		</details>
		<button class="btn">{t('search.apply')}</button>
	</form>

	<p class="muted">{t('search.results', { n: data.results.count })}</p>
	{#if data.results.items.length}
		<div class="grid">
			{#each data.results.items as provider (provider.slug)}
				<ProviderCard {provider} {t} />
			{/each}
		</div>
		<Pager page={f.page} count={data.results.count} {t} />
	{:else}
		<p class="card empty">{t('search.empty')}</p>
	{/if}
</div>

<style>
	.filters {
		display: grid;
		gap: 0.75rem;
		grid-template-columns: repeat(auto-fit, minmax(min(100%, 180px), 1fr));
		align-items: end;
	}
	.more {
		grid-column: 1 / -1;
	}
	.more .grid {
		margin-block-start: 0.75rem;
	}
</style>
