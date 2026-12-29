<script lang="ts">
	import type { Snippet } from 'svelte';
	import { enhance } from '$app/forms';
	import type { Translator } from '#lib/i18n/index.ts';
	import { dateTime, mad } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { Dispute, FormFailure } from '#lib/types.ts';

	let {
		t,
		dispute: d,
		form,
		bookings,
		children
	}: {
		t: Translator;
		dispute: Dispute;
		form: FormFailure | null;
		/** The page where the bookings of this space are. */
		bookings: string;
		/** What staff can do about it. */
		children?: Snippet;
	} = $props();
</script>

<div class="page stack narrow">
	<h1>{t('disputes.title', { ref: d.booking_reference })}</h1>
	<p>
		<a href="{bookings}/{d.booking_reference}">{d.booking_title}</a> ·
		<span class="badge badge-warn">{t(`disputes.${d.status}`)}</span>
	</p>
	<section class="card stack-sm">
		<strong>{t(`disputeReasons.${d.reason}`)}</strong>
		<p style="white-space: pre-line">{d.description}</p>
	</section>
	{#if d.status === 'resolved'}
		<section class="alert">
			<strong>{t('disputes.resolution')}{t('common.colon')}</strong>
			{t(`disputes.${d.resolution}`)}
			{#if d.refund_amount}({mad(d.refund_amount, t.lang)}){/if}
			{#if d.resolution_note}<p>{d.resolution_note}</p>{/if}
		</section>
	{/if}
	<ol class="list">
		{#each d.messages as m (m.id)}
			<li class="card stack-sm" class:staff={m.from_staff}>
				<div class="spread small">
					<strong>
						{m.from_staff ? t('disputes.team') : m.mine ? t('messages.you') : m.author_name}
					</strong><span class="muted num">{dateTime(m.created_at, t.lang)}</span>
				</div>
				<p style="white-space: pre-line">{m.body}</p>
			</li>
		{/each}
	</ol>
	{#if d.status !== 'resolved'}
		<FormError {form} {t} />
		<form method="post" action="?/reply" class="card stack-sm" use:enhance>
			<label for="body">{t('disputes.addMessage')}</label>
			<textarea id="body" name="body" required maxlength="2000"></textarea>
			<button class="btn">{t('common.send')}</button>
		</form>
	{/if}
	{@render children?.()}
</div>

<style>
	.narrow {
		max-inline-size: 46rem;
	}
	.staff {
		border-inline-start: 4px solid var(--blue-700);
	}
</style>
