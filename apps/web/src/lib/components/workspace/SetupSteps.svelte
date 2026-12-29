<!-- What is left to set up before a profile is complete, one step after the other. -->
<script lang="ts">
	import Check from '@lucide/svelte/icons/check';
	import type { Translator } from '#lib/i18n/index.ts';

	let { t, checklist }: { t: Translator; checklist: Record<string, boolean> } = $props();
	const LINKS: Record<string, string> = {
		services: '/pro/services',
		availability: '/pro/availability',
		bio: '/pro/profile',
		avatar: '/pro/profile#avatar',
		portfolio: '/pro/profile#portfolio',
		payout_account: '/pro/profile#payout'
	};
	// Services and hours come first: customers cannot book without them.
	const steps = $derived(Object.keys(LINKS).map((key) => ({ key, done: checklist[key] ?? false })));
	const done = $derived(steps.filter((step) => step.done).length);
	const next = $derived(steps.find((step) => !step.done)?.key);
</script>

{#if next}
	<section class="card stack-sm">
		<div class="spread">
			<h2>{t('pro.checklist')}</h2>
			<span class="small muted num">{t('pro.stepsDone', { done, all: steps.length })}</span>
		</div>
		<progress value={done} max={steps.length} aria-label={t('pro.checklist')}></progress>
		<ol class="list">
			{#each steps as step (step.key)}
				<li>
					<span class={['tick', step.done && 'done']} aria-hidden="true">
						{#if step.done}<Check size={14} strokeWidth={3} />{/if}
					</span>
					{#if step.done}
						<s class="muted">{t(`pro.check_${step.key}`)}</s>
					{:else}
						<a href={LINKS[step.key]}>{t(`pro.check_${step.key}`)}</a>
					{/if}
				</li>
			{/each}
		</ol>
		<a class="btn" href={LINKS[next]}>{t(`pro.check_${next}`)}</a>
	</section>
{/if}

<style>
	.list {
		gap: 0;
	}
	li {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		min-block-size: 40px;
	}
	progress {
		inline-size: 100%;
		block-size: 8px;
		border: 0;
		border-radius: 999px;
		background: var(--gray-200);
		overflow: hidden;
	}
	progress::-webkit-progress-bar {
		background: var(--gray-200);
	}
	progress::-webkit-progress-value {
		background: var(--blue-700);
	}
	progress::-moz-progress-bar {
		background: var(--blue-700);
	}
	.tick {
		display: grid;
		place-items: center;
		flex: none;
		inline-size: 1.5rem;
		block-size: 1.5rem;
		border: 2px solid var(--gray-300);
		border-radius: 50%;
	}
	.done {
		border-color: var(--green-100);
		background: var(--green-100);
		color: var(--green-700);
	}
</style>
