/**
 * The URL the app uses for a stored photo. Without S3_PUBLIC_URL it is a path
 * on this API (the app puts its API base URL in front).
 */
export function mediaUrl(key: string | null | undefined): string | null {
  if (!key) return null;
  const base = process.env.S3_PUBLIC_URL?.replace(/\/+$/, '');
  return base ? `${base}/${key}` : `/media/${key}`;
}
