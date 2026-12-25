<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import CategoryIcon from '#lib/components/CategoryIcon.svelte';
	import ProviderCard from '#lib/components/ProviderCard.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<section class="hero">
	<div class="page stack">
		<img class="hero-mark" src="/mark.svg" alt="" />
		<h1>{t('home.title')}</h1>
		<p class="lead">{t('home.subtitle')}</p>
		<form class="search" action="/pros" method="get" role="search">
			<label class="visually-hidden" for="q">{t('search.keywords')}</label>
			<input id="q" name="q" placeholder={t('home.searchPlaceholder')} />
			<label class="visually-hidden" for="city">{t('search.city')}</label>
			<select id="city" name="city" value={data.user?.city ?? ''}>
				<option value="">{t('search.allCities')}</option>
				{#each data.cities as c (c.slug)}<option value={c.slug}>{c.name}</option>{/each}
			</select>
			<button class="btn">{t('home.searchButton')}</button>
		</form>
	</div>
</section>

<div class="page stack sections">
	<section class="stack">
		<h2>{t('home.cities')}</h2>
		<ul class="cities list">
			{#each data.cities as c (c.slug)}
				<li><a class="chip" href="/pros?city={c.slug}">{c.name}</a></li>
			{/each}
		</ul>
	</section>
	<section class="stack">
		<h2>{t('home.categories')}</h2>
		<ul class="categories list">
			{#each data.categories as category (category.slug)}
				<li>
					<a class="card card-link category" href="/pros?category={category.slug}">
						<span class="icon"><CategoryIcon icon={category.icon} size={26} /></span>
						<span>{category.name}</span>
					</a>
				</li>
			{/each}
		</ul>
	</section>

	{#if data.top.length}
		<section class="stack">
			<div class="spread">
				<h2>{t('home.topPros')}</h2>
				<a class="link" href="/pros">{t('common.seeAll')}</a>
			</div>
			<div class="grid">
				{#each data.top as provider (provider.slug)}
					<ProviderCard {provider} {t} />
				{/each}
			</div>
		</section>
	{/if}

	<section class="stack">
		<h2>{t('home.how')}</h2>
		<ol class="grid steps list">
			{#each [1, 2, 3] as step (step)}
				<li class="card">
					<span class="badge badge-info">{step}</span>
					<h3>{t(`home.step${step}`)}</h3>
					<p class="muted">{t(`home.step${step}Text`)}</p>
				</li>
			{/each}
		</ol>
	</section>

	<section class="card pro-cta stack-sm">
		<h2>{t('home.becomePro')}</h2>
		<p>{t('home.becomeProText')}</p>
		<a class="btn" href={data.user ? '/pro/onboarding' : '/register?next=/pro/onboarding'}>
			{t('home.becomeProCta')}
		</a>
	</section>
</div>

<style>
	.hero {
		position: relative;
		overflow: hidden;
		background: var(--blue-700);
		color: #fff;
		padding-block: 1.75rem 2.25rem;
	}
	@media (min-width: 640px) {
		.hero {
			padding-block: 2.5rem 3.5rem;
		}
	}
	/* The edge of a folding rule: a mark every 12px, a longer one every 60px. */
	.hero::after {
		content: '';
		position: absolute;
		inset-inline: 0;
		inset-block-end: 0;
		block-size: 18px;
		background:
			repeating-linear-gradient(90deg, var(--blue-900) 0 2px, transparent 2px 60px) 0 0 / 100% 12px
				no-repeat,
			repeating-linear-gradient(90deg, var(--blue-900) 0 2px, transparent 2px 12px) 0 0 / 100% 7px
				no-repeat,
			var(--rule-400);
	}
	.hero .page {
		position: relative;
	}
	.hero-mark {
		display: none;
	}
	@media (min-width: 1000px) {
		.hero-mark {
			display: block;
			position: absolute;
			inset-inline-end: -1rem;
			inset-block-start: -3.5rem;
			inline-size: 21rem;
		}
	}
	.lead {
		font-size: 1.1rem;
		opacity: 0.9;
		max-inline-size: 36rem;
	}
	.search {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		max-inline-size: 44rem;
	}
	.search input {
		flex: 1 1 16rem;
		border: 0;
	}
	.search select {
		flex: 1 1 10rem;
		border: 0;
		color: var(--ink-900);
		background-color: #fff;
	}
	.search .btn {
		background: var(--rule-400);
		color: var(--ink-900);
	}
	.search .btn:hover {
		background: var(--rule-300);
	}
	.cities {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}
	.chip {
		padding: 0.4rem 1rem;
		border-radius: 999px;
		border: 1px solid var(--gray-200);
		background: #fff;
		color: var(--ink-700);
		font-weight: 600;
		text-decoration: none;
	}
	.chip:hover {
		border-color: var(--blue-600);
		color: var(--blue-700);
	}
	.categories {
		grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
	}
	.category {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 0.4rem;
		text-align: center;
		font-weight: 600;
	}
	.icon {
		color: var(--blue-700);
		line-height: 0;
	}
	.pro-cta {
		background: var(--blue-50);
	}
</style>
