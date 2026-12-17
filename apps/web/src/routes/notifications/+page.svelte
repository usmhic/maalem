<script lang="ts">
	import { enhance } from '$app/forms';
	import { translator } from '#lib/i18n/index.ts';
	import { dateTime } from '#lib/format.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const link = (path: unknown) =>
		typeof path === 'string' ? path.replace(/^\/pro\/bookings\//, '/bookings/') : '/notifications';
</script>

<div class="page stack">
	<div class="spread">
		<h1>{t('notifications.title')}</h1>
		<form method="post" action="?/readAll" use:enhance>
			<button class="btn btn-secondary">{t('notifications.markAll')}</button>
		</form>
	</div>
	{#if data.notifications.items.length}
		<ul class="list">
			{#each data.notifications.items as n (n.id)}
				<li>
					<a class="card card-link stack-sm" class:unread={!n.read_at} href={link(n.data.path)}>
						<div class="spread">
							<strong>{n.title}</strong><span class="small muted num">
								{dateTime(n.created_at, data.lang)}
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
		border-inline-start: 4px solid var(--teal-700);
	}
</style>
