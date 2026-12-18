/** A workshop's authorized-person ID as stored in S3. */
export interface StoredAuthorizedId {
  key: string;
  fileName: string;
  contentType: string;
  size: number;
}

/** The WorkshopProfile columns for an uploaded ID (status PENDING). */
export function authorizedIdColumns(file: StoredAuthorizedId) {
  return {
    authorizedIdKey: file.key,
    authorizedIdFileName: file.fileName,
    authorizedIdContentType: file.contentType,
    authorizedIdSize: file.size,
    authorizedIdStatus: 'PENDING' as const,
    authorizedIdUploadedAt: new Date(),
  };
}

/** What the app sees: never the storage key. */
export function authorizedIdSummary(file: StoredAuthorizedId) {
  return {
    fileName: file.fileName,
    contentType: file.contentType,
    size: file.size,
    status: 'PENDING' as const,
  };
}
