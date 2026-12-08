import type { PageServerLoad } from './$types';
import { mockEntries, type DayEntry } from '$lib/day_entry';

export const load: PageServerLoad = async () => {
	const entries: DayEntry[] = mockEntries;
	return { entries };
};
