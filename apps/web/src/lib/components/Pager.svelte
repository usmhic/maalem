<script lang="ts">
	import { page as current } from '$app/state';
	import type { Translator } from '#lib/i18n/index.ts';

	let {
		page,
		count,
		size = 20,
		t
	}: { page: number; count: number; size?: number; t: Translator } = $props();
	const pages = $derived(Math.max(1, Math.ceil(count / size)));
	const href = (n: number) => {
		const url = new URL(current.url.href);
		url.searchParams.set('page', String(n));
		return url.pathname + url.search;
	};
</script>

{#if pages > 1}
	<nav class="row pager" aria-label={t('common.page', { n: page })}>
		{#if page > 1}<a class="btn btn-secondary" href={href(page - 1)}>{t('common.previous')}</a>{/if}
		<span class="muted small">{t('common.page', { n: page })} / {pages}</span>
		{#if page < pages}<a class="btn btn-secondary" href={href(page + 1)}>{t('common.next')}</a>{/if}
	</nav>
{/if}

<style>
	.pager {
		justify-content: center;
		margin-block-start: 0.5rem;
	}
</style>
