<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { date } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import Pager from '#lib/components/Pager.svelte';
	import Stars from '#lib/components/Stars.svelte';
	import Filters from '#lib/components/workspace/Filters.svelte';
	import FormDialog from '#lib/components/workspace/FormDialog.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import Tabs from '#lib/components/workspace/Tabs.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const TONES: Record<string, string> = {
		pending: 'badge-warn',
		approved: 'badge-success',
		suspended: 'badge-danger',
		rejected: 'badge-danger'
	};
	const tabs = $derived(
		data.statuses.map((status) => ({
			value: status,
			href: `?status=${status}`,
			label: status === 'all' ? t('staff.allOfThem') : t(`providerStatus.${status}`)
		}))
	);
</script>

<div class="page stack">
	<PageHead {t} title={t('staff.professionals')} text={t('staff.professionalsText')} />
	<Tabs label={t('common.status')} {tabs} current={data.status} />
	<Filters {t} search={t('staff.searchPeople')} keep={{ status: data.status }} />
	<FormError {form} {t} />
	{#if data.providers.items.length}
		<ul class="list rows">
			{#each data.providers.items as p (p.slug)}
				<li class="card">
					<div class="stack-sm">
						<div class="row">
							<strong dir="auto">{p.display_name}</strong>
							<span class={['badge', TONES[p.status]]}>{t(`providerStatus.${p.status}`)}</span>
							{#if p.is_verified}
								<span class="badge badge-info">{t('common.verified')}</span>
							{/if}
						</div>
						<span class="small">
							{p.categories.map((slug) => data.categories[slug] ?? slug).join(', ')} ·
							{data.cities[p.city] ?? p.city}
						</span>
						<span class="small">
							{p.email}{#if p.phone}
								&nbsp;· <span dir="ltr">{p.phone}</span>{/if}
						</span>
						<span class="small muted">
							{t('staff.joined', { date: date(p.created_at, data.lang) })} ·
							<a href="/staff/bookings?q={encodeURIComponent(p.email)}">
								{t('common.jobs', { n: p.completed_jobs })}
							</a>
							{#if p.rating_count}
								· <Stars value={p.rating_avg} count={p.rating_count} newLabel="" />
							{/if}
						</span>
					</div>
					<div class="row">
						{#if p.status === 'approved'}
							<a class="btn btn-secondary" href="/pros/{p.slug}">{t('staff.viewProfile')}</a>
						{:else}
							<FormDialog
								{t}
								action="approve"
								values={{ slug: p.slug }}
								label={t('staff.approve')}
								title={t('staff.approveTitle', { name: p.display_name })}
								text={t('staff.approveText')}
								tone="primary"
							/>
						{/if}
						<FormDialog
							{t}
							action="verify"
							values={{ slug: p.slug, verified: String(!p.is_verified) }}
							label={t(p.is_verified ? 'staff.unverify' : 'staff.verify')}
							title={t(p.is_verified ? 'staff.unverify' : 'staff.verifyTitle', {
								name: p.display_name
							})}
							text={t('staff.verifyText')}
						/>
						{#if p.status === 'pending' || p.status === 'approved'}
							{@const pending = p.status === 'pending'}
							<FormDialog
								{t}
								action="refuse"
								values={{ slug: p.slug, status: pending ? 'rejected' : 'suspended' }}
								label={t(pending ? 'staff.reject' : 'staff.suspend')}
								title={t(pending ? 'staff.rejectTitle' : 'staff.suspendTitle', {
									name: p.display_name
								})}
								text={t(pending ? 'staff.rejectText' : 'staff.suspendProfileText')}
								note={t('staff.noteToThem')}
								tone="danger"
							/>
						{/if}
					</div>
				</li>
			{/each}
		</ul>
		<Pager page={data.page} count={data.providers.count} size={50} {t} />
	{:else}
		<p class="card empty">{t('workspace.noMatch')}</p>
	{/if}
</div>
