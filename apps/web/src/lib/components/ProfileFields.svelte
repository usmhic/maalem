<script lang="ts">
	import type { Translator } from '#lib/i18n/index.ts';
	import type { Category, District } from '#lib/types.ts';
	import CategoryIcon from '#lib/components/CategoryIcon.svelte';

	interface Values {
		display_name: string;
		headline: string;
		bio: string;
		categories: string[];
		districts: string[];
		years_experience: number;
		languages: string[];
		accepts_consultations: boolean;
		consultation_price: number;
		consultation_mode: string;
		consultation_duration_minutes: number;
	}

	let {
		t,
		values,
		categories,
		districts,
		languages
	}: {
		t: Translator;
		values: Values;
		categories: Category[];
		districts: District[];
		languages: readonly string[];
	} = $props();
	let consults = $derived(values.accepts_consultations);
</script>

<div class="field">
	<label for="display_name">{t('pro.displayName')}</label>
	<input
		id="display_name"
		name="display_name"
		required
		maxlength="120"
		value={values.display_name}
	/>
</div>
<div class="field">
	<label for="headline">{t('pro.headline')}</label>
	<input id="headline" name="headline" maxlength="160" value={values.headline} />
</div>
<div class="field">
	<label for="bio">{t('pro.bio')}</label>
	<textarea id="bio" name="bio" rows="5" maxlength="3000">{values.bio}</textarea>
</div>
<fieldset class="field">
	<legend>{t('pro.categories')}</legend>
	<div class="chips">
		{#each categories as c (c.slug)}
			<label class="chip check">
				<input
					type="checkbox"
					name="categories"
					value={c.slug}
					checked={values.categories.includes(c.slug)}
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
					checked={values.districts.includes(d.slug)}
				/>
				{d.name}
			</label>
		{/each}
	</div>
</fieldset>
<div class="grid two">
	<div class="field">
		<label for="years">{t('pro.years')}</label>
		<input
			id="years"
			name="years_experience"
			type="number"
			min="0"
			max="70"
			value={values.years_experience}
		/>
	</div>
	<fieldset class="field">
		<legend>{t('pro.languages')}</legend>
		<div class="chips">
			{#each languages as l (l)}
				<label class="chip check">
					<input
						type="checkbox"
						name="languages"
						value={l}
						checked={values.languages.includes(l)}
					/>
					{t(`languageNames.${l}`)}
				</label>
			{/each}
		</div>
	</fieldset>
</div>
<label class="check">
	<input type="checkbox" name="accepts_consultations" bind:checked={consults} />
	{t('pro.acceptsConsultations')}
</label>
{#if consults}
	<div class="grid three">
		<div class="field">
			<label for="cprice">{t('pro.consultationPrice')}</label>
			<input
				id="cprice"
				name="consultation_price"
				inputmode="decimal"
				value={values.consultation_price / 100}
			/>
		</div>
		<div class="field">
			<label for="cmode">{t('pro.consultationMode')}</label>
			<select id="cmode" name="consultation_mode" value={values.consultation_mode}>
				<option value="on_site">{t('book.onSite')}</option>
				<option value="remote">{t('book.remote')}</option>
				<option value="both">{t('pro.both')}</option>
			</select>
		</div>
		<div class="field">
			<label for="cdur">{t('pro.consultationDuration')}</label>
			<input
				id="cdur"
				name="consultation_duration_minutes"
				type="number"
				min="15"
				max="240"
				step="15"
				value={values.consultation_duration_minutes}
			/>
		</div>
	</div>
{/if}

<style>
	fieldset {
		border: 0;
		padding: 0;
		margin: 0;
	}
	legend {
		font-weight: 600;
		margin-block-end: 0.35rem;
	}
	.two,
	.three {
		grid-template-columns: repeat(auto-fit, minmax(14rem, 1fr));
	}
</style>
