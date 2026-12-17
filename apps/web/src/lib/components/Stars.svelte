<script lang="ts">
	let { value, count }: { value: number; count?: number } = $props();
	const rounded = $derived(Math.round(value));
</script>

<span class="stars" aria-label="{value.toFixed(1)} / 5">
	{'★'.repeat(rounded)}{'☆'.repeat(5 - rounded)}
</span>
{#if count !== undefined}<span class="muted small num">{value.toFixed(1)} ({count})</span>{/if}
