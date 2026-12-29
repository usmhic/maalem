<script lang="ts">
	import { enhance } from '$app/forms';
	import { translator } from '#lib/i18n/index.ts';
	import { dateTime } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const byDay = $derived(
		Array.from({ length: 7 }, (_, weekday) =>
			data.rules
				.filter((r) => r.weekday === weekday)
				.map((r) => [r.start_time.slice(0, 5), r.end_time.slice(0, 5)])
		)
	);
</script>

{#snippet period(day: string, weekday: number, i: number)}
	<span class="period" dir="ltr">
		<input
			type="time"
			name="d{weekday}s{i}"
			value={byDay[weekday][i]?.[0] ?? ''}
			aria-label="{day} {t('pro.start')} {i + 1}"
			step="900"
		/>
		–
		<input
			type="time"
			name="d{weekday}e{i}"
			value={byDay[weekday][i]?.[1] ?? ''}
			aria-label="{day} {t('pro.end')} {i + 1}"
			step="900"
		/>
	</span>
{/snippet}

<div class="page stack">
	<PageHead {t} title={t('pro.availability')} />
	<FormError {form} {t} />

	<form
		method="post"
		action="?/hours"
		class="card stack"
		use:enhance={() =>
			({ update }) =>
				update({ reset: false })}
	>
		<h2>{t('pro.weeklyHours')}</h2>
		<p class="small muted">{t('pro.hoursHint')}</p>
		<ul class="hours">
			{#each t.dict.weekdays as day, weekday (weekday)}
				{@const extra = byDay[weekday].length > 1}
				<li>
					<strong>{day}</strong>
					<div class="periods">
						{@render period(day, weekday, 0)}
						<!-- A break at midday or an evening shift: folded away until it is used. -->
						<details open={extra}>
							<summary class="small">{t('pro.morePeriods')}</summary>
							<div class="periods">
								{@render period(day, weekday, 1)}
								{@render period(day, weekday, 2)}
							</div>
						</details>
					</div>
				</li>
			{/each}
		</ul>
		<button class="btn">{t('proArea.save')}</button>
	</form>

	<section class="card stack">
		<h2>{t('pro.timeOff')}</h2>
		{#if data.timeOff.length}
			<ul class="list">
				{#each data.timeOff as off (off.id)}
					<li class="spread">
						<span>
							<span class="num">
								{dateTime(off.starts_at, data.lang)} → {dateTime(off.ends_at, data.lang)}
							</span>{#if off.reason}
								· {off.reason}{/if}
						</span>
						<form method="post" action="?/removeTimeOff" use:enhance>
							<input type="hidden" name="id" value={off.id} />
							<button class="btn-link">{t('proArea.remove')}</button>
						</form>
					</li>
				{/each}
			</ul>
		{:else}
			<p class="muted">{t('proArea.noTimeOff')}</p>
		{/if}
		<form method="post" action="?/addTimeOff" class="stack-sm" use:enhance>
			<div class="grid two">
				<div class="field">
					<label for="starts">{t('pro.start')}</label><input
						id="starts"
						name="starts_at"
						type="datetime-local"
						required
					/>
				</div>
				<div class="field">
					<label for="ends">{t('pro.end')}</label><input
						id="ends"
						name="ends_at"
						type="datetime-local"
						required
					/>
				</div>
			</div>
			<div class="field">
				<label for="reason">{t('pro.reason')}</label><input
					id="reason"
					name="reason"
					maxlength="200"
				/>
			</div>
			<button class="btn btn-secondary">{t('pro.addTimeOff')}</button>
		</form>
	</section>
</div>

<style>
	.hours {
		list-style: none;
		margin: 0;
		padding: 0;
	}
	.hours li {
		display: grid;
		gap: 0.4rem;
		padding-block: 0.75rem;
		border-block-end: 1px solid var(--gray-200);
	}
	.periods {
		display: grid;
		gap: 0.5rem;
		justify-items: start;
	}
	.period {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		inline-size: 100%;
		max-inline-size: 19rem;
	}
	.period input {
		flex: 1;
		min-inline-size: 0;
	}
	details {
		inline-size: 100%;
	}
	summary {
		color: var(--blue-700);
	}
	@media (min-width: 640px) {
		.hours li {
			grid-template-columns: 9rem minmax(0, 1fr);
		}
		.periods .periods {
			grid-template-columns: repeat(auto-fit, minmax(17rem, 19rem));
		}
		.hours strong {
			padding-block-start: 0.6rem;
		}
	}
	.two {
		grid-template-columns: repeat(auto-fit, minmax(min(100%, 14rem), 1fr));
	}
</style>
