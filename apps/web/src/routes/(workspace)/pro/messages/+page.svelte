<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import Conversations from '#lib/views/Conversations.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
</script>

<Conversations t={translator(data.lang)} conversations={data.conversations} area="/pro" />
