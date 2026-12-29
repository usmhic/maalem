<!-- One number of an overview. -->
<script lang="ts">
	let {
		label,
		value,
		note = '',
		href
	}: { label: string; value: string | number; note?: string; href?: string } = $props();
</script>

<svelte:element this={href ? 'a' : 'div'} class={['card', href && 'card-link', 'stack-sm']} {href}>
	<span class="small muted">{label}</span>
	<strong class="num">{value}</strong>
	{#if note}<span class="small muted">{note}</span>{/if}
</svelte:element>

<style>
	.card {
		gap: 0.2rem;
		align-content: start;
	}
	strong {
		font-size: 1.45rem;
		line-height: 1.25;
	}
</style>
