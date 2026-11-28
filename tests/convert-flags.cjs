const fs=require('fs');
const {Resvg}=require('@resvg/resvg-js');
for(const code of ['gb','tr']) {
 const rendered=new Resvg(fs.readFileSync(`tests/fixtures/flags/${code}.svg`),{fitTo:{mode:'width',value:64}}).render();
 const src=rendered.pixels,w=rendered.width,h=rendered.height;
 if(w!==64||h!==48) throw Error('Unexpected source flag aspect ratio');
 fs.writeFileSync(`tests/fixtures/flags/${code}.png`,rendered.asPng());
 const output=Buffer.alloc(18+64*64*4);
 output[2]=2;output.writeUInt16LE(64,12);output.writeUInt16LE(64,14);output[16]=32;output[17]=0x28;
 for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
  const i=(y*w+x)*4,j=18+((y+8)*64+x)*4;
  output[j]=src[i+2];output[j+1]=src[i+1];output[j+2]=src[i];output[j+3]=src[i+3];
 }
 fs.writeFileSync(`Media/Flags/${code}.tga`,output);
 console.log(`Converted downloaded ${code} flag to 64px TGA`);
}
