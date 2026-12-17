<script lang="ts">
	import { enhance } from '$app/forms';
	import { translator } from '#lib/i18n/index.ts';
	import { dateTime } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const PERIODS = [0, 1, 2];
	const byDay = $derived(
		Array.from({ length: 7 }, (_, weekday) =>
			data.rules
				.filter((r) => r.weekday === weekday)
				.map((r) => [r.start_time.slice(0, 5), r.end_time.slice(0, 5)])
		)
	);
</script>

<div class="page stack narrow">
	<h1>{t('pro.availability')}</h1>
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
		<table class="hours">
			<thead>
				<tr><th scope="col">{t('proArea.day')}</th><th scope="col">{t('proArea.periods')}</th></tr>
			</thead>
			<tbody>
				{#each t.dict.weekdays as day, weekday (weekday)}
					<tr>
						<th scope="row">{day}</th>
						<td>
							<div class="periods">
								{#each PERIODS as i (i)}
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
								{/each}
							</div>
						</td>
					</tr>
				{/each}
			</tbody>
		</table>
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
	.narrow {
		max-inline-size: 48rem;
	}
	.hours {
		inline-size: 100%;
		border-collapse: collapse;
	}
	.hours th,
	.hours td {
		text-align: start;
		padding-block: 0.4rem;
		border-block-end: 1px solid var(--sand-200);
		vertical-align: top;
	}
	.periods {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}
	.period {
		display: inline-flex;
		align-items: center;
		gap: 0.25rem;
	}
	.period input {
		inline-size: 7.5rem;
	}
	.two {
		grid-template-columns: repeat(auto-fit, minmax(14rem, 1fr));
	}
</style>
