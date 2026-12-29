<!-- A button for something that counts at once: it opens a small window that says what will happen
     and sends the form. The browser opens the window itself, so it works without JavaScript. -->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import { enhance } from '$app/forms';
	import { page } from '$app/state';
	import { actionUrl } from '#lib/actions.ts';
	import FormError from '#lib/components/FormError.svelte';
	import type { Translator } from '#lib/i18n/index.ts';
	import type { FormFailure } from '#lib/types.ts';

	let {
		t,
		action,
		values = {},
		label,
		title,
		text = '',
		note = '',
		submit = label,
		tone = 'secondary',
		edit = false,
		children
	}: {
		t: Translator;
		/** The named form action of the page. */
		action: string;
		/** What the form sends without showing it. */
		values?: Record<string, string | number>;
		label: string;
		title: string;
		text?: string;
		/** Label of a free text to send along, if there is one. */
		note?: string;
		/** The button that sends the form, when it says more than the one that opens it. */
		submit?: string;
		tone?: 'primary' | 'secondary' | 'danger';
		/** The fields hold what exists already, and keep it after saving. */
		edit?: boolean;
		children?: Snippet;
	} = $props();
	const id = $props.id();
	let dialog = $state<HTMLElement>();
	let sending = $state(false);
	let failure = $state<FormFailure | null>(null);
</script>

<button
	type="button"
	class={['btn', tone !== 'primary' && 'btn-secondary', tone === 'danger' && 'quiet-danger']}
	popovertarget={id}
>
	{label}
</button>
<div
	bind:this={dialog}
	{id}
	popover="auto"
	role="dialog"
	aria-labelledby="{id}-title"
	ontoggle={(event) => {
		if (event.newState === 'open') failure = null;
	}}
>
	<form
		method="post"
		action={actionUrl(page.url, action)}
		class="stack"
		use:enhance={() => {
			sending = true;
			return async ({ result, update }) => {
				sending = false;
				if (result.type === 'failure') {
					failure = result.data ?? null;
					return;
				}
				dialog?.hidePopover();
				await update({ reset: !edit });
			};
		}}
	>
		<h2 id="{id}-title">{title}</h2>
		{#if text}<p class="muted">{text}</p>{/if}
		{#each Object.entries(values) as [name, value] (name)}
			<input type="hidden" {name} {value} />
		{/each}
		{@render children?.()}
		{#if note}
			<div class="field">
				<label for="{id}-note">{note} <span class="hint">({t('common.optional')})</span></label>
				<textarea id="{id}-note" name="note" rows="3" maxlength="255"></textarea>
			</div>
		{/if}
		<FormError form={failure} {t} />
		<div class="row end">
			<button type="button" class="btn btn-secondary" popovertarget={id} popovertargetaction="hide">
				{t('common.back')}
			</button>
			<button class={['btn', tone === 'danger' && 'btn-danger']} disabled={sending}>
				{submit}
			</button>
		</div>
	</form>
</div>

<style>
	.quiet-danger {
		color: var(--clay-600);
	}
	[popover] {
		inline-size: min(32rem, 100vw - 2rem);
		max-block-size: calc(100dvh - 2rem);
		margin: auto;
		padding: 1.25rem;
		border: 0;
		border-radius: var(--radius-lg);
		box-shadow: 0 20px 60px rgb(15 23 42 / 30%);
		color: var(--ink-900);
		font-size: 1rem;
		text-align: start;
	}
	[popover]::backdrop {
		background: rgb(15 23 42 / 50%);
	}
	textarea {
		min-block-size: 4.5rem;
	}
	.end {
		justify-content: end;
	}
</style>
