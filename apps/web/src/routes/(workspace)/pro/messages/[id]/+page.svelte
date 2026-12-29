<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import Conversation from '#lib/views/Conversation.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
</script>

<Conversation
	t={translator(data.lang)}
	conversation={data.conversation}
	messages={data.messages}
	{form}
/>
