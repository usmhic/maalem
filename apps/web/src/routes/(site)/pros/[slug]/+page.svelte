<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { date, mad } from '#lib/format.ts';
	import CategoryIcon from '#lib/components/CategoryIcon.svelte';
	import Stars from '#lib/components/Stars.svelte';
	import FormError from '#lib/components/FormError.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const p = $derived(data.provider);
	const hoursByDay = $derived(
		t.dict.weekdays.map((label, day) => ({
			label,
			periods: p.availability.filter((r) => r.weekday === day)
		}))
	);
	const hhmm = (value: string) => value.slice(0, 5);
</script>

<svelte:head><title>{p.display_name} · Maalem</title></svelte:head>

<div class="page split">
	<div class="stack">
		<section class="card stack-sm">
			<div class="who">
				{#if p.avatar_url}
					<img class="avatar avatar-lg" src={p.avatar_url} alt="" />
				{:else}
					<span class="avatar avatar-lg" aria-hidden="true">{p.display_name.slice(0, 1)}</span>
				{/if}
				<div class="stack-sm">
					<h1>{p.display_name}</h1>
					{#if p.headline}<p class="muted" dir="auto">{p.headline}</p>{/if}
					<div class="row">
						<Stars value={p.rating_avg} count={p.rating_count} newLabel={t('common.newPro')} />
						{#if p.is_verified}<span class="badge badge-success">
								✓ {t('common.verified')}
							</span>{/if}
					</div>
				</div>
			</div>
			<div class="chips">
				{#each p.categories as c (c.slug)}<span class="badge">
						<CategoryIcon icon={c.icon} />
						{c.name}
					</span>{/each}
			</div>
			<p class="small muted">
				{t('common.jobs', { n: p.completed_jobs })} · {t('common.years', { n: p.years_experience })} ·
				{t('provider.memberSince', { date: date(p.member_since, data.lang) })}
			</p>
		</section>

		{#if p.bio}
			<section class="card">
				<h2>{t('provider.about')}</h2>
				<p style="white-space: pre-line" dir="auto">{p.bio}</p>
				{#if p.languages.length}<p class="small muted">
						{t('provider.languages')}{t('common.colon')}
						{p.languages.map((code) => t(`languageNames.${code}`)).join(', ')}
					</p>{/if}
			</section>
		{/if}

		<section class="card stack-sm">
			<h2>{t('provider.services')}</h2>
			<ul class="list">
				{#each p.services as s (s.id)}
					<li class="service spread">
						<div>
							<strong dir="auto" class="title">{s.title}</strong>
							{#if s.description}<p class="small muted" dir="auto">{s.description}</p>{/if}
							<span class="small muted">
								≈ {t('common.minutes', { n: s.estimated_duration_minutes })}
							</span>
						</div>
						<div class="price">
							<span class="num">
								{#if s.pricing_unit === 'on_quote'}{t('units.on_quote')}{:else}{mad(
										s.price_amount,
										data.lang
									)}
									{#if s.pricing_unit !== 'fixed'}<span class="muted small">
											{t(`units.${s.pricing_unit}`)}
										</span>{/if}{/if}
							</span>
							<a class="btn" href="/pros/{p.slug}/book?service={s.id}">{t('provider.book')}</a>
						</div>
					</li>
				{/each}
			</ul>
		</section>
	</div>

	<aside class="stack sticky">
		{#if p.accepts_consultations}
			<section class="card stack-sm">
				<h2>{t('kind.consultation')}</h2>
				<p class="small muted">{t('provider.consultationHint')}</p>
				<p>
					<strong>
						{t('provider.consultationPrice', {
							price: p.consultation_price ? mad(p.consultation_price, data.lang) : t('common.free')
						})}
					</strong>
				</p>
				<a class="btn btn-block" href="/pros/{p.slug}/book?kind=consultation">
					{t('provider.consult')}
				</a>
			</section>
		{/if}

		<section class="card stack-sm">
			<h2>{t('provider.message')}</h2>
			<FormError {form} {t} />
			<form method="post" action="?/message" class="stack-sm">
				<label class="visually-hidden" for="body">{t('provider.message')}</label>
				<textarea
					id="body"
					name="body"
					required
					maxlength="2000"
					placeholder={t('provider.messagePlaceholder')}></textarea>
				<button class="btn btn-secondary">{t('common.send')}</button>
			</form>
		</section>

		<section class="card stack-sm">
			<h2>{t('provider.hours')}</h2>
			<table class="small">
				<tbody>
					{#each hoursByDay as day (day.label)}
						<tr>
							<th scope="row">{day.label}</th>
							<td class="num">
								{#each day.periods as period, i (i)}{i ? ', ' : ''}{hhmm(period.start_time)}–{hhmm(
										period.end_time
									)}{:else}<span class="muted">{t('provider.closed')}</span>{/each}
							</td>
						</tr>
					{/each}
				</tbody>
			</table>
			<p class="small">
				<strong>{t('provider.districts')}{t('common.colon')}</strong>
				{p.districts.length ? p.districts.map((d) => d.name).join(', ') : t('provider.wholeCity')}
			</p>
		</section>
	</aside>

	<div class="stack">
		{#if p.portfolio.length}
			<section class="card stack-sm">
				<h2>{t('provider.portfolio')}</h2>
				<div class="gallery">
					{#each p.portfolio as photo (photo.id)}
						<figure>
							<img src={photo.image_url} alt={photo.caption} loading="lazy" />
							{#if photo.caption}<figcaption class="small muted">{photo.caption}</figcaption>{/if}
						</figure>
					{/each}
				</div>
			</section>
		{/if}

		<section class="card stack-sm">
			<h2>{t('provider.reviews')}</h2>
			{#each data.reviews as review (review.id)}
				<article class="review stack-sm">
					<div class="spread">
						<strong>{review.customer_name}</strong>
						<span class="small muted">{date(review.created_at, data.lang)}</span>
					</div>
					<Stars value={review.rating} />
					<span class="small muted">{review.service_title}</span>
					{#if review.comment}<p dir="auto">{review.comment}</p>{/if}
					{#if review.provider_reply}
						<blockquote class="small">
							<strong>{t('provider.replyFrom')}{t('common.colon')}</strong>
							<span dir="auto">{review.provider_reply}</span>
						</blockquote>
					{/if}
				</article>
			{:else}
				<p class="muted">{t('provider.noReviews')}</p>
			{/each}
		</section>
	</div>
</div>

<style>
	.who {
		display: flex;
		align-items: center;
		gap: 1rem;
	}
	.title {
		display: block;
	}
	.service {
		padding-block: 0.9rem;
		border-block-end: 1px solid var(--gray-200);
	}
	:is(.service, .review):last-child {
		border: 0;
		padding-block-end: 0;
	}
	/* Phones: the price and the button share the line under the description. */
	.price {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 1rem;
		inline-size: 100%;
		font-weight: 600;
	}
	@media (max-width: 480px) {
		.avatar-lg {
			inline-size: 64px;
			block-size: 64px;
		}
	}
	@media (min-width: 640px) {
		.service {
			flex-wrap: nowrap;
			gap: 1rem;
		}
		.price {
			inline-size: auto;
			flex: none;
		}
	}
	.gallery {
		display: grid;
		gap: 0.5rem;
		grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
	}
	figure {
		margin: 0;
	}
	figure img {
		aspect-ratio: 4 / 3;
		object-fit: cover;
		border-radius: var(--radius-sm);
		inline-size: 100%;
	}
	.review {
		padding-block: 0.75rem;
		border-block-end: 1px solid var(--gray-200);
	}
	blockquote {
		margin: 0;
		padding: 0.5rem 0.75rem;
		background: var(--gray-100);
		border-radius: var(--radius-sm);
	}
</style>
