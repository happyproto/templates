export function inScope(allowed: Set<string> | null, did: string): boolean {
  return allowed === null || allowed.has(did);
}
