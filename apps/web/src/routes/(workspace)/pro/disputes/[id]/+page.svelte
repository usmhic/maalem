<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import Dispute from '#lib/views/Dispute.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
</script>

<Dispute t={translator(data.lang)} dispute={data.dispute} {form} bookings="/pro/bookings" />
