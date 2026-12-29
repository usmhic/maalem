// Where each kind of user works: customers on the site, professionals and staff in their own space.
/** The start of the addresses of each side's pages. */
export const AREAS = { customer: '', provider: '/pro', staff: '/staff' } as const;
export type Area = (typeof AREAS)[keyof typeof AREAS];

type WithRoles = { roles: string[] };

/** The first page of a user's space. */
export function homePath(user: WithRoles | null): string {
	if (user?.roles.includes('staff')) return '/staff';
	return user?.roles.includes('provider') ? '/pro' : '/';
}

/** The page of this site asked for with `?next=`, if any. */
export function nextPath(url: URL): string | null {
	const next = url.searchParams.get('next');
	return next?.startsWith('/') && !next.startsWith('//') ? next : null;
}

/** Where someone goes after signing in. */
export const landingPath = (url: URL, user: WithRoles | null): string =>
	nextPath(url) ?? homePath(user);
