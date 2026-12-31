export function parseUri(uri: string): { did: string; collection: string } | null {
  const match = /^at:\/\/([^/]+)\/([^/]+)\/[^/]+$/.exec(uri);
  return match ? { did: match[1], collection: match[2] } : null;
}
