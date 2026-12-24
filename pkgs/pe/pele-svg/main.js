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

try {
  const { svg } = render(std.in.readAsString());
  std.out.puts(svg + '\n');
  std.out.flush();
  if (std.in.error() || std.out.error()) throw new Error('I/O error');
} catch (error) {
  std.err.puts(`pele-svg: ${error.message}\n`);
  std.exit(1);
}
