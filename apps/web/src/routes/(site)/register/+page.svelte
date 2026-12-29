<script lang="ts">
	import Hammer from '@lucide/svelte/icons/hammer';
	import Search from '@lucide/svelte/icons/search';
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const values = $derived((form?.values ?? {}) as Record<string, string>);
	const next = $derived(data.next ? `?next=${encodeURIComponent(data.next)}` : '');
	const roles = [
		{ value: 'customer', Icon: Search },
		{ value: 'provider', Icon: Hammer }
	];
</script>

<div class="page narrow stack">
	<h1>{t('auth.registerTitle')}</h1>
	<form method="post" class="card stack">
		<FormError {form} {t} />
		<fieldset class="roles">
			<legend class="visually-hidden">{t('auth.iAm')}</legend>
			{#each roles as { value, Icon } (value)}
				<label class="role">
					<input
						type="radio"
						name="role"
						{value}
						checked={value === (values.role ?? data.role)}
						class="visually-hidden"
					/>
					<Icon size={24} strokeWidth={1.75} aria-hidden="true" />
					<strong>{t(`auth.role_${value}`)}</strong>
					<span class="small muted">{t(`auth.role_${value}_text`)}</span>
				</label>
			{/each}
		</fieldset>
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
			<label for="city">{t('auth.city')}</label>
			<select id="city" name="city" value={values.city ?? data.city}>
				{#each data.cities as c (c.slug)}<option value={c.slug}>{c.name}</option>{/each}
			</select>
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
		<a class="link" href="/login{next}">{t('nav.login')}</a>
	</p>
</div>

<style>
	.narrow {
		max-inline-size: 30rem;
	}
	.roles {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 0.75rem;
	}
	.role {
		display: grid;
		gap: 0.25rem;
		align-content: start;
		padding: 0.9rem;
		border: 2px solid var(--gray-300);
		border-radius: var(--radius);
		font-weight: 400;
		line-height: 1.35;
		cursor: pointer;
	}
	.role > :global(svg) {
		color: var(--blue-700);
	}
	.role:has(:checked) {
		border-color: var(--blue-700);
		background: var(--blue-50);
	}
	.role:has(:focus-visible) {
		outline: 3px solid var(--blue-600);
		outline-offset: 2px;
	}
</style>
