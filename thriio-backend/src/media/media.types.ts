export const MEDIA_CLEANUP_QUEUE = 'media-cleanup';

export type ImageKind = 'avatar' | 'logo';

/** Folder in the bucket for each kind of photo. */
export const IMAGE_FOLDERS = { avatar: 'avatars', logo: 'logos' } as const;

export interface DeleteObjectJob {
  key: string;
}
