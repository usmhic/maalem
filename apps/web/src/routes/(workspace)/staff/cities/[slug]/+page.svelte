<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import FormDialog from '#lib/components/workspace/FormDialog.svelte';
	import LocalizedFields from '#lib/components/workspace/LocalizedFields.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const c = $derived(data.city);
	const otherNames = (names: { name: string; name_fr: string; name_ar: string }) =>
		[names.name_fr, names.name_ar].filter((name) => name !== names.name).join(' · ');
</script>

<div class="page stack">
	<a class="link" href="/staff/cities">‹ {t('staff.cities')}</a>
	<PageHead
		{t}
		title={c.name}
		text="{t(c.is_active ? 'staff.open' : 'staff.closed')} · {t('staff.proCount', {
			n: c.professionals
		})}"
	>
		{#if data.isAdmin}
			<FormDialog
				{t}
				action="rename"
				label={t('common.edit')}
				title={t('staff.editNames')}
				submit={t('common.save')}
				edit
			>
				<LocalizedFields {t} values={c} />
			</FormDialog>
			<FormDialog
				{t}
				action="open"
				values={{ is_active: String(!c.is_active) }}
				label={t(c.is_active ? 'staff.closeCity' : 'staff.openCity')}
				title={t(c.is_active ? 'staff.closeCityTitle' : 'staff.openCityTitle', { name: c.name })}
				text={t(c.is_active ? 'staff.closeCityText' : 'staff.openCityText')}
				tone={c.is_active ? 'danger' : 'primary'}
			/>
		{/if}
	</PageHead>
	<FormError {form} {t} />
	<section class="stack-sm">
		<div class="spread">
			<h2>{t('staff.districts')}</h2>
			{#if data.isAdmin}
				<FormDialog
					{t}
					action="addDistrict"
					label={t('staff.addDistrict')}
					title={t('staff.addDistrict')}
				>
					<LocalizedFields {t} />
				</FormDialog>
			{/if}
		</div>
		{#if c.district_list.length}
			<ul class="list rows">
				{#each c.district_list as d (d.id)}
					<li class="card">
						<div>
							<strong>{d.name}</strong>
							{#if !d.is_active}<span class="badge">{t('staff.closed')}</span>{/if}
							<br /><span class="small muted">{otherNames(d)}</span>
						</div>
						{#if data.isAdmin}
							<div class="row">
								<FormDialog
									{t}
									action="district"
									values={{ id: d.id }}
									label={t('common.edit')}
									title={t('staff.editNames')}
									submit={t('common.save')}
									edit
								>
									<LocalizedFields {t} values={d} />
								</FormDialog>
								<FormDialog
									{t}
									action="district"
									values={{ id: d.id, is_active: String(!d.is_active) }}
									label={t(d.is_active ? 'staff.close' : 'staff.reopen')}
									title={t(d.is_active ? 'staff.closeDistrictTitle' : 'staff.openCityTitle', {
										name: d.name
									})}
									text={t(d.is_active ? 'staff.closeDistrictText' : 'staff.openDistrictText')}
									tone={d.is_active ? 'danger' : 'secondary'}
								/>
							</div>
						{/if}
					</li>
				{/each}
			</ul>
		{:else}
			<p class="card empty">{t('staff.noDistrict')}</p>
		{/if}
	</section>
</div>
