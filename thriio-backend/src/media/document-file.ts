import { HttpStatus } from '@nestjs/common';
import sharp from 'sharp';
import { apiError } from '../common/api-error.js';

/** Verification documents: PDF, JPG or PNG, at most 10 MB. */
export const MAX_DOCUMENT_BYTES = 10 * 1024 * 1024;

export interface CheckedDocument {
  body: Buffer;
  contentType: 'application/pdf' | 'image/jpeg' | 'image/png';
  extension: 'pdf' | 'jpg' | 'png';
}

export function invalidDocumentFile() {
  return apiError(
    HttpStatus.BAD_REQUEST,
    'INVALID_FILE',
    'Send a PDF, JPG or PNG file under 10 MB',
  );
}

/**
 * Checks the real file type from its first bytes. Photos are re-encoded,
 * which drops hidden data such as GPS position; PDFs are kept as sent.
 */
export async function checkDocumentFile(
  buffer: Buffer,
): Promise<CheckedDocument> {
  if (buffer.length === 0 || buffer.length > MAX_DOCUMENT_BYTES) {
    throw invalidDocumentFile();
  }

  if (buffer.subarray(0, 5).toString('latin1') === '%PDF-') {
    return { body: buffer, contentType: 'application/pdf', extension: 'pdf' };
  }

  try {
    const image = sharp(buffer, { limitInputPixels: 60_000_000 });
    const { format } = await image.metadata();
    if (format === 'jpeg') {
      const body = await image.rotate().jpeg({ quality: 90 }).toBuffer();
      return { body, contentType: 'image/jpeg', extension: 'jpg' };
    }
    if (format === 'png') {
      const body = await image.rotate().png().toBuffer();
      return { body, contentType: 'image/png', extension: 'png' };
    }
  } catch {
    // Not an image sharp can read.
  }
  throw invalidDocumentFile();
}

/** Keeps the name the user knows, without paths or odd characters. */
export function cleanDocumentFileName(
  name: string | undefined,
  extension: string,
) {
  const base = (name ?? '')
    .split(/[\\/]/)
    .pop()!
    .replace(/\.[^.]*$/, '')
    .replace(/[^\p{L}\p{N} ._()-]/gu, '')
    .trim()
    .slice(0, 80);
  return `${base || 'document'}.${extension}`;
}
