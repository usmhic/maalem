<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const failure = $derived(form && 'error' in form ? form : null);
	const sentTo = $derived(form && 'sentTo' in form ? form.sentTo : null);
</script>

<svelte:head><title>{t('auth.forgotTitle')} · Maalem</title></svelte:head>

<div class="page narrow stack">
	<h1>{t('auth.forgotTitle')}</h1>
	{#if sentTo}
		<div class="card stack" role="status">
			<p class="address">{t('auth.linkSent', { email: sentTo })}</p>
			<p class="muted">{t('auth.linkSentHint')}</p>
		</div>
	{:else}
		<form method="post" class="card stack">
			<FormError form={failure} {t} />
			<p class="muted">{t('auth.forgotIntro')}</p>
			<div class="field">
				<label for="email">{t('auth.email')}</label>
				<input
					id="email"
					name="email"
					type="email"
					autocomplete="email"
					maxlength="254"
					required
					value={failure?.email ?? ''}
				/>
			</div>
			<button class="btn btn-block">{t('auth.sendLink')}</button>
		</form>
	{/if}
	<p><a class="link" href="/login">{t('auth.backToLogin')}</a></p>
</div>

<style>
	.narrow {
		max-inline-size: 28rem;
	}
	.address {
		overflow-wrap: anywhere;
	}
</style>
