<script lang="ts">
	import { enhance } from '$app/forms';
	import type { Translator } from '#lib/i18n/index.ts';
	import { dateTime } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { Conversation, FormFailure, Message } from '#lib/types.ts';

	let {
		t,
		conversation: c,
		messages,
		form
	}: {
		t: Translator;
		conversation: Conversation;
		messages: Message[];
		form: FormFailure | null;
	} = $props();
</script>

<div class="page stack thread">
	<div class="spread">
		<h1>{c.counterpart_name}</h1>
		{#if c.viewer_role === 'customer'}<a class="link" href="/pros/{c.provider_slug}">
				{t('provider.view')} ›
			</a>{/if}
	</div>
	<ol class="list messages" aria-live="polite">
		{#each messages as m (m.id)}
			<li class="bubble" class:mine={m.mine}>
				<p dir="auto">{m.body}</p>
				<span class="small muted num">{dateTime(m.created_at, t.lang)}</span>
			</li>
		{/each}
	</ol>
	<FormError {form} {t} />
	<form method="post" class="row composer" use:enhance>
		<label class="visually-hidden" for="body">{t('messages.placeholder')}</label>
		<textarea
			id="body"
			name="body"
			required
			maxlength="2000"
			placeholder={t('messages.placeholder')}></textarea>
		<button class="btn">{t('common.send')}</button>
	</form>
</div>

<style>
	.thread {
		max-inline-size: 46rem;
	}
	.messages {
		gap: 0.5rem;
	}
	.bubble {
		max-inline-size: 80%;
		background: #fff;
		padding: 0.6rem 0.9rem;
		border-radius: var(--radius);
		box-shadow: var(--shadow);
		justify-self: start;
		white-space: pre-line;
	}
	.bubble.mine {
		justify-self: end;
		background: var(--blue-100);
	}
	.bubble p {
		margin: 0;
	}
	.composer {
		align-items: end;
		flex-wrap: nowrap;
	}
	.composer textarea {
		flex: 1;
		min-block-size: 3rem;
	}
</style>
