<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import FormDialog from '#lib/components/workspace/FormDialog.svelte';
	import LocalizedFields from '#lib/components/workspace/LocalizedFields.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page stack">
	<PageHead {t} title={t('staff.cities')} text={t('staff.citiesText')}>
		{#if data.isAdmin}
			<FormDialog
				{t}
				action="add"
				label={t('staff.addCity')}
				title={t('staff.addCity')}
				text={t('staff.addCityText')}
				tone="primary"
			>
				<LocalizedFields {t} />
				<div class="grid">
					<div class="field">
						<label for="country">{t('staff.country')}</label>
						<input
							id="country"
							name="country"
							required
							pattern="[A-Za-z]{'{2}'}"
							maxlength="2"
							value={data.cities[0]?.country}
						/>
					</div>
					<div class="field">
						<label for="timezone">{t('staff.timezone')}</label>
						<input id="timezone" name="timezone" required value={data.cities[0]?.timezone} />
					</div>
				</div>
			</FormDialog>
		{/if}
	</PageHead>
	<FormError {form} {t} />
	<ul class="list grid">
		{#each data.cities as c (c.slug)}
			<li>
				<a class="card card-link stack-sm" href="/staff/cities/{c.slug}">
					<div class="spread">
						<strong>{c.name}</strong>
						<span class={['badge', c.is_active && 'badge-success']}>
							{t(c.is_active ? 'staff.open' : 'staff.closed')}
						</span>
					</div>
					<span class="small muted">
						{t('staff.districtCount', { n: c.districts })} ·
						{t('staff.proCount', { n: c.professionals })}
					</span>
				</a>
			</li>
		{/each}
	</ul>
</div>
