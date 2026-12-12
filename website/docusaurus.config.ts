import {themes as prismThemes} from 'prism-react-renderer';
import type {Config} from '@docusaurus/types';
import type * as Preset from '@docusaurus/preset-classic';

const config: Config = {
  title: 'Azure Cloud Platform',
  tagline: 'Ephemeral AKS lab — Cloud / Platform / SRE / AI mastery',
  url: 'https://KanmegneTabouguie.github.io',
  baseUrl: '/azure-cloud-platform/',
  organizationName: 'KanmegneTabouguie',
  projectName: 'azure-cloud-platform',

  // Our .md are docs-as-code, not authored for MDX → CommonMark avoids the <placeholder> gotcha.
  markdown: {format: 'detect', mermaid: true},
  themes: ['@docusaurus/theme-mermaid'],

  onBrokenLinks: 'warn',
  onBrokenMarkdownLinks: 'warn',

  i18n: {defaultLocale: 'en', locales: ['en']},

  presets: [
    [
      'classic',
      {
        docs: {
          path: '../docs', // single source of truth — no duplication
          routeBasePath: '/', // docs-only site
          sidebarPath: './sidebars.ts',
          editUrl:
            'https://github.com/KanmegneTabouguie/azure-cloud-platform/tree/main/',
        },
        blog: false,
        theme: {customCss: './src/css/custom.css'},
      } satisfies Preset.Options,
    ],
  ],

  themeConfig: {
    navbar: {
      title: 'Azure Cloud Platform',
      items: [
        {type: 'docSidebar', sidebarId: 'docs', position: 'left', label: 'Docs'},
        {
          href: 'https://github.com/KanmegneTabouguie/azure-cloud-platform',
          label: 'GitHub',
          position: 'right',
        },
      ],
    },
    footer: {
      style: 'dark',
      copyright:
        'Azure Cloud Platform — ephemeral AKS lab. Docs-as-code, built with Docusaurus.',
    },
    prism: {
      theme: prismThemes.github,
      darkTheme: prismThemes.dracula,
      additionalLanguages: ['hcl', 'bash'],
    },
  } satisfies Preset.ThemeConfig,
};

export default config;
