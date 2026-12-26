module.exports = {
  title: 'TimescaleWebApi',
  url: 'https://vladimir-koryukov.github.io',
  baseUrl: '/timescale-ci/',
  i18n: {defaultLocale: 'ru', locales: ['ru']},
  presets: [['classic', {
    blog: false,
    docs: {routeBasePath: '/', sidebarPath: require.resolve('./sidebars.js')}
  }]],
  themeConfig: {
    navbar: {
      title: 'TimescaleWebApi',
      items: [{href: 'https://github.com/Vladimir-Koryukov/timescale-ci', label: 'GitHub', position: 'right'}]
    }
  }
};
