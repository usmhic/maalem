<script lang="ts">
	import type { Translator } from '#lib/i18n/index.ts';
	import { dateTime } from '#lib/format.ts';
	import type { Area } from '#lib/home.ts';
	import type { Conversation } from '#lib/types.ts';

	let { t, conversations, area }: { t: Translator; conversations: Conversation[]; area: Area } =
		$props();
</script>

<div class="page stack">
	<h1>{t('messages.title')}</h1>
	{#if conversations.length}
		<ul class="list">
			{#each conversations as c (c.id)}
				<li>
					<a class="card card-link conversation" href="{area}/messages/{c.id}">
						<div class="stack-sm">
							<strong>{c.counterpart_name}</strong>
							<span class="small muted last" dir="auto">
								{c.last_message ?? t('messages.none')}
							</span>
						</div>
						<div class="stack-sm when">
							{#if c.last_message_at}<span class="small muted num">
									{dateTime(c.last_message_at, t.lang)}
								</span>{/if}
							{#if c.unread_count}<span class="badge badge-danger">{c.unread_count}</span>{/if}
						</div>
					</a>
				</li>
			{/each}
		</ul>
	{:else}
		<p class="card empty">{t('messages.empty')}</p>
	{/if}
</div>

<style>
	.conversation {
		display: flex;
		justify-content: space-between;
		gap: 1rem;
	}
	.conversation > :first-child {
		min-inline-size: 0;
	}
	.last {
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.when {
		flex: none;
		align-content: start;
		justify-items: end;
	}
</style>
