<script lang="ts">
	import { enhance } from '$app/forms';
	import { LANGUAGES, translator } from '#lib/i18n/index.ts';
	import { date, mad } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page stack narrow">
	<h1>{t('account.title')}</h1>
	<FormError {form} {t} />

	<form method="post" action="?/profile" class="card stack" use:enhance>
		<h2>{t('account.profile')}</h2>
		<div class="field">
			<label for="full_name">{t('account.fullName')}</label><input
				id="full_name"
				name="full_name"
				value={data.me.full_name}
				required
			/>
		</div>
		<div class="field">
			<label for="email">{t('account.email')}</label><input
				id="email"
				value={data.me.email}
				disabled
			/>
		</div>
		<div class="field">
			<label for="phone">{t('account.phone')}</label><input
				id="phone"
				name="phone"
				type="tel"
				value={data.me.phone}
			/>
		</div>
		<div class="field">
			<label for="lang">{t('account.language')}</label>
			<select id="lang" name="preferred_language" value={data.me.preferred_language}>
				{#each LANGUAGES as language (language.code)}
					<option value={language.code}>{language.name}</option>
				{/each}
			</select>
		</div>
		<button class="btn">{t('common.save')}</button>
	</form>

	<form method="post" action="?/password" class="card stack">
		<h2>{t('account.changePassword')}</h2>
		<div class="field">
			<label for="current">{t('account.currentPassword')}</label><input
				id="current"
				name="current_password"
				type="password"
				autocomplete="current-password"
				required
			/>
		</div>
		<div class="field">
			<label for="new">{t('account.newPassword')}</label>
			<input
				id="new"
				name="new_password"
				type="password"
				autocomplete="new-password"
				minlength="8"
				required
			/>
			<span class="hint">{t('auth.passwordHint')}</span>
		</div>
		<button class="btn btn-secondary">{t('account.changePassword')}</button>
	</form>

	<section class="card stack-sm">
		<h2>{t('account.payments')}</h2>
		{#if data.payments.length}
			<table class="small">
				<tbody>
					{#each data.payments as p (p.reference)}
						<tr>
							<td>
								<a href="/bookings/{p.booking_reference}">{p.booking_title}</a><br /><span
									class="muted num"
								>
									{date(p.created_at, data.lang)}
								</span>
							</td>
							<td class="num">
								{mad(p.total_amount, data.lang)}{#if p.refunded_amount}<br /><span class="muted">
										{t('bookings.refunded', { amount: mad(p.refunded_amount, data.lang) })}
									</span>{/if}
							</td>
							<td class="end">
								<span class="badge" class:badge-success={p.status === 'succeeded'}>
									{t(`paymentStatus.${p.status}`)}
								</span>
							</td>
						</tr>
					{/each}
				</tbody>
			</table>
		{:else}
			<p class="muted">{t('common.none')}</p>
		{/if}
	</section>

	<section class="card stack-sm">
		<h2>{t('account.danger')}</h2>
		<form method="post" action="?/logoutAll">
			<button class="btn btn-secondary">{t('account.logoutAll')}</button>
		</form>
		<details>
			<summary>{t('account.deleteAccount')}</summary>
			<form method="post" action="?/delete" class="stack-sm">
				<p class="small muted">{t('account.deleteHint')}</p>
				<button class="btn btn-danger">{t('account.deleteAccount')}</button>
			</form>
		</details>
	</section>
</div>

<style>
	.end {
		text-align: end;
	}
	td:first-child {
		padding-inline-start: 0;
	}
	td:last-child {
		padding-inline-end: 0;
	}
	.narrow {
		max-inline-size: 40rem;
	}
</style>
