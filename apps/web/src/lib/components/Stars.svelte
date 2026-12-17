<script lang="ts">
	let { value, count, newLabel }: { value: number; count?: number; newLabel?: string } = $props();
	const rounded = $derived(Math.round(value));
</script>

{#if count === 0 && newLabel}
	<span class="badge badge-info">{newLabel}</span>
{:else}
	<span class="stars" aria-label="{value.toFixed(1)} / 5">
		{'★'.repeat(rounded)}{'☆'.repeat(5 - rounded)}
	</span>
	{#if count !== undefined}<span class="muted small num">{value.toFixed(1)} ({count})</span>{/if}
{/if}
