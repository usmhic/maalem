<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page narrow stack">
	<h1>{t('auth.loginTitle')}</h1>
	<form method="post" class="card stack">
		{#if data.reset && !form}
			<div class="alert" role="status">{t('auth.passwordReset')}</div>
		{/if}
		<FormError {form} {t} />
		<div class="field">
			<label for="email">{t('auth.email')}</label>
			<input
				id="email"
				name="email"
				type="email"
				autocomplete="email"
				required
				value={form?.email ?? ''}
			/>
		</div>
		<div class="field">
			<label for="password">{t('auth.password')}</label>
			<input
				id="password"
				name="password"
				type="password"
				autocomplete="current-password"
				required
			/>
		</div>
		<button class="btn btn-block">{t('auth.login')}</button>
		<a class="link center" href="/forgot-password">{t('auth.forgot')}</a>
	</form>
	<p>
		{t('auth.noAccount')}
		<a class="link" href="/register{data.next ? `?next=${encodeURIComponent(data.next)}` : ''}">
			{t('nav.register')}
		</a>
	</p>
</div>

<style>
	.narrow {
		max-inline-size: 28rem;
	}
	.center {
		justify-self: center;
	}
</style>
