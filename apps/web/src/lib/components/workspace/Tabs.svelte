<!-- Links between the parts of a list. -->
<script lang="ts">
	let {
		label,
		tabs,
		current
	}: { label: string; tabs: { value: string; href: string; label: string }[]; current: string } =
		$props();
</script>

<nav class="tabs" aria-label={label}>
	{#each tabs as tab (tab.value)}
		<a href={tab.href} aria-current={tab.value === current ? 'page' : undefined}>{tab.label}</a>
	{/each}
</nav>

<style>
	.tabs {
		margin-block-end: 0;
	}
</style>
