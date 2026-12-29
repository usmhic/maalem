<!-- The interface languages, each in its own words. Works without JavaScript. -->
<script lang="ts">
	import { page } from '$app/state';
	import Globe from '@lucide/svelte/icons/globe';
	import { LANGUAGES, dir, type Translator } from '#lib/i18n/index.ts';

	let { t, dark = false }: { t: Translator; dark?: boolean } = $props();
</script>

<details class="lang" class:dark>
	<summary class="btn btn-secondary" aria-label={t('nav.language')}>
		<Globe size={16} strokeWidth={1.8} aria-hidden="true" />
		{LANGUAGES.find((language) => language.code === t.lang)?.name}
	</summary>
	<form method="post" action="/lang" class="lang-menu">
		<input type="hidden" name="next" value={page.url.pathname + page.url.search} />
		{#each LANGUAGES as language (language.code)}
			<button
				name="lang"
				value={language.code}
				lang={language.code}
				dir={dir(language.code)}
				aria-current={language.code === t.lang ? 'true' : undefined}
			>
				{language.name}
			</button>
		{/each}
	</form>
</details>

<style>
	.lang {
		position: relative;
	}
	summary {
		list-style: none;
		min-block-size: 40px;
		padding-block: 0.3rem;
		gap: 0.4rem;
		cursor: pointer;
		white-space: nowrap;
	}
	summary::-webkit-details-marker {
		display: none;
	}
	.dark summary {
		background: transparent;
		border-color: rgb(255 255 255 / 25%);
		color: #fff;
	}
	.dark summary:hover {
		background: rgb(255 255 255 / 10%);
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
	.dark .lang-menu {
		position: absolute;
		inset-inline-end: 0;
		min-inline-size: 10rem;
		z-index: 6;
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
		/* At the foot of the sidebar, the menu opens upwards. */
		.dark .lang-menu {
			inset-inline: 0 auto;
			inset-block-end: calc(100% + 0.375rem);
			margin: 0;
		}
	}
</style>
