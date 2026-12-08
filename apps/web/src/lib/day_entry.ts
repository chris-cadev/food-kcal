import * as v from 'valibot';

/**
 * Shared log contract between TypeScript and Dart.
 * Mirrors `apps/mobile/lib/features/log/day_entry.dart` field by field:
 * `id/serverId/name/status/kcal/macros{c,f,p}/updatedAt`, `since` always
 * UTC RFC3339. Any shape change MUST land on both sides together.
 */
export const DayEntryStatusSchema = v.union([
	v.literal('pending'),
	v.literal('enriched')
]);
export type DayEntryStatus = v.InferOutput<typeof DayEntryStatusSchema>;

export const DayEntrySchema = v.object({
	id: v.string(),
	serverId: v.nullable(v.string()),
	name: v.string(),
	status: DayEntryStatusSchema,
	kcal: v.nullable(v.number()),
	macros: v.nullable(
		v.object({
			c: v.nullable(v.number()),
			f: v.nullable(v.number()),
			p: v.nullable(v.number())
		})
	),
	updatedAt: v.string()
});
export type DayEntry = v.InferOutput<typeof DayEntrySchema>;

export const mockEntries: DayEntry[] = [
	{
		id: '1',
		serverId: null,
		name: 'Huevo cocido',
		status: 'enriched',
		kcal: 640,
		macros: { c: 2, f: 42, p: 52 },
		updatedAt: new Date().toISOString()
	},
	{
		id: '2',
		serverId: null,
		name: 'Foto almuerzo',
		status: 'pending',
		kcal: null,
		macros: null,
		updatedAt: new Date().toISOString()
	}
];
