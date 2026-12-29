<!-- Bookings per day as columns. Pointing at a day reads it out, and the table holds every number. -->
<script lang="ts">
	import { niceCeiling } from '#lib/chart.ts';
	import { day, mad } from '#lib/format.ts';
	import type { Translator } from '#lib/i18n/index.ts';
	import type { StaffDay } from '#lib/types.ts';

	let { t, days }: { t: Translator; days: StaffDay[] } = $props();
	const id = $props.id();
	let pointed = $state<number | null>(null);
	const top = $derived(niceCeiling(Math.max(0, ...days.map((d) => d.bookings))));
	const read = $derived(pointed === null ? null : days[pointed]);
	const marks = $derived([0, Math.floor(days.length / 2), days.length - 1]);
</script>

<section class="card stack-sm" aria-labelledby={id}>
	<div class="spread title">
		<h2 {id}>{t('staff.perDay')}</h2>
		<p class="small muted num" aria-hidden="true">
			{#if read}
				<strong>{t('staff.bookingCount', { n: read.bookings })}</strong>
				· {mad(read.gross_volume, t.lang)} · {day(read.day, t.lang)}
			{/if}
		</p>
	</div>
	<div class="plot small muted" aria-hidden="true" onpointerleave={() => (pointed = null)}>
		<div class="scale num">
			{#each [top, top / 2, 0] as value (value)}<span>{value}</span>{/each}
		</div>
		<div class="columns">
			{#each days as d, i (d.day)}
				<div class="slot" role="presentation" onpointerenter={() => (pointed = i)}>
					<div
						class={['column', pointed !== null && pointed !== i && 'dim']}
						style:block-size="{(d.bookings / top) * 100}%"
					></div>
				</div>
			{/each}
		</div>
		<div class="dates num">
			{#each marks as i (i)}<span>{day(days[i].day, t.lang)}</span>{/each}
		</div>
	</div>
	<details class="small">
		<summary>{t('workspace.asTable')}</summary>
		<table>
			<thead>
				<tr>
					<th scope="col">{t('common.date')}</th>
					<th scope="col">{t('staff.bookings')}</th>
					<th scope="col">{t('staff.accounts')}</th>
					<th scope="col">{t('staff.volume')}</th>
					<th scope="col">{t('staff.revenue')}</th>
				</tr>
			</thead>
			<tbody class="num">
				{#each days as d (d.day)}
					<tr>
						<td>{day(d.day, t.lang)}</td>
						<td>{d.bookings}</td>
						<td>{d.accounts}</td>
						<td>{mad(d.gross_volume, t.lang)}</td>
						<td>{mad(d.platform_revenue, t.lang)}</td>
					</tr>
				{/each}
			</tbody>
		</table>
	</details>
</section>

<style>
	.title {
		min-block-size: 2rem;
	}
	.title strong {
		color: var(--ink-900);
	}
	.plot {
		display: grid;
		grid-template-columns: auto minmax(0, 1fr);
		gap: 0.4rem 0.6rem;
	}
	.scale {
		display: flex;
		flex-direction: column;
		justify-content: space-between;
		text-align: end;
		line-height: 0;
	}
	.columns {
		display: flex;
		block-size: 11rem;
		border-block-end: 1px solid var(--gray-300);
		background:
			linear-gradient(var(--gray-200), var(--gray-200)) 0 0 / 100% 1px no-repeat,
			linear-gradient(var(--gray-200), var(--gray-200)) 0 50% / 100% 1px no-repeat;
	}
	.slot {
		flex: 1;
		display: flex;
		align-items: end;
		justify-content: center;
		padding-inline: 1px;
	}
	.column {
		inline-size: 100%;
		max-inline-size: 1.4rem;
		border-radius: 4px 4px 0 0;
		background: var(--blue-700);
	}
	.dim {
		opacity: 0.45;
	}
	.dates {
		grid-column: 2;
		display: flex;
		justify-content: space-between;
	}
	details {
		overflow-x: auto;
	}
	td {
		white-space: nowrap;
	}
</style>
