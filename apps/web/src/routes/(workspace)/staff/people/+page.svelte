<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import { date } from '#lib/format.ts';
	import FormError from '#lib/components/FormError.svelte';
	import Pager from '#lib/components/Pager.svelte';
	import Filters from '#lib/components/workspace/Filters.svelte';
	import FormDialog from '#lib/components/workspace/FormDialog.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const role = (roles: string[]) => (roles.includes('admin') ? 'admin' : 'staff');
	const options = (name: string, values: string[]) =>
		values.map((value) => ({ value, label: t(`staff.${name}.${value}`) }));
</script>

<div class="page stack">
	<PageHead {t} title={t('staff.accounts')} text={t('staff.accountsText')} />
	<Filters
		{t}
		search={t('staff.searchPeople')}
		choices={[
			{
				name: 'role',
				label: t('staff.role'),
				options: options('roles', ['customer', 'provider', 'staff'])
			},
			{
				name: 'state',
				label: t('common.status'),
				options: options('states', ['active', 'suspended'])
			}
		]}
	/>
	<FormError {form} {t} />
	{#if data.users.items.length}
		<ul class="list rows">
			{#each data.users.items as u (u.id)}
				{@const isStaff = u.roles.includes('staff')}
				<li class="card">
					<div class="stack-sm">
						<div class="row">
							<strong dir="auto">{u.full_name}</strong>
							{#if isStaff}
								<span class="badge badge-info">{t(`staff.roles.${role(u.roles)}`)}</span>
							{/if}
							{#if u.provider_name}
								<span class="badge">{t('staff.roles.provider')}</span>
							{/if}
							{#if !u.is_active}
								<span class="badge badge-danger">{t('staff.states.suspended')}</span>
							{/if}
						</div>
						<span class="small">
							{u.email}{#if u.phone}
								&nbsp;· <span dir="ltr">{u.phone}</span>{/if}{#if u.city}
								&nbsp;· {u.city}{/if}
						</span>
						<span class="small muted">
							{t('staff.joined', { date: date(u.date_joined, data.lang) })} ·
							{#if u.provider_name}
								<a href="/staff/professionals?status=all&q={encodeURIComponent(u.email)}">
									{u.provider_name}
								</a>
							{:else}
								<a href="/staff/bookings?q={encodeURIComponent(u.email)}">
									{t('staff.bookingCount', { n: u.bookings })}
								</a>
							{/if}
						</span>
					</div>
					{#if u.id !== data.user?.id && (data.isAdmin || !isStaff)}
						<div class="row">
							{#if data.isAdmin}
								<FormDialog
									{t}
									action="setStaff"
									values={{ id: u.id, is_staff: String(!isStaff) }}
									label={t(isStaff ? 'staff.removeStaff' : 'staff.makeStaff')}
									title={t(isStaff ? 'staff.removeStaffTitle' : 'staff.makeStaffTitle', {
										name: u.full_name
									})}
									text={t(isStaff ? 'staff.removeStaffText' : 'staff.makeStaffText')}
								/>
							{/if}
							{#if u.is_active}
								<FormDialog
									{t}
									action="suspend"
									values={{ id: u.id }}
									label={t('staff.suspend')}
									title={t('staff.suspendTitle', { name: u.full_name })}
									text={t('staff.suspendText')}
									note={t('staff.noteToThem')}
									tone="danger"
								/>
							{:else}
								<FormDialog
									{t}
									action="restore"
									values={{ id: u.id }}
									label={t('staff.restore')}
									title={t('staff.restoreTitle', { name: u.full_name })}
									text={t('staff.restoreText')}
								/>
							{/if}
						</div>
					{/if}
				</li>
			{/each}
		</ul>
		<Pager page={data.page} count={data.users.count} size={50} {t} />
	{:else}
		<p class="card empty">{t('workspace.noMatch')}</p>
	{/if}
</div>
