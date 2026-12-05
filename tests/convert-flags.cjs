const fs=require('fs');
const {Resvg}=require('@resvg/resvg-js');
function resample(native,sourceW,left,top,cropW,cropH,width,height){
 const result=Buffer.alloc(width*height*4);
 for(let y=0;y<height;y++)for(let x=0;x<width;x++){
  const x0=left+x*cropW/width,x1=left+(x+1)*cropW/width,y0=top+y*cropH/height,y1=top+(y+1)*cropH/height;
  let alpha=0,red=0,green=0,blue=0;
  for(let sy=Math.floor(y0);sy<Math.ceil(y1);sy++)for(let sx=Math.floor(x0);sx<Math.ceil(x1);sx++){
   const weight=(Math.min(sx+1,x1)-Math.max(sx,x0))*(Math.min(sy+1,y1)-Math.max(sy,y0));
   const i=(sy*sourceW+sx)*4,a=native[i+3]*weight;
   alpha+=a;red+=native[i]*a;green+=native[i+1]*a;blue+=native[i+2]*a;
  }
  const i=(y*width+x)*4;
  if(alpha){result[i]=Math.round(red/alpha);result[i+1]=Math.round(green/alpha);result[i+2]=Math.round(blue/alpha);}
  result[i+3]=Math.round(alpha/((x1-x0)*(y1-y0)));
 }
 return result;
}
for(const code of ['gb','tr']) {
 const simplified=code==='gb';
 const png=fs.readFileSync(simplified?'tests/fixtures/flags/gb-balanced-source.png':`tests/fixtures/flags/user-${code}-85x18.png`);
 const sourceW=png.readUInt32BE(16),sourceH=png.readUInt32BE(20);
 if(!simplified&&(sourceW!==85||sourceH!==18)) throw Error('Expected the supplied 85x18 flag');
 const href=`data:image/png;base64,${png.toString('base64')}`;
 const picture=`<image width="${sourceW}" height="${sourceH}" href="${href}"/>`;
 let src;
 const artworkW=simplified?340:85,artworkH=simplified?72:18;
 if(simplified){
  const native=new Resvg(`<svg xmlns="http://www.w3.org/2000/svg" width="${sourceW}" height="${sourceH}">${picture}</svg>`).render().pixels;
  const rows=new Uint32Array(sourceH),cols=new Uint32Array(sourceW);
  for(let y=0;y<sourceH;y++)for(let x=0;x<sourceW;x++)if(native[(y*sourceW+x)*4+3]>220){rows[y]++;cols[x]++;}
  const ys=Array.from(rows,(_,i)=>i).filter(i=>rows[i]>sourceW*.25);
  const xs=Array.from(cols,(_,i)=>i).filter(i=>cols[i]>sourceH*.25);
  if(!xs.length||!ys.length)throw Error('No opaque GB flag found');
  const left=xs[0],top=ys[0],cropW=xs.at(-1)-left+1,cropH=ys.at(-1)-top+1;
  src=resample(native,sourceW,left,top,cropW,cropH,artworkW,artworkH);
  const small=resample(native,sourceW,left,top,cropW,cropH,85,18);
  const cells=[];
  for(let y=0;y<18;y++)for(let x=0;x<85;x++){
   const i=(y*85+x)*4;
   cells.push(`<rect x="${x}" y="${y}" width="1" height="1" fill="rgb(${small[i]},${small[i+1]},${small[i+2]})" fill-opacity="${small[i+3]/255}"/>`);
  }
  const preview=new Resvg(`<svg xmlns="http://www.w3.org/2000/svg" width="85" height="18" shape-rendering="crispEdges">${cells.join('')}</svg>`).render();
  fs.writeFileSync('tests/fixtures/flags/gb-balanced-85x18.png',preview.asPng());
 }else{
  src=new Resvg(`<svg xmlns="http://www.w3.org/2000/svg" width="85" height="18">${picture}</svg>`).render().pixels;
 }
 const w=simplified?512:128,h=simplified?128:32;
 const output=Buffer.alloc(18+w*h*4);
 output[2]=2;output.writeUInt16LE(w,12);output.writeUInt16LE(h,14);output[16]=32;output[17]=0x28;
 for(let y=0;y<artworkH;y++) for(let x=0;x<artworkW;x++) {
  const i=(y*artworkW+x)*4,j=18+(y*w+x)*4;
  output[j]=src[i+2];output[j+1]=src[i+1];output[j+2]=src[i];output[j+3]=src[i+3];
 }
 fs.writeFileSync(`Media/Flags/${simplified?'gb-balanced-v3':code+'-85x18'}.tga`,output);
 console.log(`Converted ${code} to ${artworkW}x${artworkH} artwork in ${w}x${h} TGA; displayed at 85x18`);
}
