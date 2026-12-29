<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import FormDialog from '#lib/components/workspace/FormDialog.svelte';
	import Dispute from '#lib/views/Dispute.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	let resolution = $state('release');
</script>

<Dispute {t} dispute={data.dispute} {form} bookings="/staff/bookings">
	{#if data.dispute.status !== 'resolved'}
		<div>
			<FormDialog
				{t}
				action="resolve"
				label={t('staff.resolve')}
				title={t('staff.resolveTitle')}
				text={t('staff.resolveText')}
				note={t('staff.noteToBoth')}
				tone="primary"
			>
				<fieldset class="stack-sm">
					<legend>{t('disputes.resolution')}</legend>
					{#each ['release', 'partial_refund', 'full_refund'] as value (value)}
						<label class="check">
							<input type="radio" name="resolution" {value} bind:group={resolution} />
							{t(`disputes.${value}`)}
						</label>
					{/each}
				</fieldset>
				<div class={['field', 'amount', resolution !== 'partial_refund' && 'unused']}>
					<label for="refund">{t('staff.refundAmount')}</label>
					<input id="refund" name="refund_amount" inputmode="decimal" />
				</div>
			</FormDialog>
		</div>
	{/if}
</Dispute>

<style>
	/* With JavaScript, the amount only shows when it counts. */
	@media (scripting: enabled) {
		.unused {
			display: none;
		}
	}
</style>
