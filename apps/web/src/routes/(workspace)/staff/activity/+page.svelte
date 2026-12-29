<script lang="ts">
	import { translator } from '#lib/i18n/index.ts';
	import Pager from '#lib/components/Pager.svelte';
	import ActivityList from '#lib/components/workspace/ActivityList.svelte';
	import PageHead from '#lib/components/workspace/PageHead.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const t = $derived(translator(data.lang));
</script>

<div class="page stack">
	<PageHead {t} title={t('staff.activity')} text={t('staff.activityText')} />
	<ActivityList {t} items={data.activity.items} />
	<Pager page={data.page} count={data.activity.count} size={50} {t} />
</div>
