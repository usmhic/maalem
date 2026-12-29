import { describe, expect, it } from 'vitest';
import { actionUrl } from './actions';
import { niceCeiling } from './chart';
import { homePath, landingPath } from './home';

describe('actionUrl', () => {
	it('keeps the filters and drops the action before', () => {
		const url = new URL('http://maalem.test/staff/people?/suspend&q=amina&page=2');
		expect(actionUrl(url, 'restore')).toBe('?/restore&q=amina&page=2');
		expect(actionUrl(new URL('http://maalem.test/staff'), 'approve')).toBe('?/approve');
	});
});

describe('niceCeiling', () => {
	it('gives round tops that halve to whole numbers', () => {
		expect([0, 1, 3, 9, 11, 47, 130, 950].map(niceCeiling)).toEqual([
			2, 2, 4, 10, 20, 50, 200, 1000
		]);
	});
});

describe('where people land after signing in', () => {
	const at = (path: string) => new URL(path, 'http://maalem.test');

	it('is the space of their role', () => {
		expect(homePath(null)).toBe('/');
		expect(homePath({ roles: ['customer'] })).toBe('/');
		expect(homePath({ roles: ['customer', 'provider'] })).toBe('/pro');
		expect(homePath({ roles: ['customer', 'staff', 'admin'] })).toBe('/staff');
	});

	it('is the page they asked for, if it is on this site', () => {
		const pro = { roles: ['customer', 'provider'] };
		expect(landingPath(at('/login?next=/pros/youssef'), pro)).toBe('/pros/youssef');
		expect(landingPath(at('/login'), pro)).toBe('/pro');
		expect(landingPath(at('/login?next=//evil.test'), pro)).toBe('/pro');
		expect(landingPath(at('/login?next=https://evil.test'), pro)).toBe('/pro');
	});
});
