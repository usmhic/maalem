<!-- What describes a service category: names, icon, place in the list and price limit. -->
<script lang="ts">
	import CategoryIcon, { CATEGORY_ICONS } from '#lib/components/CategoryIcon.svelte';
	import type { Translator } from '#lib/i18n/index.ts';
	import LocalizedFields from './LocalizedFields.svelte';

	interface Values {
		icon: string;
		sort_order: number;
		consultation_price_max: number;
		[name: string]: unknown;
	}

	let {
		t,
		category = { icon: 'handyman', sort_order: 0, consultation_price_max: 20000 }
	}: { t: Translator; category?: Values } = $props();
	const id = $props.id();
</script>

<LocalizedFields {t} values={category} />
<LocalizedFields {t} field="description" values={category} />
<fieldset>
	<legend>{t('staff.icon')}</legend>
	<div class="chips">
		{#each CATEGORY_ICONS as icon (icon)}
			<label class="chip" title={icon}>
				<input
					type="radio"
					name="icon"
					value={icon}
					checked={icon === category.icon}
					aria-label={icon}
				/>
				<CategoryIcon {icon} size={20} />
			</label>
		{/each}
	</div>
</fieldset>
<div class="grid two">
	<div class="field">
		<label for="{id}-max">{t('staff.consultationMax')}</label>
		<input
			id="{id}-max"
			name="consultation_price_max"
			inputmode="decimal"
			value={category.consultation_price_max / 100}
		/>
	</div>
	<div class="field">
		<label for="{id}-order">{t('staff.order')}</label>
		<input
			id="{id}-order"
			name="sort_order"
			type="number"
			min="0"
			max="1000"
			value={category.sort_order}
		/>
	</div>
</div>

<style>
	.chip {
		padding-inline: 0.65rem;
	}
	.chip:has(:focus-visible) {
		outline: 3px solid var(--blue-600);
		outline-offset: 2px;
	}
	.two {
		gap: 0.75rem;
		grid-template-columns: repeat(auto-fit, minmax(12rem, 1fr));
	}
</style>
