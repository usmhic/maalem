<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { dateTime } from '#lib/format.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page stack">
	<h1>{t('messages.title')}</h1>
	{#if data.conversations.length}
		<ul class="list">
			{#each data.conversations as c (c.id)}
				<li>
					<a class="card card-link spread" href="/messages/{c.id}">
						<div class="stack-sm">
							<strong>{c.counterpart_name}</strong>
							<span class="small muted" dir="auto">{c.last_message ?? ''}</span>
						</div>
						<div class="stack-sm" style="justify-items: end">
							{#if c.unread_count}<span class="badge badge-danger">{c.unread_count}</span>{/if}
							<span class="small muted num">{dateTime(c.last_message_at, data.lang)}</span>
						</div>
					</a>
				</li>
			{/each}
		</ul>
	{:else}
		<p class="card empty">{t('messages.empty')}</p>
	{/if}
</div>
