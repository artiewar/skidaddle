const sharp=require('sharp');const IT=require('imagetracerjs');const fs=require('fs');
const CAT=[[229,209,193],[227,194,156],[237,224,215],[211,157,113],[246,230,219],[205,147,136],[242,241,241],[28,24,16],[86,93,55],[249,188,187],[238,205,195],[170,90,93],[255,255,255]];
const d2=(a,b)=>(a[0]-b[0])**2+(a[1]-b[1])**2+(a[2]-b[2])**2;
function kmeans(px,k,it=12){let c=[];for(let i=0;i<k;i++)c.push(px[Math.floor(i*px.length/k)].slice());
 for(let t=0;t<it;t++){const s=c.map(()=>[0,0,0,0]);for(const p of px){let bi=0,bd=1e9;c.forEach((q,j)=>{const d=d2(p,q);if(d<bd){bd=d;bi=j}});const S=s[bi];S[0]+=p[0];S[1]+=p[1];S[2]+=p[2];S[3]++}
 c=c.map((q,j)=>s[j][3]?[s[j][0]/s[j][3],s[j][1]/s[j][3],s[j][2]/s[j][3]]:q)}return c.map(q=>q.map(Math.round))}
function trace(w,h,lab,pal,opts){ // lab: index per pixel, -1 transparent
 const data=new Uint8ClampedArray(w*h*4);const P=pal.map(c=>({r:c[0],g:c[1],b:c[2],a:255}));P.push({r:0,g:0,b:0,a:0});
 for(let i=0;i<w*h;i++){const c=lab[i]<0?P[P.length-1]:P[lab[i]];data.set([c.r,c.g,c.b,c.a],i*4)}
 return IT.imagedataToSVG({width:w,height:h,data},Object.assign({pal:P,colorsampling:0,colorquantcycles:1,blurradius:0,ltres:0.5,qtres:0.5,pathomit:6,roundcoords:1,strokewidth:0,linefilter:true,viewbox:true},opts));}
(async()=>{
 // earnest
 let {data,info}=await sharp('earnest.png').ensureAlpha().raw().toBuffer({resolveWithObject:true});
 let n=info.width*info.height,lab=new Int16Array(n);
 for(let i=0;i<n;i++){if(data[i*4+3]<128){lab[i]=-1;continue}const p=[data[i*4],data[i*4+1],data[i*4+2]];let bi=0,bd=1e9;CAT.forEach((q,j)=>{const d=d2(p,q);if(d<bd){bd=d;bi=j}});lab[i]=bi}
 fs.writeFileSync('earnest.svg',trace(info.width,info.height,lab,CAT,{}));
 // smirk
 let img=sharp('smirk.jpg').extract({left:0,top:8,width:772,height:823}).median(5);
 ({data,info}=await img.raw().toBuffer({resolveWithObject:true}));n=info.width*info.height;
 const px=[];for(let i=0;i<n;i++)px.push([data[i*3],data[i*3+1],data[i*3+2]]);
 const bgPx=px.filter((p,i)=>p[2]>p[0]+5&&i%7==0);const BG=kmeans(bgPx,8);
 const ALL=CAT.concat(BG);lab=new Int16Array(n);
 const assign=()=>{for(let i=0;i<n;i++){let bi=0,bd=1e9;ALL.forEach((q,j)=>{const d=d2(px[i],q);if(d<bd){bd=d;bi=j}});lab[i]=bi}};
 assign();const s=ALL.map(()=>[0,0,0,0]);for(let i=0;i<n;i++){const S=s[lab[i]];S[0]+=px[i][0];S[1]+=px[i][1];S[2]+=px[i][2];S[3]++}
 for(let j=0;j<CAT.length;j++)if(s[j][3]>50)ALL[j]=s[j].slice(0,3).map(v=>Math.round(v/s[j][3]));
 assign();
 console.log('smirk cat pal',JSON.stringify(ALL.slice(0,CAT.length)),'bg',JSON.stringify(BG));
 fs.writeFileSync('smirk_full.svg',trace(info.width,info.height,lab,ALL,{pathomit:10}));
 // cat-only layer
 const lab2=lab.map(v=>v>=CAT.length?-1:v);
 fs.writeFileSync('smirk_cat.svg',trace(info.width,info.height,lab2,ALL.slice(0,CAT.length),{pathomit:10}));
})();
