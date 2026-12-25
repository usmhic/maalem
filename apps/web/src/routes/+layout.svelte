<script lang="ts">
	import '@fontsource-variable/ibm-plex-sans';
	import '@fontsource/ibm-plex-sans-arabic/arabic-400.css';
	import '@fontsource/ibm-plex-sans-arabic/arabic-500.css';
	import '@fontsource/ibm-plex-sans-arabic/arabic-600.css';
	import '@fontsource/ibm-plex-sans-arabic/arabic-700.css';
	import '../app.css';
	import { page } from '$app/state';
	import { LANGUAGES, dir, translator } from '#lib/i18n/index.ts';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();
	const t = $derived(translator(data.lang));
	let menuOpen = $state(false);
	const isPro = $derived(data.user?.roles.includes('provider') ?? false);
	const current = (href: string) =>
		page.url.pathname === href || page.url.pathname.startsWith(`${href}/`) ? 'page' : undefined;
	const isStaff = $derived(data.user?.roles.includes('staff') ?? false);

	$effect(() => {
		void page.url.pathname;
		menuOpen = false;
	});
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
			{#if data.user}
				<a href="/bookings" aria-current={current('/bookings')}>{t('nav.bookings')}</a>
				<a href="/messages" aria-current={current('/messages')}>{t('nav.messages')}</a>
				<a href="/notifications" class="notif" aria-current={current('/notifications')}>
					{t('nav.notifications')}
					{#if data.unread}<span class="badge badge-danger">{data.unread}</span>{/if}
				</a>
				<a href={isPro ? '/pro' : '/pro/onboarding'} aria-current={current('/pro')}>
					{t('nav.pro')}
				</a>
				{#if isStaff}<a href="/staff" aria-current={current('/staff')}>{t('nav.staff')}</a>{/if}
				<a href="/account" aria-current={current('/account')}>{t('nav.account')}</a>
				<form method="post" action="/logout">
					<button class="btn-link">{t('nav.logout')}</button>
				</form>
			{:else}
				<a href="/login">{t('nav.login')}</a>
				<a class="btn" href="/register">{t('nav.register')}</a>
			{/if}
			<details class="lang">
				<summary class="btn btn-secondary" aria-label={t('nav.language')}>
					<svg aria-hidden="true" viewBox="0 0 24 24" width="16" height="16">
						<path
							fill="none"
							stroke="currentColor"
							stroke-width="1.8"
							d="M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18Zm-9 9h18M12 3c2.5 2.6 3.8 5.6 3.8 9s-1.3 6.4-3.8 9c-2.5-2.6-3.8-5.6-3.8-9S9.5 5.6 12 3Z"
						/>
					</svg>
					{LANGUAGES.find((language) => language.code === data.lang)?.name}
				</summary>
				<form method="post" action="/lang" class="lang-menu">
					<input type="hidden" name="next" value={page.url.pathname + page.url.search} />
					{#each LANGUAGES as language (language.code)}
						<button
							name="lang"
							value={language.code}
							lang={language.code}
							dir={dir(language.code)}
							aria-current={language.code === data.lang ? 'true' : undefined}
						>
							{language.name}
						</button>
					{/each}
				</form>
			</details>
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
	.skip {
		position: absolute;
		inset-inline-start: -999px;
	}
	.skip:focus {
		inset-inline-start: 1rem;
		inset-block-start: 1rem;
		z-index: 10;
		background: #fff;
		padding: 0.5rem;
	}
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
	.lang {
		position: relative;
	}
	.lang summary {
		list-style: none;
		min-block-size: 40px;
		padding-block: 0.3rem;
		gap: 0.4rem;
		cursor: pointer;
	}
	.lang summary::-webkit-details-marker {
		display: none;
	}
	.lang-menu {
		display: flex;
		flex-direction: column;
		gap: 0.125rem;
		margin-block-start: 0.375rem;
		padding: 0.375rem;
		background: #fff;
		border: 1px solid var(--gray-200);
		border-radius: var(--radius);
		box-shadow: var(--shadow);
	}
	.lang-menu button {
		font: inherit;
		text-align: start;
		background: none;
		border: 0;
		border-radius: calc(var(--radius) - 4px);
		padding: 0.45rem 0.75rem;
		color: var(--ink-700);
		cursor: pointer;
	}
	.lang-menu button:hover,
	.lang-menu button:focus-visible {
		background: var(--blue-50);
		color: var(--blue-700);
	}
	.lang-menu button[aria-current='true'] {
		font-weight: 650;
		color: var(--blue-700);
	}
	@media (min-width: 960px) {
		.lang-menu {
			position: absolute;
			inset-inline-end: 0;
			min-inline-size: 10rem;
			z-index: 6;
		}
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
