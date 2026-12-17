<script lang="ts">
	import { dateTime, mad } from '#lib/format.ts';
	import type { Translator } from '#lib/i18n/index.ts';
	import type { BookingListItem } from '#lib/types.ts';
	import StatusBadge from './StatusBadge.svelte';

	let { items, t, base }: { items: BookingListItem[]; t: Translator; base: string } = $props();
</script>

{#if items.length}
	<ul class="list">
		{#each items as b (b.reference)}
			<li>
				<a class="card card-link stack-sm" href="{base}/{b.reference}">
					<div class="spread">
						<strong>{b.title}</strong>
						<StatusBadge status={b.status} {t} />
					</div>
					<span class="small">
						{t('bookings.with', { name: b.counterpart.name })} · {b.district.name}
					</span>
					<div class="spread small">
						<span class="num">{dateTime(b.scheduled_start, t.lang)}</span>
						<span class="muted num">
							{b.reference}{b.total_amount !== null ? ` · ${mad(b.total_amount, t.lang)}` : ''}
						</span>
					</div>
				</a>
			</li>
		{/each}
	</ul>
{:else}
	<p class="card empty">{t('bookings.empty')}</p>
{/if}
