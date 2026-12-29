<!-- The title of a page of the workspace, for the window too, and what can be done there. -->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { Translator } from '#lib/i18n/index.ts';

	let {
		t,
		title,
		text = '',
		children
	}: { t: Translator; title: string; text?: string; children?: Snippet } = $props();
</script>

<svelte:head><title>{title} · {t('meta.name')}</title></svelte:head>

<div class="spread">
	<div class="stack-sm text">
		<h1>{title}</h1>
		{#if text}<p class="muted">{text}</p>{/if}
	</div>
	{#if children}<div class="row">{@render children()}</div>{/if}
</div>

<style>
	.stack-sm {
		gap: 0.25rem;
	}
	.text {
		flex: 1 1 18rem;
	}
</style>
