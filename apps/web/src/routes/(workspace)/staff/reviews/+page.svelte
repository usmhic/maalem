<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { date } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import Pager from '#lib/components/Pager.svelte';
	import Stars from '#lib/components/Stars.svelte';
	import Filters from '#lib/components/workspace/Filters.svelte';
	import FormDialog from '#lib/components/workspace/FormDialog.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page stack">
	<PageHead {t} title={t('staff.reviews')} text={t('staff.reviewsText')} />
	<Filters
		{t}
		search={t('staff.searchReviews')}
		choices={[
			{
				name: 'rating',
				label: t('bookings.rating'),
				options: ['1', '2', '3', '4'].map((n) => ({ value: n, label: t('staff.upTo', { n }) }))
			},
			{
				name: 'shown',
				label: t('common.status'),
				options: [
					{ value: 'true', label: t('staff.shown') },
					{ value: 'false', label: t('staff.hidden') }
				]
			}
		]}
	/>
	<FormError {form} {t} />
	{#if data.reviews.items.length}
		<ul class="list rows">
			{#each data.reviews.items as r (r.id)}
				<li class="card">
					<div class="stack-sm">
						<div class="row">
							<Stars value={r.rating} />
							{#if !r.is_published}<span class="badge badge-danger">{t('staff.hidden')}</span>{/if}
						</div>
						{#if r.comment}<p dir="auto">{r.comment}</p>{/if}
						{#if r.provider_reply}
							<p class="small reply" dir="auto">{r.provider_reply}</p>
						{/if}
						<span class="small muted">
							{r.customer_name} → <a href="/pros/{r.provider_slug}">{r.provider_name}</a> ·
							<a class="num" href="/staff/bookings/{r.booking_reference}">{r.booking_reference}</a>
							· {date(r.created_at, data.lang)}
						</span>
					</div>
					<FormDialog
						{t}
						action="publish"
						values={{ id: r.id, published: String(!r.is_published) }}
						label={t(r.is_published ? 'staff.hide' : 'staff.show')}
						title={t(r.is_published ? 'staff.hideTitle' : 'staff.showTitle')}
						text={t(r.is_published ? 'staff.hideText' : 'staff.showText')}
						tone={r.is_published ? 'danger' : 'secondary'}
					/>
				</li>
			{/each}
		</ul>
		<Pager page={data.page} count={data.reviews.count} size={50} {t} />
	{:else}
		<p class="card empty">{t('workspace.noMatch')}</p>
	{/if}
</div>

<style>
	.reply {
		padding-inline-start: 0.75rem;
		border-inline-start: 3px solid var(--gray-300);
	}
</style>
