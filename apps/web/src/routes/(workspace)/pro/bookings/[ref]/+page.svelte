<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import Booking from '#lib/views/Booking.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
</script>

<Booking
	t={translator(data.lang)}
	booking={data.booking}
	payment={data.payment}
	{form}
	area="/pro"
/>
