<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const values = $derived((form?.values ?? {}) as Record<string, string>);
</script>

<div class="page narrow stack">
	<h1>{t('auth.registerTitle')}</h1>
	<form method="post" class="card stack">
		<FormError {form} {t} />
		<div class="field">
			<label for="full_name">{t('auth.fullName')}</label>
			<input
				id="full_name"
				name="full_name"
				autocomplete="name"
				required
				minlength="2"
				value={values.full_name ?? ''}
			/>
		</div>
		<div class="field">
			<label for="email">{t('auth.email')}</label>
			<input
				id="email"
				name="email"
				type="email"
				autocomplete="email"
				required
				value={values.email ?? ''}
			/>
		</div>
		<div class="field">
			<label for="phone">
				{t('auth.phone')} <span class="hint">({t('common.optional')})</span>
			</label>
			<input
				id="phone"
				name="phone"
				type="tel"
				autocomplete="tel"
				inputmode="tel"
				value={values.phone ?? ''}
			/>
		</div>
		<div class="field">
			<label for="password">{t('auth.password')}</label>
			<input
				id="password"
				name="password"
				type="password"
				autocomplete="new-password"
				required
				minlength="8"
			/>
			<span class="hint">{t('auth.passwordHint')}</span>
		</div>
		<p class="small muted">{t('auth.terms')}</p>
		<button class="btn btn-block">{t('auth.register')}</button>
	</form>
	<p>
		{t('auth.haveAccount')}
		<a class="link" href="/login?next={encodeURIComponent(data.next)}">{t('nav.login')}</a>
	</p>
</div>

<style>
	.narrow {
		max-inline-size: 28rem;
	}
</style>
