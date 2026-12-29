<!-- The trades of a professional and the districts they serve, as chips to tick. -->
<script lang="ts">
	import type { Translator } from '#lib/i18n/index.ts';
	import type { Category, District } from '#lib/types.ts';
	import CategoryIcon from './CategoryIcon.svelte';

	let {
		t,
		categories,
		districts,
		chosen = { categories: [], districts: [] }
	}: {
		t: Translator;
		categories: Category[];
		districts: District[];
		chosen?: { categories: string[]; districts: string[] };
	} = $props();
</script>

<fieldset class="field">
	<legend>{t('pro.categories')}</legend>
	<div class="chips">
		{#each categories as c (c.slug)}
			<label class="chip check">
				<input
					type="checkbox"
					name="categories"
					value={c.slug}
					checked={chosen.categories.includes(c.slug)}
				/>
				<CategoryIcon icon={c.icon} />
				{c.name}
			</label>
		{/each}
	</div>
</fieldset>
<fieldset class="field">
	<legend>{t('pro.districts')}</legend>
	<span class="hint">{t('pro.districtsHint')}</span>
	<div class="chips">
		{#each districts as d (d.slug)}
			<label class="chip check">
				<input
					type="checkbox"
					name="districts"
					value={d.slug}
					checked={chosen.districts.includes(d.slug)}
				/>
				{d.name}
			</label>
		{/each}
	</div>
</fieldset>
