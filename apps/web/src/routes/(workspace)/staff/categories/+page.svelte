<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { mad } from '#lib/format.ts';
	import CategoryIcon from '#lib/components/CategoryIcon.svelte';
	import FormError from '#lib/components/FormError.svelte';
	import CategoryFields from '#lib/components/workspace/CategoryFields.svelte';
	import FormDialog from '#lib/components/workspace/FormDialog.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page stack">
	<PageHead {t} title={t('staff.categories')} text={t('staff.categoriesText')}>
		{#if data.isAdmin}
			<FormDialog
				{t}
				action="add"
				label={t('staff.addCategory')}
				title={t('staff.addCategory')}
				tone="primary"
			>
				<CategoryFields {t} />
			</FormDialog>
		{/if}
	</PageHead>
	<FormError {form} {t} />
	<ul class="list rows">
		{#each data.categories as c (c.slug)}
			<li class="card">
				<div class="category">
					<span class="icon"><CategoryIcon icon={c.icon} size={22} /></span>
					<div>
						<strong>{c.name}</strong>
						{#if !c.is_active}<span class="badge">{t('staff.closed')}</span>{/if}
						<br />
						<span class="small muted">
							{t('staff.proCount', { n: c.professionals })} ·
							{t('staff.consultationUpTo', { price: mad(c.consultation_price_max, data.lang) })}
						</span>
					</div>
				</div>
				{#if data.isAdmin}
					<div class="row">
						<FormDialog
							{t}
							action="edit"
							values={{ slug: c.slug }}
							label={t('common.edit')}
							title={t('staff.editCategory', { name: c.name })}
							submit={t('common.save')}
							edit
						>
							<CategoryFields {t} category={c} />
						</FormDialog>
						<FormDialog
							{t}
							action="edit"
							values={{ slug: c.slug, is_active: String(!c.is_active) }}
							label={t(c.is_active ? 'staff.close' : 'staff.reopen')}
							title={t(c.is_active ? 'staff.closeCategoryTitle' : 'staff.openCategoryTitle', {
								name: c.name
							})}
							text={t(c.is_active ? 'staff.closeCategoryText' : 'staff.openCategoryText')}
							tone={c.is_active ? 'danger' : 'secondary'}
						/>
					</div>
				{/if}
			</li>
		{/each}
	</ul>
</div>

<style>
	.category {
		display: flex;
		gap: 0.9rem;
		align-items: center;
	}
	.icon {
		display: grid;
		place-items: center;
		flex: none;
		inline-size: 44px;
		block-size: 44px;
		border-radius: 12px;
		background: var(--blue-50);
		color: var(--blue-700);
	}
</style>
