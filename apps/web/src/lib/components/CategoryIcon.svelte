<script lang="ts" module>
	import AirVent from '@lucide/svelte/icons/air-vent';
	import BrickWall from '@lucide/svelte/icons/brick-wall';
	import Drill from '@lucide/svelte/icons/drill';
	import Droplets from '@lucide/svelte/icons/droplets';
	import Hammer from '@lucide/svelte/icons/hammer';
	import KeyRound from '@lucide/svelte/icons/key-round';
	import PaintRoller from '@lucide/svelte/icons/paint-roller';
	import PanelsTopLeft from '@lucide/svelte/icons/panels-top-left';
	import PlugZap from '@lucide/svelte/icons/plug-zap';
	import SprayCan from '@lucide/svelte/icons/spray-can';
	import Sprout from '@lucide/svelte/icons/sprout';
	import Truck from '@lucide/svelte/icons/truck';
	import WashingMachine from '@lucide/svelte/icons/washing-machine';
	import Wrench from '@lucide/svelte/icons/wrench';

	// The API names an icon for each service category; the mobile app has the same list.
	const ICONS: Record<string, typeof Wrench> = {
		plumbing: Wrench,
		electrical: PlugZap,
		ac: AirVent,
		appliance: WashingMachine,
		painting: PaintRoller,
		carpentry: Hammer,
		masonry: BrickWall,
		aluminium: PanelsTopLeft,
		locksmith: KeyRound,
		waterproofing: Droplets,
		cleaning: SprayCan,
		gardening: Sprout,
		handyman: Drill,
		moving: Truck
	};

	export const CATEGORY_ICONS = Object.keys(ICONS);
</script>

<script lang="ts">
	let { icon, size = 16 }: { icon: string; size?: number } = $props();
	const Icon = $derived(ICONS[icon] ?? Wrench);
</script>

<Icon {size} strokeWidth={1.75} aria-hidden="true" />
