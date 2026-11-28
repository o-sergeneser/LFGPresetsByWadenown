const fs = require('fs');
const size = 64, samples = 4;
const segments = [[3,10,21,3],[21,3,14,21],[14,21,11,13],[11,13,3,10],[11,13,21,3]];
const pixels = Buffer.alloc(size * size * 4);
function distance(x,y,[ax,ay,bx,by]) {
 const dx=bx-ax,dy=by-ay,t=Math.max(0,Math.min(1,((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy)));
 return Math.hypot(x-ax-t*dx,y-ay-t*dy);
}
for(let y=0;y<size;y++) for(let x=0;x<size;x++) {
 let coverage=0;
 for(let sy=0;sy<samples;sy++) for(let sx=0;sx<samples;sx++) {
  const px=(x+(sx+.5)/samples)*24/size,py=(y+(sy+.5)/samples)*24/size;
  if(segments.some(segment=>distance(px,py,segment)<=.85)) coverage++;
 }
 const i=(y*size+x)*4;
 pixels[i]=pixels[i+1]=pixels[i+2]=255;
 pixels[i+3]=Math.round(coverage*255/(samples*samples));
}
const header=Buffer.alloc(18);
header[2]=2; header.writeUInt16LE(size,12); header.writeUInt16LE(size,14); header[16]=32; header[17]=0x28;
fs.writeFileSync('Media/WhisperSend.tga',Buffer.concat([header,pixels]));
console.log('Generated 64px antialiased whisper icon');
