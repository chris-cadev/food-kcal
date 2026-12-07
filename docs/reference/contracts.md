# Reference — contratos y rutas

## Log (cola offline → LLM)

```ts
type PendingLog = {
  id: string; createdAt: string; // ISO
  kind: "photo" | "text";
  photoPath?: string; text?: string;
  status: "pending" | "enriched";
  kcal?: number; macros?: { c: number; f: number; p: number };
};
```

## Fridge

```ts
type Fridge = { id: string; name: string; ownerId: string; hostId: string };
type FridgeMember = { fridgeId: string; userId: string; canShare: boolean };
type FridgeItem = { id: string; fridgeId: string; name: string; tengo: boolean; qty?: string; photoPath?: string };
```

## Deep links

- `app://log/scan`, `app://log/text`, `app://fridge/photo`
