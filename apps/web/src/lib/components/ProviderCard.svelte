<script lang="ts">
	import { mad } from '#lib/format.ts';
	import CategoryIcon from '#lib/components/CategoryIcon.svelte';
	import type { Translator } from '#lib/i18n/index.ts';
	import type { ProviderCard } from '#lib/types.ts';
	import Stars from './Stars.svelte';

	let { provider, t }: { provider: ProviderCard; t: Translator } = $props();
</script>

<a class="card card-link stack-sm" href="/pros/{provider.slug}">
	<div class="who">
		{#if provider.avatar_url}
			<img class="avatar" src={provider.avatar_url} alt="" loading="lazy" />
		{:else}
			<span class="avatar" aria-hidden="true">{provider.display_name.slice(0, 1)}</span>
		{/if}
		<div class="stack-sm tight">
			<div class="name">
				<strong>{provider.display_name}</strong>
				{#if provider.is_verified}<span class="badge badge-success">
						✓ {t('common.verified')}
					</span>{/if}
			</div>
			<div>
				<Stars
					value={provider.rating_avg}
					count={provider.rating_count}
					newLabel={t('common.newPro')}
				/>
			</div>
		</div>
	</div>
	{#if provider.headline}<p class="small" dir="auto">{provider.headline}</p>{/if}
	<div class="chips">
		{#each provider.categories as category (category.slug)}
			<span class="badge"><CategoryIcon icon={category.icon} size={14} />{category.name}</span>
		{/each}
	</div>
	<div class="spread small">
		<span class="muted">{t('common.jobs', { n: provider.completed_jobs })}</span>
		{#if provider.starting_price}
			<span>{t('common.from')} <strong>{mad(provider.starting_price, t.lang)}</strong></span>
		{/if}
	</div>
	{#if provider.accepts_consultations}
		<span class="small muted">
			{t('kind.consultation')}{t('common.colon')}
			{provider.consultation_price ? mad(provider.consultation_price, t.lang) : t('common.free')}
		</span>
	{/if}
</a>

<style>
	.card {
		align-content: start;
	}
	.who {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}
	.tight {
		gap: 0.2rem;
	}
	.name {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.15rem 0.5rem;
	}
</style>
