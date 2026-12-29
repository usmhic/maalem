<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import Notifications from '#lib/views/Notifications.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
</script>

<Notifications t={translator(data.lang)} items={data.notifications.items} />
