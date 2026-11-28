const fs = require('fs');
const assert = require('assert');

function extractChangelog(source, version) {
  const sections = source.replace(/\r\n/g, '\n').split(/(?=^## )/m);
  const matches = sections.filter(section => {
    const heading = section.split('\n', 1)[0];
    return heading === `## ${version}` || heading.startsWith(`## ${version} - `);
  });
  assert.strictEqual(matches.length, 1, `Expected one changelog section for ${version}`);
  assert(matches[0].split('\n').slice(1).join('\n').trim(), 'Release notes must not be empty');
  const repo = 'https://github.com/o-sergeneser/LFGPresetsByWadenown';
  return matches[0].trim() + `\n\n[Full changelog](${repo}/blob/main/CHANGELOG.md) · [Previous releases](${repo}/releases)\n`;
}

if (require.main === module) {
  const toc = fs.readFileSync('LFGPresetsByWadenown.toc', 'utf8');
  const version = toc.match(/^## Version:\s*(.+)$/m)[1].trim();
  const source = fs.readFileSync('CHANGELOG.md', 'utf8');
  fs.writeFileSync('RELEASE_CHANGELOG.md', extractChangelog(source, version));
  console.log(`Generated release notes for ${version}`);
}

module.exports = { extractChangelog };
