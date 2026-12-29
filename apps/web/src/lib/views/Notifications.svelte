<script lang="ts">
	import { enhance } from '$app/forms';
	import type { Translator } from '#lib/i18n/index.ts';
	import { dateTime } from '#lib/format.ts';
	import type { Notification } from '#lib/types.ts';

	let { t, items }: { t: Translator; items: Notification[] } = $props();
	const link = (path: unknown) => (typeof path === 'string' ? path : '');
</script>

<div class="page stack">
	<div class="spread">
		<h1>{t('notifications.title')}</h1>
		<form method="post" action="?/readAll" use:enhance>
			<button class="btn btn-secondary">{t('notifications.markAll')}</button>
		</form>
	</div>
	{#if items.length}
		<ul class="list">
			{#each items as n (n.id)}
				<li>
					<a class="card card-link stack-sm" class:unread={!n.read_at} href={link(n.data.path)}>
						<div class="spread">
							<strong>{n.title}</strong><span class="small muted num">
								{dateTime(n.created_at, t.lang)}
							</span>
						</div>
						<span>{n.body}</span>
					</a>
				</li>
			{/each}
		</ul>
	{:else}
		<p class="card empty">{t('notifications.empty')}</p>
	{/if}
</div>

<style>
	.unread {
		border-inline-start: 4px solid var(--blue-700);
	}
</style>
