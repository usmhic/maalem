<script lang="ts">
	import { page } from '$app/state';
	import { translator } from '#lib/i18n/index.ts';
	import { dateTime, dayLabel, mad, time } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const p = $derived(data.provider);
	const c = $derived(data.choice);
	const unit = $derived(data.service?.pricing_unit);

	function link(changes: Record<string, string | undefined>) {
		const url = new URL(page.url.href);
		for (const [key, value] of Object.entries(changes)) {
			if (value === undefined) url.searchParams.delete(key);
			else url.searchParams.set(key, value);
		}
		return url.pathname + url.search;
	}
	const shiftDays = (n: number) => {
		const first = data.days[0]?.date;
		if (!first) return undefined;
		return new Date(Date.parse(`${first}T00:00:00Z`) + n * 86_400_000).toISOString().slice(0, 10);
	};
	const fees = $derived(data.estimate?.fees);
</script>

<div class="page split">
	<div class="stack">
		<h1>
			{c.kind === 'consultation'
				? t('book.consultationTitle', { name: p.display_name })
				: t('book.title', { name: p.display_name })}
		</h1>
		{#if data.service}<p class="muted">{data.service.title}</p>{/if}

		{#if unit === 'hourly' || unit === 'per_sqm'}
			<form method="get" class="card row">
				<input type="hidden" name="service" value={c.serviceId} />
				<label for="quantity">
					{unit === 'hourly' ? t('book.quantityHours') : t('book.quantitySqm')}
				</label>
				<input
					id="quantity"
					name="quantity"
					type="number"
					min="1"
					max="500"
					value={c.quantity}
					style="inline-size: 7rem"
				/>
				<button class="btn btn-secondary">{t('common.confirm')}</button>
			</form>
		{/if}

		<section class="card stack-sm">
			<h2>{t('book.slot')}</h2>
			<div class="spread">
				<a class="btn-link" href={link({ start: shiftDays(-7), slot: undefined })}>
					‹ {t('book.earlier')}
				</a>
				<a class="btn-link" href={link({ start: shiftDays(7), slot: undefined })}>
					{t('book.later')} ›
				</a>
			</div>
			<div class="days">
				{#each data.days as day (day.date)}
					<div class="day">
						<strong class="small">{dayLabel(day.date, data.lang)}</strong>
						<div class="chips">
							{#each day.slots as slot (slot)}
								<a
									class="chip num"
									class:active={c.slot === slot}
									aria-current={c.slot === slot ? 'true' : undefined}
									href={link({ slot })}
									data-sveltekit-noscroll
								>
									{time(slot, data.lang)}
								</a>
							{:else}
								<span class="muted small">—</span>
							{/each}
						</div>
					</div>
				{/each}
			</div>
			{#if data.days.every((d) => d.slots.length === 0)}<p class="muted">
					{t('book.noSlots')}
				</p>{/if}
		</section>

		{#if !data.user}
			<div class="alert spread">
				{t('book.loginRequired')}
				<a class="btn" href="/login?next={encodeURIComponent(page.url.pathname + page.url.search)}">
					{t('nav.login')}
				</a>
			</div>
		{:else if c.slot}
			<form method="post" class="card stack">
				<FormError {form} {t} />
				<input type="hidden" name="scheduled_start" value={c.slot} />
				{#if c.kind === 'consultation'}
					<div class="field">
						<label for="category">{t('book.category')}</label>
						<select id="category" name="category" value={c.category}>
							{#each p.categories as cat (cat.slug)}<option value={cat.slug}>
									{cat.name}
								</option>{/each}
						</select>
					</div>
					{#if p.consultation_mode === 'both'}
						<fieldset class="field">
							<legend>{t('book.mode')}</legend>
							<label class="check">
								<input type="radio" name="consultation_mode" value="on_site" checked />
								{t('book.onSite')}
							</label>
							<label class="check">
								<input type="radio" name="consultation_mode" value="remote" />
								{t('book.remote')}
							</label>
						</fieldset>
					{/if}
				{/if}
				<div class="field">
					<label for="district">{t('book.district')}</label>
					<select id="district" name="district" required>
						{#each data.districts.filter((d) => !p.districts.length || p.districts.some((x) => x.slug === d.slug)) as d (d.slug)}
							<option value={d.slug}>{d.name}</option>
						{/each}
					</select>
				</div>
				<div class="field">
					<label for="address_line">{t('book.address')}</label>
					<input
						id="address_line"
						name="address_line"
						required
						minlength="3"
						maxlength="255"
						autocomplete="street-address"
					/>
				</div>
				<div class="field">
					<label for="address_details">
						{t('book.addressDetails')} <span class="hint">({t('common.optional')})</span>
					</label>
					<input id="address_details" name="address_details" maxlength="255" />
					<span class="hint">{t('book.addressPrivacy')}</span>
				</div>
				<div class="field">
					<label for="description">{t('book.description')}</label>
					<textarea id="description" name="description" required minlength="10" maxlength="2000"
					></textarea>
					<span class="hint">{t('book.descriptionHint')}</span>
				</div>
				<button class="btn">{t('book.submit')}</button>
			</form>
		{:else}
			<p class="muted">{t('book.pickSlot')}</p>
		{/if}
	</div>

	<aside class="card stack-sm sticky">
		<h2>{t('book.summary')}</h2>
		<p><strong>{data.estimate?.title ?? data.service?.title ?? t('kind.consultation')}</strong></p>
		{#if c.slot}<p class="num">{dateTime(c.slot, data.lang)}</p>{/if}
		{#if data.estimate?.on_quote || unit === 'on_quote'}
			<div class="alert">{t('book.onQuote')} — {t('book.onQuoteHint')}</div>
		{:else if fees}
			<dl class="summary">
				<dt>{t('book.price')}</dt>
				<dd>{mad(fees.base_amount, data.lang)}</dd>
				<dt>{t('book.fee')}</dt>
				<dd>{mad(fees.customer_fee, data.lang)}</dd>
				<dt class="total">{t('common.total')}</dt>
				<dd class="total">{mad(fees.total_amount, data.lang)}</dd>
			</dl>
			{#if fees.free_cancellation_hours}<p class="small muted">
					{t('book.freeCancellation', { h: fees.free_cancellation_hours })}
				</p>{/if}
		{/if}
		<p class="small muted">{t('book.payLater')}</p>
	</aside>
</div>

<style>
	.days {
		display: grid;
		gap: 0.75rem;
	}
	.day {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		gap: 0.4rem;
	}
	/* Phones: one line of times per day, scrolled sideways, so a week fits on the screen. */
	@media (max-width: 640px) {
		.day .chips {
			flex-wrap: nowrap;
			overflow-x: auto;
			margin-inline: -1rem;
			padding: 0.2rem 1rem;
			scrollbar-width: none;
		}
		.day .chip {
			flex: none;
		}
	}
</style>
