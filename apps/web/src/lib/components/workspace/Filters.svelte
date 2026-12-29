<!-- What a list is filtered by lives in the address, so a link or the back button finds it again. -->
<script lang="ts" module>
	export interface Choice {
		name: string;
		label: string;
		options: { value: string; label: string }[];
	}
</script>

<script lang="ts">
	import { page } from '$app/state';
	import type { Translator } from '#lib/i18n/index.ts';

	let {
		t,
		search = '',
		choices = [],
		keep = {}
	}: {
		t: Translator;
		search?: string;
		choices?: Choice[];
		/** What the address already holds and must stay, such as the current tab. */
		keep?: Record<string, string>;
	} = $props();
	const query = $derived(page.url.searchParams);
	let timer: ReturnType<typeof setTimeout>;
</script>

<form
	method="get"
	role="search"
	class="row"
	data-sveltekit-keepfocus
	data-sveltekit-replacestate
	onsubmit={() => clearTimeout(timer)}
>
	{#each Object.entries(keep) as [name, value] (name)}
		<input type="hidden" {name} {value} />
	{/each}
	{#if search}
		<input
			type="search"
			name="q"
			aria-label={search}
			placeholder={search}
			value={query.get('q') ?? ''}
			oninput={(event) => {
				const { form } = event.currentTarget;
				clearTimeout(timer);
				// Wait until the typing pauses.
				timer = setTimeout(() => form?.requestSubmit(), 350);
			}}
		/>
	{/if}
	{#each choices as choice (choice.name)}
		<select
			name={choice.name}
			aria-label={choice.label}
			value={query.get(choice.name) ?? ''}
			onchange={(event) => event.currentTarget.form?.requestSubmit()}
		>
			<option value="">{choice.label}{t('common.colon')} {t('workspace.all')}</option>
			{#each choice.options as option (option.value)}
				<option value={option.value}>{option.label}</option>
			{/each}
		</select>
	{/each}
	<noscript><button class="btn btn-secondary">{t('home.searchButton')}</button></noscript>
</form>

<style>
	input[type='search'] {
		flex: 1 1 16rem;
	}
	select {
		flex: 1 1 10rem;
	}
	@media (min-width: 640px) {
		select {
			flex: none;
			inline-size: auto;
		}
	}
</style>
