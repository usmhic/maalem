<!-- A text in the four languages. English and Spanish fall back to French. -->
<script lang="ts">
	import { LANGUAGES, dir, type Translator } from '#lib/i18n/index.ts';

	let {
		t,
		field = 'name',
		values = {}
	}: {
		t: Translator;
		field?: 'name' | 'description';
		/** What exists already: `name_fr`, `name_ar`… */
		values?: Record<string, unknown>;
	} = $props();
	const id = $props.id();
	const required = (code: string) => field === 'name' && (code === 'fr' || code === 'ar');
</script>

<div class="grid fields">
	{#each LANGUAGES as { code, name } (code)}
		<div class="field">
			<label for="{id}-{code}">
				{t(`staff.${field}In`, { language: name })}
				{#if !required(code)}<span class="hint">({t('common.optional')})</span>{/if}
			</label>
			<input
				id="{id}-{code}"
				name="{field}_{code}"
				lang={code}
				dir={dir(code)}
				required={required(code)}
				minlength={required(code) ? 2 : undefined}
				maxlength={field === 'name' ? 120 : 255}
				value={values[`${field}_${code}`] ?? ''}
			/>
		</div>
	{/each}
</div>

<style>
	.fields {
		gap: 0.75rem;
		grid-template-columns: repeat(auto-fit, minmax(12rem, 1fr));
	}
</style>
