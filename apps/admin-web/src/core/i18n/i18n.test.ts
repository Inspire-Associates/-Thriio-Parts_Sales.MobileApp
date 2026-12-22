import { describe, expect, it } from 'vitest';
import { formatFileSize } from '@/core/utils/money';
import en from './en.json';
import fr from './fr.json';
import i18n, { DEFAULT_LANGUAGE, localeOf } from './index';

/** Every key path of a translation file, arrays counted as one value. */
const keys = (node: unknown, prefix = ''): string[] =>
  node && typeof node === 'object' && !Array.isArray(node)
    ? Object.entries(node).flatMap(([k, v]) => keys(v, prefix ? `${prefix}.${k}` : k))
    : [prefix];

describe('translations', () => {
  it('French and English have the same keys', () => {
    expect(keys(fr).sort()).toEqual(keys(en).sort());
  });

  it('starts in French', () => {
    expect(DEFAULT_LANGUAGE).toBe('fr');
    expect(i18n.language).toBe('fr');
    expect(i18n.t('app.signOut')).toBe('Se déconnecter');
  });

  it('formats in the chosen language', () => {
    expect(localeOf('en')).toBe('en-GB');
    expect(localeOf('xx')).toBe('fr-FR');
    expect(formatFileSize(1536 * 1024, 'en')).toBe('1.5 MB');
    expect(formatFileSize(1536 * 1024, 'fr')).toMatch(/^1,5\s?Mo$/);
  });
});
