<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { dateTime } from '#lib/format.ts';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page stack">
	<PageHead {t} title={t('staff.disputes')} text={t('staff.disputesText')} />
	{#if data.disputes.length}
		<ul class="list">
			{#each data.disputes as d (d.id)}
				<li>
					<a class="card card-link stack-sm" href="/staff/disputes/{d.id}">
						<div class="spread">
							<strong dir="auto">{d.booking_title}</strong>
							<span class="badge badge-warn">{t(`disputes.${d.status}`)}</span>
						</div>
						<span class="small">
							{t(`disputeReasons.${d.reason}`)} ·
							{t('staff.openedBy', { role: t(`staff.sides.${d.opened_by_role}`) })}
						</span>
						<span class="small lines" dir="auto">{d.description}</span>
						<span class="small muted num">
							{d.booking_reference} · {dateTime(d.created_at, data.lang)}
						</span>
					</a>
				</li>
			{/each}
		</ul>
	{:else}
		<p class="card empty">{t('staff.nothing')}</p>
	{/if}
</div>

<style>
	.lines {
		white-space: pre-line;
	}
</style>
