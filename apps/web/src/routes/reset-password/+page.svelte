<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const linkIsDead = $derived(form?.error === 'invalid_reset_token');
</script>

<svelte:head>
	<title>{t('auth.resetTitle')} · Maalem</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<div class="page narrow stack">
	<h1>{t('auth.resetTitle')}</h1>
	<form method="post" class="card stack">
		<FormError {form} {t} />
		{#if linkIsDead}
			<a class="btn btn-block" href="/forgot-password">{t('auth.askNewLink')}</a>
		{:else}
			<div class="field">
				<label for="password">{t('auth.newPassword')}</label>
				<input
					id="password"
					name="password"
					type="password"
					autocomplete="new-password"
					minlength="8"
					maxlength="128"
					required
					aria-describedby="password-hint"
				/>
				<span id="password-hint" class="hint">{t('auth.passwordHint')}</span>
			</div>
			<button class="btn btn-block">{t('auth.setPassword')}</button>
		{/if}
	</form>
</div>

<style>
	.narrow {
		max-inline-size: 28rem;
	}
</style>
