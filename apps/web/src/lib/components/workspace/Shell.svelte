<!-- The frame of the pages where people work: the professional's space and the back office. The
     sections are a sidebar on wide screens, and a row that scrolls sideways on phones. -->
<script lang="ts" module>
	import type House from '@lucide/svelte/icons/house';

	export interface Section {
		href: string;
		label: string;
		icon: typeof House;
		/** Things that wait on that page. */
		count?: number;
	}
</script>

<script lang="ts">
	import type { Snippet } from 'svelte';
	import { page } from '$app/state';
	import LogOut from '@lucide/svelte/icons/log-out';
	import type { Translator } from '#lib/i18n/index.ts';
	import LanguageMenu from '../LanguageMenu.svelte';

	let {
		t,
		title,
		sections,
		links = [],
		children
	}: {
		t: Translator;
		title: string;
		/** The first one is the overview, and only current on its own page. */
		sections: Section[];
		/** Ways out: the user's account, another space, the site customers see. */
		links?: Section[];
		children: Snippet;
	} = $props();
	const path = $derived(page.url.pathname);
	const current = $derived(
		[...sections, ...links].find(
			(s) => path === s.href || (s !== sections[0] && path.startsWith(`${s.href}/`))
		)
	);
	let row = $state<HTMLElement>();

	// On a phone, keep the section one is in within sight.
	$effect(() => {
		void current;
		const item = row?.querySelector<HTMLElement>('[aria-current]');
		if (row && item)
			row.scrollLeft = item.offsetLeft - row.offsetLeft - (row.clientWidth - item.clientWidth) / 2;
	});
</script>

{#snippet item(s: Section)}
	{@const Icon = s.icon}
	<a href={s.href} aria-current={s === current ? 'page' : undefined}>
		<Icon size={19} strokeWidth={1.8} aria-hidden="true" />
		{s.label}
		{#if s.count}<span class="count num">{s.count > 99 ? '99+' : s.count}</span>{/if}
	</a>
{/snippet}

<a class="skip" href="#main">{t('nav.skip')}</a>
<div class="shell">
	<header>
		<div class="head">
			<a class="brand" href={sections[0].href}>
				<img src="/favicon.svg" alt="" width="36" height="36" />
				<span><strong>{title}</strong><small>{t('meta.name')}</small></span>
			</a>
			<div class="phone-only"><LanguageMenu {t} dark /></div>
		</div>
		<nav bind:this={row} aria-label={title}>
			{#each sections as s (s.href)}{@render item(s)}{/each}
			<span class="phone-only contents">
				{#each links as s (s.href)}{@render item(s)}{/each}
			</span>
		</nav>
		<div class="foot">
			{#each links as s (s.href)}{@render item(s)}{/each}
			<div class="spread">
				<LanguageMenu {t} dark />
				<form method="post" action="/logout">
					<button class="logout" title={t('nav.logout')} aria-label={t('nav.logout')}>
						<LogOut size={19} strokeWidth={1.8} aria-hidden="true" />
					</button>
				</form>
			</div>
		</div>
	</header>
	<main id="main">{@render children()}</main>
</div>

<style>
	.shell {
		flex: 1;
	}
	header {
		position: sticky;
		inset-block-start: 0;
		z-index: 5;
		background: var(--blue-900);
		color: #fff;
	}
	.head {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 0.75rem;
		padding: 0.6rem 1rem;
	}
	.brand {
		display: flex;
		align-items: center;
		gap: 0.65rem;
		min-inline-size: 0;
		color: #fff;
		text-decoration: none;
	}
	.brand img {
		border-radius: 10px;
		flex: none;
	}
	.brand span {
		display: grid;
		line-height: 1.25;
		min-inline-size: 0;
	}
	.brand small {
		color: rgb(255 255 255 / 72%);
	}
	nav {
		display: flex;
		gap: 0.25rem;
		overflow-x: auto;
		scrollbar-width: none;
		padding: 0 0.75rem 0.6rem;
	}
	.contents {
		display: contents;
	}
	:is(nav, .foot) a {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		flex: none;
		min-block-size: 44px;
		padding-inline: 0.75rem;
		border-radius: 10px;
		color: rgb(255 255 255 / 80%);
		font-size: 0.925rem;
		font-weight: 600;
		text-decoration: none;
		white-space: nowrap;
	}
	:is(nav, .foot) a:hover {
		background: rgb(255 255 255 / 8%);
		color: #fff;
	}
	:is(nav, .foot) a[aria-current] {
		background: rgb(255 255 255 / 14%);
		color: #fff;
	}
	:is(nav, .foot) a[aria-current] > :global(svg) {
		color: var(--rule-400);
	}
	.count {
		margin-inline-start: auto;
		min-inline-size: 1.4rem;
		padding-inline: 0.35rem;
		border-radius: 999px;
		background: var(--rule-400);
		color: var(--ink-900);
		font-size: 0.75rem;
		font-weight: 700;
		line-height: 1.4rem;
		text-align: center;
	}
	.foot {
		display: none;
	}
	.logout {
		display: grid;
		place-items: center;
		inline-size: 44px;
		block-size: 44px;
		border: 0;
		border-radius: 10px;
		background: none;
		color: rgb(255 255 255 / 80%);
		cursor: pointer;
	}
	.logout:hover {
		background: rgb(255 255 255 / 8%);
		color: #fff;
	}
	[dir='rtl'] .logout :global(svg) {
		transform: scaleX(-1);
	}
	:is(header, .skip) :focus-visible {
		outline-color: var(--rule-400);
	}
	main > :global(.page) {
		inline-size: min(1000px, 100% - 2rem);
	}

	@media (min-width: 1000px) {
		.shell {
			display: grid;
			grid-template-columns: 15.5rem minmax(0, 1fr);
		}
		header {
			display: flex;
			flex-direction: column;
			block-size: 100dvh;
		}
		.head {
			padding: 1.25rem 1.1rem 1rem;
		}
		nav {
			flex: 1;
			flex-direction: column;
			overflow: hidden auto;
			gap: 0.1rem;
		}
		nav a {
			min-block-size: 40px;
		}
		.phone-only {
			display: none;
		}
		.foot {
			display: grid;
			gap: 0.1rem;
			padding: 0.6rem 0.75rem 0.75rem;
			border-block-start: 1px solid rgb(255 255 255 / 12%);
		}
		.foot a {
			min-block-size: 40px;
		}
		.foot .spread {
			margin-block-start: 0.35rem;
		}
		main > :global(.page) {
			padding-block-start: 1.75rem;
		}
	}
</style>
