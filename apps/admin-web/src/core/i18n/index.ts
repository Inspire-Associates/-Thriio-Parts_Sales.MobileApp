import i18n from 'i18next';
import { initReactI18next } from 'react-i18next';
import en from './en.json';
import fr from './fr.json';

/** The languages offered, in menu order, as in the mobile app's selector. */
export const LANGUAGES = [
  { code: 'en', name: 'English', locale: 'en-GB' },
  { code: 'fr', name: 'Français', locale: 'fr-FR' },
] as const;

export type Language = (typeof LANGUAGES)[number]['code'];

/** Thriio launches in France: French until the admin picks English. */
export const DEFAULT_LANGUAGE: Language = 'fr';

const STORAGE_KEY = 'thriio_admin_language';

const isLanguage = (value: unknown): value is Language => LANGUAGES.some((l) => l.code === value);

function savedLanguage(): Language {
  try {
    const saved = localStorage.getItem(STORAGE_KEY);
    return isLanguage(saved) ? saved : DEFAULT_LANGUAGE;
  } catch {
    return DEFAULT_LANGUAGE;
  }
}

/** The BCP 47 tag for dates and numbers, e.g. "fr-FR". */
export const localeOf = (language: string) =>
  (LANGUAGES.find((l) => l.code === language) ?? LANGUAGES.find((l) => l.code === DEFAULT_LANGUAGE)!).locale;

export async function changeLanguage(code: Language) {
  await i18n.changeLanguage(code);
  try {
    localStorage.setItem(STORAGE_KEY, code);
  } catch {
    // Private mode: the choice lasts for this visit only.
  }
}

// Keep <html lang> and the tab title in the chosen language.
i18n.on('languageChanged', (lng) => {
  if (typeof document === 'undefined') return;
  document.documentElement.lang = lng;
  document.title = i18n.t('app.title');
});

void i18n.use(initReactI18next).init({
  resources: { en: { translation: en }, fr: { translation: fr } },
  lng: savedLanguage(),
  supportedLngs: LANGUAGES.map((l) => l.code),
  fallbackLng: DEFAULT_LANGUAGE,
  interpolation: { escapeValue: false },
});

export default i18n;
