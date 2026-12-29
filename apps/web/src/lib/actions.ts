/** Address of a named form action that keeps the filters of the page, for browsers without JavaScript. */
export function actionUrl(url: { search: string }, name: string): string {
	const query = new URLSearchParams(url.search);
	for (const key of [...query.keys()]) if (key.startsWith('/')) query.delete(key);
	const rest = query.toString();
	return `?/${name}${rest ? `&${rest}` : ''}`;
}
