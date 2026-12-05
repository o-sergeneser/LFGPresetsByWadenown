const fs=require('fs'),assert=require('assert');
const toc=fs.readFileSync('LFGPresetsByWadenown.toc','utf8');
const modules=toc.split(/\r?\n/).map(line=>line.trim()).filter(line=>line&&!line.startsWith('#'));
assert(modules.length>0);
for(const file of modules){
 assert(fs.existsSync(file),`Missing TOC module: ${file}`);
 assert(!/^\s*--/m.test(fs.readFileSync(file,'utf8')),`Unexpected source comment in ${file}`);
}
assert(toc.includes('## SavedVariables: LFGPresetsByWadenownDB'));
assert(toc.includes('## IconTexture: Interface\\AddOns\\LFGPresetsByWadenown\\Media\\Icon.tga'));
const icon=fs.readFileSync('Media/Icon.tga');
assert(icon[2]===2&&icon.readUInt16LE(12)===32&&icon.readUInt16LE(14)===32&&icon[16]===32);
assert(icon.length===18+32*32*4);
for(const name of ['WhisperSend','WhisperChevron']) {
 const glyph=fs.readFileSync('Media/'+name+'.tga');
 assert(glyph[2]===2 && glyph.readUInt16LE(12)===64 && glyph.readUInt16LE(14)===64 && glyph[16]===32 && glyph[17]===0x28);
 assert(glyph.length===18+64*64*4);
}
for(const code of ['gb','tr']) {
 const flag=fs.readFileSync('Media/Flags/'+code+'.tga');
 assert(flag[2]===2 && flag.readUInt16LE(12)===64 && flag.readUInt16LE(14)===64 && flag[16]===32 && flag[17]===0x28);
 assert(flag.length===18+64*64*4);
 assert(flag[18+3]===0 && flag[18+(8*64)*4+3]===255);
 const custom=fs.readFileSync('Media/Flags/'+(code==='gb'?'gb-balanced-v3':code+'-85x18')+'.tga');
 const w=code==='gb'?512:128,h=code==='gb'?128:32,artW=code==='gb'?340:85,artH=code==='gb'?72:18;
 assert(custom[2]===2 && custom.readUInt16LE(12)===w && custom.readUInt16LE(14)===h && custom[16]===32 && custom[17]===0x28);
 assert(custom.length===18+w*h*4);
 assert(custom[18+(Math.floor(artH/2)*w+Math.floor(artW/2))*4+3]>220);
 for(let y=0;y<h;y++) for(let x=0;x<w;x++) if(x>=artW||y>=artH) assert(custom[18+(y*w+x)*4+3]===0);
 const original=fs.readFileSync('tests/fixtures/flags/'+(code==='gb'?'gb-balanced-85x18.png':'user-'+code+'-85x18.png'));
 assert(original.readUInt32BE(16)===85 && original.readUInt32BE(20)===18);
}
assert(fs.readFileSync('Media/Flags/LICENSE.txt','utf8').includes('Copyright (c) 2013 Panayiotis Lipiridis'));
const meta=fs.readFileSync('.pkgmeta','utf8');
for(const path of ['tests','docs','.github','Media/Icon.png'])assert(meta.includes(`  - ${path}`));
if(process.env.GITHUB_REF_TYPE==='tag'){
 const version=toc.match(/^## Version:\s*(.+)$/m)[1].trim();
 assert(process.env.GITHUB_REF_NAME===`v${version}`,`Release tag must match TOC version v${version}`);
}
console.log('PASS: TOC modules, comment-free runtime sources, SavedVariables, icon, package exclusions and release version');

const {extractChangelog}=require('./release-changelog.cjs');
const history=fs.readFileSync('CHANGELOG.md','utf8');
for(const version of ['1.0.0','1.0.1','1.0.2','1.0.3','1.0.4']) {
 const notes=extractChangelog(history,version);
 assert(notes.startsWith(`## ${version}`));
 assert.strictEqual((notes.match(/^## /gm)||[]).length,1);
 assert(!notes.includes('## Unreleased'));
 assert(!notes.includes('[Full changelog]') && !notes.includes('[Previous releases]'));
}
const currentNotes=extractChangelog(history,'1.0.4');
assert(currentNotes.includes('https://media.forgecdn.net/attachments/2339/834/dungeon-tags-png.png'));
assert(!/github(?:usercontent)?\.com|github/i.test(currentNotes));
assert.throws(()=>extractChangelog(history,'9.9.9'));
assert.throws(()=>extractChangelog('## 1.0.0\n','1.0.0'));
assert.throws(()=>extractChangelog('## 1.0.0\na\n## 1.0.0\nb','1.0.0'));
assert(meta.includes('filename: RELEASE_CHANGELOG.md'));
assert(fs.readFileSync('.github/workflows/release.yml','utf8').includes('node tests/release-changelog.cjs'));
console.log('PASS: release notes isolate the exact version, exclude unreleased/history and repository footers, and reject missing/duplicate/empty sections');
