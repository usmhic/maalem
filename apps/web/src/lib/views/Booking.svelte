<script lang="ts">
	import { enhance } from '$app/forms';
	import type { Translator } from '#lib/i18n/index.ts';
	import { date, dateTime, mad } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import StatusBadge from '#lib/components/StatusBadge.svelte';
	import type { Area } from '#lib/home.ts';
	import type { BookingDetail, FormFailure } from '#lib/types.ts';

	let {
		t,
		booking: b,
		payment,
		form,
		area
	}: {
		t: Translator;
		booking: BookingDetail;
		/** How the visit to the payment page ended. */
		payment: string | null;
		form: FormFailure | null;
		area: Area;
	} = $props();
	const can = (action: string) => b.actions.includes(action);
	const isProvider = $derived(b.viewer_role === 'provider');
	const reasons = $derived(
		Object.keys(t.dict.disputeReasons) as (keyof typeof t.dict.disputeReasons)[]
	);
	const visibleReasons = $derived(
		reasons.filter((r) =>
			isProvider ? r === 'customer_issue' || r === 'other' : r !== 'customer_issue'
		)
	);
</script>

<svelte:head><title>{b.reference} · Maalem</title></svelte:head>

<div class="page split">
	<div class="stack">
		<div class="spread heading">
			<div>
				<h1>{b.title}</h1>
				<p class="muted num">{t(`kind.${b.kind}`)} · {b.reference}</p>
			</div>
			<StatusBadge status={b.status} {t} />
		</div>

		{#if payment === 'success' && b.status === 'confirmed'}
			<div class="alert" role="status">{t('bookings.paymentSuccess')}</div>
		{:else if payment === 'failed'}
			<div class="alert alert-error" role="alert">{t('bookings.paymentFailed')}</div>
		{:else if payment === 'pending'}
			<div class="alert alert-warn" role="status">{t('bookings.paymentPending')}</div>
		{/if}
		<FormError {form} {t} />

		<section class="card stack-sm">
			<dl class="summary">
				<dt>{t('bookings.when')}</dt>
				<dd class="num">{dateTime(b.scheduled_start, t.lang)}</dd>
				<dt>{isProvider ? t('pro.customer') : t('bookings.professional')}</dt>
				<dd>
					{#if b.counterpart.slug}<a href="/pros/{b.counterpart.slug}">
							{b.counterpart.name}
						</a>{:else}{b.counterpart.name}{/if}
				</dd>
				{#if b.counterpart.phone}
					<dt>{t('bookings.contact')}</dt>
					<dd><a href="tel:{b.counterpart.phone}" dir="ltr">{b.counterpart.phone}</a></dd>
				{/if}
				<dt>{t('bookings.where')}</dt>
				<dd>
					{b.district.name}{#if b.address_line}<br />{b.address_line}{/if}{#if b.address_details}<br
						/><span class="small muted">{b.address_details}</span>{/if}
					{#if b.address_line === null}<br /><span class="small muted">
							{t('pro.addressHidden')}
						</span>{/if}
				</dd>
				{#if b.consultation_mode}
					<dt>{t('book.mode')}</dt>
					<dd>{b.consultation_mode === 'remote' ? t('book.remote') : t('book.onSite')}</dd>
				{/if}
			</dl>
			{#if b.expires_at && (b.status === 'pending' || b.status === 'awaiting_payment')}
				<p class="small muted">
					{t('bookings.expiresAt', { date: dateTime(b.expires_at, t.lang) })}
				</p>
			{/if}
		</section>
	</div>

	<aside class="stack sticky">
		<section class="card stack-sm">
			<h2>{t('book.summary')}</h2>
			{#if isProvider}
				<dl class="summary">
					<dt>{t('book.price')}</dt>
					<dd>{mad(b.fees.base_amount, t.lang)}</dd>
					{#if b.provider_earning}
						<dt>{t('pro.commission')}</dt>
						<dd>− {mad(b.provider_earning.commission, t.lang)}</dd>
						<dt class="total">{t('pro.net')}</dt>
						<dd class="total">{mad(b.provider_earning.net, t.lang)}</dd>
					{/if}
				</dl>
			{:else if b.fees.base_amount === null}
				<p>{t('book.onQuote')}</p>
			{:else}
				<dl class="summary">
					<dt>{t('book.price')}</dt>
					<dd>{mad(b.fees.base_amount, t.lang)}</dd>
					<dt>{t('book.fee')}</dt>
					<dd>{mad(b.fees.customer_fee, t.lang)}</dd>
					<dt class="total">{t('common.total')}</dt>
					<dd class="total">{mad(b.fees.total_amount, t.lang)}</dd>
				</dl>
				{#if b.fees.free_cancellation_hours && ['pending', 'awaiting_payment', 'confirmed'].includes(b.status)}
					<p class="small muted">
						{t('book.freeCancellation', { h: b.fees.free_cancellation_hours })}
					</p>
				{/if}
			{/if}

			{#if can('pay')}
				<form method="post" action="?/pay">
					<button class="btn btn-block">
						{t('bookings.pay', { amount: mad(b.fees.total_amount, t.lang) })}
					</button>
				</form>
			{/if}
			{#if can('confirm_completion')}
				<form method="post" action="?/confirm" class="stack-sm" use:enhance>
					<button class="btn btn-block">{t('bookings.confirmCompletion')}</button>
					<p class="small muted">{t('bookings.confirmCompletionHint')}</p>
				</form>
			{/if}
			{#if b.conversation_id}
				<a class="btn btn-secondary btn-block" href="{area}/messages/{b.conversation_id}">
					{isProvider ? t('pro.writeToCustomer') : t('bookings.message')}
				</a>
			{/if}
		</section>

		{#if can('cancel')}
			<details class="card">
				<summary>{t('bookings.cancel')}</summary>
				<form method="post" action="?/cancel" class="stack-sm" use:enhance>
					<p class="small muted">{t('bookings.cancelWarning')}</p>
					<label for="cancel-reason">{t('bookings.cancelReason')}</label>
					<input id="cancel-reason" name="reason" maxlength="255" />
					<button class="btn btn-danger">{t('bookings.cancel')}</button>
				</form>
			</details>
		{/if}
	</aside>

	<div class="stack">
		<section class="card stack-sm">
			<h2>{isProvider ? t('pro.request') : t('bookings.description')}</h2>
			<p style="white-space: pre-line" dir="auto">{b.description}</p>
			{#if b.provider_note}
				<h3>{t('bookings.providerNote')}</h3>
				<p style="white-space: pre-line">{b.provider_note}</p>
			{/if}
			{#if b.consultation_reference}
				<p class="small">
					<a href="{area}/bookings/{b.consultation_reference}">
						{t('bookings.fromConsultation', { ref: b.consultation_reference })}
					</a>
				</p>
			{/if}
			{#each b.follow_up_references as follow (follow)}
				<p class="small">
					<a href="{area}/bookings/{follow}">{t('bookings.followUp')} · {follow}</a>
				</p>
			{/each}
		</section>

		{#if b.quotes.length}
			<section class="card stack-sm">
				<h2>{t('bookings.quotes')}</h2>
				{#each b.quotes as quote (quote.id)}
					<article class="quote stack-sm">
						<div class="spread">
							<strong>{t('bookings.quoteFrom', { title: quote.title })}</strong>
							<span class="badge">{t(`quoteStatus.${quote.status}`)}</span>
						</div>
						{#if quote.description}<p class="small" dir="auto">{quote.description}</p>{/if}
						<dl class="summary small">
							<dt>{t('book.price')}</dt>
							<dd>{mad(quote.amount, t.lang)}</dd>
							{#if !isProvider}
								<dt>{t('book.fee')}</dt>
								<dd>{mad(quote.fees.customer_fee, t.lang)}</dd>
								<dt class="total">{t('common.total')}</dt>
								<dd class="total">{mad(quote.fees.total_amount, t.lang)}</dd>
							{/if}
						</dl>
						<p class="small muted">
							{t('bookings.validUntil', { date: date(quote.valid_until, t.lang) })}
						</p>
						{#if quote.booking_reference}
							<a href="{area}/bookings/{quote.booking_reference}">{quote.booking_reference}</a>
						{:else if !isProvider && quote.status === 'pending'}
							<form method="post" action="?/acceptQuote" class="row" use:enhance>
								<input type="hidden" name="quote" value={quote.id} />
								<label for="start-{quote.id}" class="visually-hidden">
									{t('bookings.chooseDate')}
								</label>
								<input
									id="start-{quote.id}"
									type="datetime-local"
									name="scheduled_start"
									required
									style="max-inline-size: 16rem"
								/>
								<button class="btn">{t('bookings.acceptQuote')}</button>
								<button class="btn btn-secondary" formaction="?/declineQuote" formnovalidate>
									{t('bookings.declineQuote')}
								</button>
							</form>
						{/if}
					</article>
				{/each}
			</section>
		{/if}

		{#if can('accept')}
			<section class="card stack-sm">
				<h2>{t('pro.accept')}</h2>
				<form method="post" action="?/accept" class="stack-sm" use:enhance>
					{#if b.fees.base_amount === null}
						<div class="field">
							<label for="amount">{t('pro.acceptPrice')}</label>
							<input id="amount" name="amount" inputmode="decimal" required />
						</div>
					{/if}
					<div class="field">
						<label for="note">{t('pro.acceptNote')}</label>
						<textarea id="note" name="note" maxlength="2000"></textarea>
					</div>
					<button class="btn">{t('pro.accept')}</button>
				</form>
				<details>
					<summary>{t('pro.decline')}</summary>
					<form method="post" action="?/decline" class="stack-sm" use:enhance>
						<label for="decline-reason">{t('pro.declineReason')}</label>
						<input id="decline-reason" name="reason" maxlength="255" />
						<button class="btn btn-danger">{t('pro.decline')}</button>
					</form>
				</details>
			</section>
		{/if}

		{#if can('start') || can('complete')}
			<section class="card row">
				{#if can('start')}
					<form method="post" action="?/start" use:enhance>
						<button class="btn btn-secondary">{t('pro.startJob')}</button>
					</form>
				{/if}
				{#if can('complete')}
					<form method="post" action="?/complete" class="stack-sm grow" use:enhance>
						<label for="complete-note">{t('pro.completeNote')}</label>
						<textarea id="complete-note" name="note" maxlength="2000"></textarea>
						<button class="btn">{t('pro.completeJob')}</button>
					</form>
				{/if}
			</section>
		{/if}

		{#if can('send_quote')}
			<details class="card">
				<summary>{t('pro.sendQuote')}</summary>
				<form method="post" action="?/quote" class="stack-sm" use:enhance>
					<div class="field">
						<label for="q-title">{t('pro.quoteTitle')}</label><input
							id="q-title"
							name="title"
							required
							minlength="3"
						/>
					</div>
					<div class="field">
						<label for="q-desc">{t('pro.serviceDescription')}</label><textarea
							id="q-desc"
							name="description"></textarea>
					</div>
					<div class="grid">
						<div class="field">
							<label for="q-amount">{t('pro.quoteAmount')}</label><input
								id="q-amount"
								name="amount"
								inputmode="decimal"
								required
							/>
						</div>
						<div class="field">
							<label for="q-duration">{t('pro.quoteDuration')}</label><input
								id="q-duration"
								name="duration"
								type="number"
								min="15"
								value="60"
							/>
						</div>
						<div class="field">
							<label for="q-valid">{t('pro.quoteValidity')}</label><input
								id="q-valid"
								name="valid_days"
								type="number"
								min="1"
								max="30"
								value="7"
							/>
						</div>
					</div>
					<button class="btn">{t('common.send')}</button>
				</form>
			</details>
		{/if}

		{#if can('review')}
			<section class="card stack-sm">
				<h2>{t('bookings.review')}</h2>
				<form method="post" action="?/review" class="stack-sm" use:enhance>
					<fieldset class="chips">
						<legend>{t('bookings.rating')}</legend>
						{#each [5, 4, 3, 2, 1] as n (n)}
							<label class="chip">
								<input type="radio" name="rating" value={n} required checked={n === 5} />
								{'★'.repeat(n)}
							</label>
						{/each}
					</fieldset>
					<div class="field">
						<label for="comment">{t('bookings.comment')}</label><textarea
							id="comment"
							name="comment"
							maxlength="2000"></textarea>
					</div>
					<button class="btn">{t('bookings.sendReview')}</button>
				</form>
			</section>
		{/if}

		{#if b.dispute_id}
			<a class="btn btn-secondary" href="{area}/disputes/{b.dispute_id}">
				{t('bookings.viewDispute')}
			</a>
		{:else if can('dispute')}
			<details class="card">
				<summary>{t('bookings.dispute')}</summary>
				<form method="post" action="?/dispute" class="stack-sm">
					<div class="field">
						<label for="reason">{t('bookings.disputeReason')}</label>
						<select id="reason" name="reason">
							{#each visibleReasons as reason (reason)}<option value={reason}>
									{t.dict.disputeReasons[reason]}
								</option>{/each}
						</select>
					</div>
					<div class="field">
						<label for="d-desc">{t('bookings.disputeDescription')}</label>
						<textarea id="d-desc" name="description" required minlength="20" maxlength="3000"
						></textarea>
					</div>
					<button class="btn btn-danger">{t('bookings.openDispute')}</button>
				</form>
			</details>
		{/if}

		<details class="card">
			<summary>{t('bookings.history')}</summary>
			<ol class="small">
				{#each b.events as event, i (i)}
					<li class="num">
						{dateTime(event.created_at, t.lang)} — {t(`status.${event.to_status}`)}{event.note
							? ` (${event.note})`
							: ''}
					</li>
				{/each}
			</ol>
		</details>
	</div>
</div>

<style>
	.heading {
		align-items: flex-start;
	}
	.heading :global(.badge) {
		margin-block-start: 0.6rem;
	}
	.quote {
		padding-block: 0.75rem;
		border-block-end: 1px solid var(--gray-200);
	}
	.grow {
		flex: 1;
	}
</style>
