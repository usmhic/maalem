<script lang="ts">
	import { errorMessage, type Translator } from '#lib/i18n/index.ts';
	import type { FormFailure } from '#lib/types.ts';

	let { form, t }: { form: FormFailure | null | undefined; t: Translator } = $props();

	// API field names shown with the label the form gives them; others are shown as they are.
	const labels = $derived<Record<string, string>>({
		full_name: t('auth.fullName'),
		email: t('auth.email'),
		phone: t('account.phone'),
		password: t('auth.password'),
		new_password: t('account.newPassword')
	});
</script>

{#if form?.error}
	<div class="alert alert-error" role="alert">
		{errorMessage(t, form.error, form.detail)}
		{#if form.fields && Object.keys(form.fields).length}
			<ul class="small">
				{#each Object.entries(form.fields) as [field, message] (field)}
					<li><strong>{labels[field] ?? field}</strong> : {message}</li>
				{/each}
			</ul>
		{/if}
	</div>
{:else if form?.success}
	<div class="alert" role="status">{t('common.saved')}</div>
{/if}
