<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import SiteFrame from '#lib/components/SiteFrame.svelte';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();
	const t = $derived(translator(data.lang));
</script>

<SiteFrame {t} user={data.user} unread={data.unread}>
	{@render children()}
</SiteFrame>
