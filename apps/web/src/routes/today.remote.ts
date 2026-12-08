import { query } from '$app/server';
import { env } from '$env/dynamic/private';
import * as v from 'valibot';
import { DayEntrySchema, mockEntries } from '$lib/day_entry';

// Service api base injected per environment (host/port live here, never
// hardcoded). Empty means local-only: serve mocks like before the api.
const API_BASE = (env.API_BASE_URL ?? '').replace(/\/$/, '');

const TodayArgsSchema = v.object({
	deviceId: v.optional(v.string(), ''),
	since: v.optional(v.string(), '')
});

export const listToday = query(TodayArgsSchema, async ({ deviceId, since }) => {
	if (API_BASE !== '' && deviceId !== '') {
		try {
			const params = new URLSearchParams({ deviceId });
			if (since !== '') params.set('since', since);
			const res = await fetch(`${API_BASE}/v1/logs?${params}`);
			if (res.ok) {
				const raw: unknown = await res.json();
				return v.parse(v.array(DayEntrySchema), raw);
			}
		} catch {
			// Offline or api down: fall through to mocks.
		}
	}
	return mockEntries;
});
