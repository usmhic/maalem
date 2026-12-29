<!-- The frame of the pages customers and visitors see: the menu at the top and the footer. -->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import { page } from '$app/state';
	import type { Translator } from '#lib/i18n/index.ts';
	import LanguageMenu from './LanguageMenu.svelte';

	let {
		t,
		user,
		unread,
		children
	}: { t: Translator; user: App.Locals['user']; unread: number; children: Snippet } = $props();
	let menuOpen = $state(false);
	const current = (href: string) =>
		page.url.pathname === href || page.url.pathname.startsWith(`${href}/`) ? 'page' : undefined;

	$effect(() => {
		void page.url.pathname;
		menuOpen = false;
	});
</script>

<a class="skip" href="#main">{t('nav.skip')}</a>
<header class="topbar">
	<div class="inner">
		<a class="brand" href="/" aria-label={t('meta.name')}>
			<img class="logo" src="/favicon.svg" alt="" width="36" height="36" />
			<span>{t('meta.name')}</span>
		</a>
		<button
			class="menu-toggle btn btn-secondary"
			aria-expanded={menuOpen}
			aria-controls="main-nav"
			onclick={() => (menuOpen = !menuOpen)}
		>
			<svg aria-hidden="true" viewBox="0 0 24 24" width="20" height="20">
				<path
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					stroke-linecap="round"
					d={menuOpen ? 'M6 6l12 12M18 6L6 18' : 'M4 7h16M4 12h16M4 17h16'}
				/>
			</svg>
			<span class="visually-hidden">{t('nav.menu')}</span>
		</button>
		<nav id="main-nav" class:open={menuOpen} aria-label={t('nav.menu')}>
			<a href="/pros" aria-current={current('/pros')}>{t('nav.search')}</a>
			{#if user}
				<a href="/bookings" aria-current={current('/bookings')}>{t('nav.bookings')}</a>
				<a href="/messages" aria-current={current('/messages')}>{t('nav.messages')}</a>
				<a href="/notifications" class="notif" aria-current={current('/notifications')}>
					{t('nav.notifications')}
					{#if unread}<span class="badge badge-danger">{unread}</span>{/if}
				</a>
				{#if user.roles.includes('provider')}
					<a href="/pro">{t('nav.pro')}</a>
				{:else if !user.roles.includes('staff')}
					<a href="/pro/onboarding" aria-current={current('/pro/onboarding')}>
						{t('nav.becomePro')}
					</a>
				{/if}
				{#if user.roles.includes('staff')}<a href="/staff">{t('nav.staff')}</a>{/if}
				<a href="/account" aria-current={current('/account')}>{t('nav.account')}</a>
				<form method="post" action="/logout">
					<button class="btn-link">{t('nav.logout')}</button>
				</form>
			{:else}
				<a href="/login">{t('nav.login')}</a>
				<a class="btn" href="/register">{t('nav.register')}</a>
			{/if}
			<LanguageMenu {t} />
		</nav>
	</div>
</header>

<main id="main">
	{@render children()}
</main>

<footer class="footer">
	<div class="page">
		<p><strong>{t('meta.name')}</strong> · {t('footer.tagline')}</p>
		<p class="muted small">
			{t('footer.cities')} ·
			<a href="https://github.com/usmhic/maalem">{t('footer.openSource')} (AGPL-3.0)</a>
		</p>
	</div>
</footer>

<style>
	.topbar {
		position: sticky;
		inset-block-start: 0;
		z-index: 5;
		background: rgb(255 255 255 / 92%);
		backdrop-filter: blur(8px);
		border-block-end: 1px solid var(--gray-200);
	}
	.inner {
		inline-size: var(--page);
		margin-inline: auto;
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 1rem;
		min-block-size: 64px;
		flex-wrap: wrap;
	}
	.brand {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-weight: 700;
		font-size: 1.3rem;
		letter-spacing: -0.02em;
		color: var(--ink-900);
		text-decoration: none;
	}
	.logo {
		inline-size: 36px;
		block-size: 36px;
		border-radius: 10px;
	}
	nav {
		display: none;
		inline-size: 100%;
		flex-direction: column;
		gap: 0.25rem;
		padding-block-end: 1rem;
	}
	nav.open {
		display: flex;
	}
	nav a:not(.btn) {
		color: var(--ink-700);
		text-decoration: none;
		font-weight: 600;
		padding: 0.6rem 0;
	}
	nav a[aria-current='page'] {
		color: var(--blue-700);
	}
	.notif {
		display: inline-flex;
		gap: 0.4rem;
		align-items: center;
	}
	@media (min-width: 960px) {
		.menu-toggle {
			display: none;
		}
		nav a:not(.btn) {
			white-space: nowrap;
		}
		nav,
		nav.open {
			display: flex;
			flex-direction: row;
			align-items: center;
			inline-size: auto;
			gap: 1rem;
			padding: 0;
		}
	}
	.footer {
		border-block-start: 1px solid var(--gray-200);
		background: #fff;
	}
	.footer .page {
		display: grid;
		gap: 0.25rem;
		padding-block: 1.25rem;
	}
	.footer p {
		margin: 0;
	}
	.footer a {
		display: inline-block;
		padding-block: 0.35rem;
	}
</style>
