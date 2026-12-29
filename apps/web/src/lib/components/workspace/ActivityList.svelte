<!-- What staff did, latest first. -->
<script lang="ts">
	import { dateTime } from '#lib/format.ts';
	import type { Translator } from '#lib/i18n/index.ts';
	import type { StaffAction } from '#lib/types.ts';

	let { t, items }: { t: Translator; items: StaffAction[] } = $props();
</script>

{#if items.length}
	<ol class="card list">
		{#each items as item (item.id)}
			<li>
				<div class="spread">
					<span>
						<strong>{t(`staff.did.${item.action}`)}</strong> · <span dir="auto">{item.target}</span>
					</span>
					<span class="small muted num">
						{item.actor || t('staff.formerStaff')} · {dateTime(item.created_at, t.lang)}
					</span>
				</div>
				{#if item.note}<p class="small muted" dir="auto">{item.note}</p>{/if}
			</li>
		{/each}
	</ol>
{:else}
	<p class="card empty">{t('staff.noActivity')}</p>
{/if}

<style>
	.list {
		gap: 0;
	}
	li {
		padding-block: 0.6rem;
	}
	li + li {
		border-block-start: 1px solid var(--gray-200);
	}
	li:first-child {
		padding-block-start: 0;
	}
	li:last-child {
		padding-block-end: 0;
	}
	p {
		margin-block: 0.15rem 0;
	}
</style>
