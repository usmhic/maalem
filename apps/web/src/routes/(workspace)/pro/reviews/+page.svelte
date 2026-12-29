<script lang="ts">
	import { enhance } from '$app/forms';
	import { translator } from '#lib/i18n/index.ts';
	import { date } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import Pager from '#lib/components/Pager.svelte';
	import Stars from '#lib/components/Stars.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page stack narrow">
	<PageHead {t} title={t('pro.reviews')} />
	<FormError {form} {t} />
	{#if data.reviews.items.length}
		<ul class="list">
			{#each data.reviews.items as r (r.id)}
				<li class="card stack-sm">
					<div class="spread">
						<span><Stars value={r.rating} /> <strong>{r.customer_name}</strong></span>
						<span class="small muted num">{date(r.created_at, data.lang)}</span>
					</div>
					<a class="small" href="/pro/bookings/{r.booking_reference}">{r.booking_title}</a>
					{#if r.comment}<p dir="auto">{r.comment}</p>{/if}
					{#if r.provider_reply}
						<blockquote class="reply small">
							<strong>{t('provider.replyFrom')}</strong>
							<p dir="auto">{r.provider_reply}</p>
							{#if r.replied_at}<span class="muted">
									{t('proArea.repliedOn', { date: date(r.replied_at, data.lang) })}
								</span>{/if}
						</blockquote>
					{:else}
						<form method="post" action="?/reply" class="stack-sm" use:enhance>
							<input type="hidden" name="id" value={r.id} />
							<label class="visually-hidden" for="reply-{r.id}">{t('pro.reply')}</label>
							<textarea
								id="reply-{r.id}"
								name="reply"
								required
								maxlength="1000"
								placeholder={t('pro.replyPlaceholder')}></textarea>
							<button class="btn btn-secondary">{t('pro.reply')}</button>
						</form>
					{/if}
				</li>
			{/each}
		</ul>
		<Pager page={data.page} count={data.reviews.count} {t} />
	{:else}
		<p class="card empty">{t('proArea.noReviews')}</p>
	{/if}
</div>

<style>
	.narrow > * {
		max-inline-size: 46rem;
	}
	.reply {
		margin: 0;
		padding-inline-start: 0.75rem;
		border-inline-start: 3px solid var(--blue-700);
	}
</style>
