<!-- What went wrong, in the frame of the page it happened on. -->
<script lang="ts">
	import { page } from '$app/state';
	import { translator, type Lang } from '#lib/i18n/index.ts';

	const lang = $derived<Lang>((page.data.lang as Lang | undefined) ?? 'fr');
	const t = $derived(translator(lang));
	const code = $derived(
		page.error?.code ??
			(page.status === 404
				? 'not_found'
				: page.status === 403
					? 'forbidden'
					: page.status === 401
						? 'not_authenticated'
						: 'generic')
	);
</script>

<div class="page stack error-page">
	<p class="status num" aria-hidden="true">{page.status}</p>
	<h1>{t(`errors.${code}`) === `errors.${code}` ? t('errors.generic') : t(`errors.${code}`)}</h1>
	<div class="row">
		{#if page.status === 401}
			<a class="btn" href="/login?next={encodeURIComponent(page.url.pathname)}">{t('nav.login')}</a>
		{/if}
		<a class="btn btn-secondary" href="/">{t('common.back')}</a>
	</div>
</div>

<style>
	.error-page {
		text-align: center;
		justify-items: center;
		padding-block: 4rem;
	}
	.status {
		font-size: 4rem;
		font-weight: 800;
		color: var(--blue-700);
		margin: 0;
	}
</style>
