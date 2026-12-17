<script lang="ts">
	import type { Translator } from '#lib/i18n/index.ts';

	let { status, t }: { status: string; t: Translator } = $props();
	const tone = $derived(
		(
			{
				pending: 'warn',
				awaiting_payment: 'warn',
				confirmed: 'info',
				in_progress: 'info',
				completed: 'success',
				disputed: 'danger',
				refunded: 'danger'
			} as Record<string, string>
		)[status] ?? ''
	);
</script>

<span class="badge {tone ? `badge-${tone}` : ''}">{t(`status.${status}`)}</span>
