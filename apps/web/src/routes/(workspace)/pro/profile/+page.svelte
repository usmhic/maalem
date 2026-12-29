<script lang="ts">
	import { enhance } from '$app/forms';
	import { translator } from '#lib/i18n/index.ts';
	import FormError from '#lib/components/FormError.svelte';
	import ProfileFields from '#lib/components/ProfileFields.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const t = $derived(translator(data.lang));
	const p = $derived(data.profile);
	const values = $derived({
		...p,
		categories: p.categories.map((c) => c.slug),
		districts: p.districts.map((d) => d.slug)
	});
</script>

<div class="page stack narrow">
	<PageHead {t} title={t('pro.profile')} />
	<FormError {form} {t} />

	<form
		method="post"
		action="?/profile"
		class="card stack"
		use:enhance={() =>
			({ update }) =>
				update({ reset: false })}
	>
		<ProfileFields
			{t}
			{values}
			categories={data.categories}
			districts={data.districts}
			languages={data.languages}
		/>
		<button class="btn">{t('common.save')}</button>
	</form>

	<section id="avatar" class="card stack-sm">
		<h2>{t('pro.avatar')}</h2>
		<div class="row">
			{#if p.avatar_url}
				<img class="avatar avatar-lg" src={p.avatar_url} alt="" />
			{:else}
				<span class="avatar avatar-lg" aria-hidden="true">{p.display_name.slice(0, 1)}</span>
			{/if}
			<form
				method="post"
				action="?/avatar"
				enctype="multipart/form-data"
				class="stack-sm"
				use:enhance
			>
				<input
					name="image"
					type="file"
					accept="image/jpeg,image/png,image/webp"
					required
					aria-label={t('proArea.changeAvatar')}
				/>
				<span class="hint">{t('proArea.uploadHint')}</span>
				<button class="btn btn-secondary">{t('proArea.changeAvatar')}</button>
			</form>
		</div>
	</section>

	<section id="portfolio" class="card stack">
		<h2>{t('pro.portfolio')}</h2>
		{#if p.portfolio.length}
			<ul class="gallery">
				{#each p.portfolio as photo (photo.id)}
					<li class="stack-sm">
						{#if photo.image_url}<img
								src={photo.image_url}
								alt={photo.caption}
								loading="lazy"
							/>{/if}
						<span class="small">{photo.caption}</span>
						<form method="post" action="?/deletePhoto" use:enhance>
							<input type="hidden" name="id" value={photo.id} />
							<button class="btn-link small">{t('proArea.deletePhoto')}</button>
						</form>
					</li>
				{/each}
			</ul>
		{/if}
		<form
			method="post"
			action="?/addPhoto"
			enctype="multipart/form-data"
			class="stack-sm"
			use:enhance
		>
			<div class="field">
				<label for="photo">{t('pro.addPhoto')}</label>
				<input
					id="photo"
					name="image"
					type="file"
					accept="image/jpeg,image/png,image/webp"
					required
				/>
				<span class="hint">{t('proArea.uploadHint')}</span>
			</div>
			<div class="field">
				<label for="caption">{t('pro.caption')}</label>
				<input id="caption" name="caption" maxlength="200" />
			</div>
			<div class="field">
				<label for="pcat">{t('book.category')}</label>
				<select id="pcat" name="category">
					<option value="">—</option>
					{#each p.categories as c (c.slug)}<option value={c.slug}>{c.name}</option>{/each}
				</select>
			</div>
			<button class="btn btn-secondary">{t('pro.addPhoto')}</button>
		</form>
	</section>

	<form
		id="payout"
		method="post"
		action="?/payout"
		class="card stack"
		use:enhance={() =>
			({ update }) =>
				update({ reset: false })}
	>
		<h2>{t('pro.payoutAccount')}</h2>
		{#if p.payout_rib_last4}<p class="small muted">
				{t('pro.ribSaved', { last4: p.payout_rib_last4 })}
			</p>{/if}
		<div class="field">
			<label for="holder">{t('pro.accountHolder')}</label>
			<input
				id="holder"
				name="payout_account_holder"
				value={p.payout_account_holder}
				required
				maxlength="120"
			/>
		</div>
		<div class="field">
			<label for="rib">{t('pro.rib')}</label>
			<input
				id="rib"
				name="payout_rib"
				inputmode="numeric"
				autocomplete="off"
				required
				pattern={'[0-9 ]{24,30}'}
				dir="ltr"
			/>
		</div>
		<button class="btn">{t('common.save')}</button>
	</form>
</div>

<style>
	.narrow > * {
		max-inline-size: 48rem;
	}
	.gallery {
		list-style: none;
		padding: 0;
		margin: 0;
		display: grid;
		gap: 0.75rem;
		grid-template-columns: repeat(auto-fill, minmax(9rem, 1fr));
	}
	.gallery img {
		inline-size: 100%;
		aspect-ratio: 1;
		object-fit: cover;
		border-radius: var(--radius);
	}
</style>
