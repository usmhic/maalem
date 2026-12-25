<script lang="ts">
	import { page } from '$app/state';
	import { translator } from '#lib/i18n/index.ts';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();
	const t = $derived(translator(data.lang));
	const links = [
		['/pro', 'pro.dashboard'],
		['/pro/bookings', 'pro.bookings'],
		['/pro/services', 'pro.services'],
		['/pro/availability', 'pro.availability'],
		['/pro/profile', 'pro.profile'],
		['/pro/earnings', 'pro.earnings'],
		['/pro/reviews', 'pro.reviews']
	] as const;
	let tabs = $state<HTMLElement>();

	// Seven tabs do not fit on a phone: bring the current one into view.
	$effect(() => {
		void page.url.pathname;
		const tab = tabs?.querySelector<HTMLElement>('[aria-current]');
		if (tabs && tab)
			tabs.scrollLeft = tab.offsetLeft - tabs.offsetLeft - (tabs.clientWidth - tab.clientWidth) / 2;
	});
	const current = (href: string) =>
		href === '/pro' ? page.url.pathname === '/pro' : page.url.pathname.startsWith(href);
</script>

{#if data.isProvider}
	<nav bind:this={tabs} class="page tabs pro-tabs" aria-label={t('nav.pro')}>
		{#each links as [href, key] (href)}
			<a {href} aria-current={current(href) ? 'page' : undefined}>{t(key)}</a>
		{/each}
	</nav>
{/if}
{@render children()}

<style>
	.pro-tabs {
		overflow-x: auto;
		scrollbar-width: none;
		margin-block: 0.75rem 0;
		padding-block: 0;
		white-space: nowrap;
	}
</style>
