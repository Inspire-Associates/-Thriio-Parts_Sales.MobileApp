import tseslint from 'typescript-eslint';
import boundaries from 'eslint-plugin-boundaries';

// Dependency rule: ui -> data -> domain. domain imports nothing from data/ui/React.
export default tseslint.config(...tseslint.configs.recommended, {
  files: ['src/**/*.{ts,tsx}'],
  plugins: { boundaries },
  settings: {
    'boundaries/elements': [
      { type: 'domain', pattern: 'src/features/*/domain/**' },
      { type: 'data', pattern: 'src/features/*/data/**' },
      { type: 'ui', pattern: 'src/features/*/ui/**' },
    ],
  },
  rules: {
    'boundaries/element-types': ['error', {
      default: 'allow',
      rules: [
        { from: 'domain', disallow: ['data', 'ui'] },
        { from: 'data', disallow: ['ui'] },
      ],
    }],
  },
}, {
  files: ['src/features/*/domain/**'],
  rules: { 'no-restricted-imports': ['error', { patterns: ['react', 'react-dom', '@tanstack/*'] }] },
});
