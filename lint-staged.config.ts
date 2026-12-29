import type { Configuration } from 'lint-staged';

const config: Configuration = {
  '*.md': (filenames) => {
    const files = filenames.filter(
      (f) => !/(?:^|\/)(README|AGENTS)\.md$/.test(f)
    );
    return files.length > 0 ? `pnpm exec oxfmt ${files.join(' ')}` : [];
  },
  '*.{json,jsonc,yml,yaml}': (filenames) => {
    const files = filenames.filter((f) => !f.includes('pnpm-lock.yaml'));
    // oxfmt ignores home/ and fails when nothing else is staged.
    return files.length > 0
      ? `pnpm exec oxfmt --no-error-on-unmatched-pattern ${files.join(' ')}`
      : [];
  },
  '*.{js,ts,mjs,cjs}': (filenames) => [
    `pnpm exec oxlint --fix --deny-warnings ${filenames.join(' ')}`,
    `pnpm exec oxfmt ${filenames.join(' ')}`
  ]
};

export default config;
