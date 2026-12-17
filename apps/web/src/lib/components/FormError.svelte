<script lang="ts">
	import { errorMessage, type Translator } from '#lib/i18n/index.ts';
	import type { FormFailure } from '#lib/types.ts';

	let { form, t }: { form: FormFailure | null | undefined; t: Translator } = $props();
</script>

{#if form?.error}
	<div class="alert alert-error" role="alert">
		{errorMessage(t, form.error, form.detail)}
		{#if form.fields && Object.keys(form.fields).length}
			<ul class="small">
				{#each Object.entries(form.fields) as [field, message] (field)}
					<li><strong>{field}</strong> : {message}</li>
				{/each}
			</ul>
		{/if}
	</div>
{:else if form?.success}
	<div class="alert" role="status">{t('common.saved')}</div>
{/if}
