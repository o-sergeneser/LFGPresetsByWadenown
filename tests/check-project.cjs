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
}
assert(fs.readFileSync('Media/Flags/LICENSE.txt','utf8').includes('Copyright (c) 2013 Panayiotis Lipiridis'));
const meta=fs.readFileSync('.pkgmeta','utf8');
for(const path of ['tests','docs','.github','Media/Icon.png'])assert(meta.includes(`  - ${path}`));
if(process.env.GITHUB_REF_TYPE==='tag'){
 const version=toc.match(/^## Version:\s*(.+)$/m)[1].trim();
 assert(process.env.GITHUB_REF_NAME===`v${version}`,`Release tag must match TOC version v${version}`);
}
console.log('PASS: TOC modules, comment-free runtime sources, SavedVariables, icon, package exclusions and release version');
