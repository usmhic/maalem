<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { dateTime, mad } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import StatusBadge from '#lib/components/StatusBadge.svelte';
	import FormDialog from '#lib/components/workspace/FormDialog.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const b = $derived(data.booking);
	const people = $derived([
		{ label: t('pro.customer'), ...b.customer, search: '/staff/people?q=' },
		{
			label: t('bookings.professional'),
			...b.professional,
			search: '/staff/professionals?status=all&q='
		}
	]);
</script>

<div class="page stack">
	<PageHead {t} title={b.title} text="{t(`kind.${b.kind}`)} · {b.reference}">
		<StatusBadge status={b.status} {t} />
		{#if b.dispute_id}
			<a class="btn btn-secondary" href="/staff/disputes/{b.dispute_id}">
				{t('bookings.viewDispute')}
			</a>
		{/if}
		{#if b.can_cancel}
			<FormDialog
				{t}
				action="cancel"
				label={t('bookings.cancel')}
				title={t('staff.cancelTitle', { ref: b.reference })}
				text={t('staff.cancelText')}
				note={t('staff.noteToBoth')}
				tone="danger"
			/>
		{/if}
	</PageHead>
	<FormError {form} {t} />

	<div class="grid">
		{#each people as person (person.label)}
			<section class="card stack-sm">
				<span class="small muted">{person.label}</span>
				<strong dir="auto">{person.name}</strong>
				<a href="mailto:{person.email}">{person.email}</a>
				{#if person.phone}<a href="tel:{person.phone}"><bdi dir="ltr">{person.phone}</bdi></a>{/if}
				<a class="small" href="{person.search}{encodeURIComponent(person.email)}">
					{t('staff.seeAccount')}
				</a>
			</section>
		{/each}
	</div>

	<div class="grid">
		<section class="card stack-sm">
			<h2>{t('bookings.when')}</h2>
			<dl class="summary">
				<dt>{t('common.date')}</dt>
				<dd>{dateTime(b.scheduled_start, data.lang)}</dd>
				<dt>{t('book.category')}</dt>
				<dd>{b.category.name}</dd>
				<dt>{t('bookings.where')}</dt>
				<dd dir="auto">{b.district.name}{b.address_line ? `, ${b.address_line}` : ''}</dd>
			</dl>
		</section>
		<section class="card stack-sm">
			<h2>{t('staff.money')}</h2>
			<dl class="summary">
				<dt>{t('book.price')}</dt>
				<dd>{mad(b.fees.base_amount, data.lang)}</dd>
				<dt>{t('book.fee')}</dt>
				<dd>{mad(b.fees.customer_fee, data.lang)}</dd>
				<dt class="total">{t('common.total')}</dt>
				<dd class="total">{mad(b.fees.total_amount, data.lang)}</dd>
			</dl>
		</section>
	</div>

	<section class="card stack-sm">
		<h2>{t('staff.payments')}</h2>
		{#each b.payments as payment (payment.reference)}
			<div class="spread">
				<span class="num">
					{payment.reference} · {payment.gateway} · {dateTime(
						payment.paid_at ?? payment.created_at,
						data.lang
					)}
				</span>
				<span class="num">
					<strong>{mad(payment.total_amount, data.lang)}</strong> ·
					{t(`paymentStatus.${payment.status}`)}{payment.refunded_amount
						? ` (${t('bookings.refunded', { amount: mad(payment.refunded_amount, data.lang) })})`
						: ''}
				</span>
			</div>
		{:else}
			<p class="muted">{t('staff.noPayment')}</p>
		{/each}
	</section>

	<section class="card stack-sm">
		<h2>{t('bookings.description')}</h2>
		<p class="lines" dir="auto">{b.description}</p>
		{#if b.provider_note}
			<h3>{t('bookings.providerNote')}</h3>
			<p class="lines" dir="auto">{b.provider_note}</p>
		{/if}
		{#if b.cancellation_reason}
			<h3>{t('bookings.cancelReason')}</h3>
			<p class="lines" dir="auto">{b.cancellation_reason}</p>
		{/if}
	</section>

	<section class="card stack-sm">
		<h2>{t('bookings.history')}</h2>
		<ol class="list small">
			{#each b.events as event, i (i)}
				<li class="spread">
					<span>
						{t(`status.${event.to_status}`)}{event.note ? ` · ${event.note}` : ''}
					</span>
					<span class="muted num">{dateTime(event.created_at, data.lang)}</span>
				</li>
			{/each}
		</ol>
	</section>
</div>

<style>
	.lines {
		white-space: pre-line;
	}
</style>
