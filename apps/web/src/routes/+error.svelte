<script lang="ts">
	import { page } from '$app/state';
	import { translator, type Lang } from '#lib/i18n/index.ts';
	import ErrorMessage from '#lib/components/ErrorMessage.svelte';
	import SiteFrame from '#lib/components/SiteFrame.svelte';

	const t = $derived(translator((page.data.lang as Lang | undefined) ?? 'fr'));
</script>

<SiteFrame {t} user={page.data.user ?? null} unread={page.data.unread ?? 0}>
	<ErrorMessage />
</SiteFrame>
