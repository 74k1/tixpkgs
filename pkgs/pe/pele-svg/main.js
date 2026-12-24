import * as std from 'std';
import { render } from './dist/pele.js';

// QuickJS has no URL. Without it, pele drops every http and https link and image. pele uses it only
// to lower-case the scheme and the host and to refuse malformed text.
globalThis.URL = class {
  constructor(url) {
    const match = /^(https?:)\/\/([^\s/?#@]*@)?([^\s/?#@]+)([/?#].*)?$/i.exec(url);
    if (!match) throw new TypeError('Invalid URL');
    [, this.protocol, this.userinfo = '', this.hostname, this.rest = ''] = match;
  }

  toString() {
    const slash = this.rest.startsWith('/') ? '' : '/';
    return `${this.protocol}//${this.userinfo}${this.hostname}${slash}${this.rest}`;
  }
};

// The colours of the page that the SVG goes on: pele-svg [FOREGROUND [BACKGROUND]]
const [, fg = '#1f1f1f', bg = '#ffffff'] = scriptArgs;
const theme = {
  '--pele-bg': bg, '--pele-surface': 'none', '--pele-surface-alt': 'none',
  '--pele-fg': fg, '--pele-muted': fg, '--pele-line': fg, '--pele-border': fg,
};
const labelBox = /<rect([^>]*) rx="3" fill="var\(--_bg\)"[^>]*\/>/g;
const inherited = /^(--.*|font|letter-spacing|word-spacing|text-transform|direction)$/;

// SVG converters read neither CSS variables nor all CSS properties. Write values and attributes.
function plain(svg) {
  const own = {};
  for (const [, name, from, value] of svg.matchAll(/(--_\w+):var\((--[\w-]+),([^)]*)\)/g)) {
    own[name] = theme[from] ?? value;
  }
  const attributes = (css) => css.split(';')
    .map((rule) => rule.split(':'))
    .filter(([name, value]) => value && !inherited.test(name))
    .map(([name, value]) => ` ${name}="${value.replace(/px$/, '')}"`)
    .join('');
  return svg
    .replace(/var\((--_\w+)\)/g, (_, name) => own[name])
    .replace(/var\((--pele-[\w-]+),([^)]*)\)/g, (_, name, value) => theme[name] ?? value)
    .replace(/ style="([^"]*)"/g, (_, css) => attributes(css))
    .replace('<svg ', '<svg font-size="16" ');
}

// Pele hides the line under a label with a box in the background colour. Cut the line instead.
function cutLabels(svg) {
  const boxes = [...svg.matchAll(labelBox)].map(([, place]) => `<rect${place}/>`).join('');
  if (!boxes) return svg;
  const area = 'x="-50000" y="-50000" width="100000" height="100000"';
  const mask = `<mask id="labels" maskUnits="userSpaceOnUse" ${area}><rect ${area} fill="#fff"/>`
    + `<g fill="#000">${boxes}</g></mask>`;
  return svg
    .replace(labelBox, '')
    .replace(/<g class="pele-(edges|lifelines)"/g, '$& mask="url(#labels)"')
    .replace(/<svg [^>]*>/, `$&${mask}`);
}

try {
  const { svg } = render(std.in.readAsString(), { responsive: false });
  std.out.puts(plain(cutLabels(svg)) + '\n');
  std.out.flush();
  if (std.in.error() || std.out.error()) throw new Error('I/O error');
} catch (error) {
  std.err.puts(`pele-svg: ${error.message}\n`);
  std.exit(1);
}
