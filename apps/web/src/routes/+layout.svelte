<script lang="ts">
	import '@fontsource-variable/ibm-plex-sans';
	import '@fontsource/ibm-plex-sans-arabic/arabic-400.css';
	import '@fontsource/ibm-plex-sans-arabic/arabic-500.css';
	import '@fontsource/ibm-plex-sans-arabic/arabic-600.css';
	import '@fontsource/ibm-plex-sans-arabic/arabic-700.css';
	import '../app.css';
	import { page } from '$app/state';
	import { translator } from '#lib/i18n/index.ts';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();
	const t = $derived(translator(data.lang));
</script>

<svelte:head>
	<title>{t('meta.title')}</title>
	<meta name="description" content={t('meta.description')} />
	<meta property="og:site_name" content={t('meta.name')} />
	<meta property="og:description" content={t('meta.description')} />
	<meta property="og:image" content="{page.url.origin}/social.png" />
	<meta name="twitter:card" content="summary_large_image" />
	<!-- The menu button needs JavaScript: without it, show the menu itself. -->
	<noscript>
		<style>
			#main-nav {
				display: flex !important;
			}
			.menu-toggle {
				display: none !important;
			}
		</style>
	</noscript>
</svelte:head>

{@render children()}
