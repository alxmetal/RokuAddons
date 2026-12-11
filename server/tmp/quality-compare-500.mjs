import fs from 'node:fs/promises';

const input = 'tmp/quality-test-500-balanced.json';
const out = 'tmp/quality-comparison-500';
const checkpoint = out + '/checkpoint-500.json';
const sources = {
  SCPLUS: 'https://scplus.duckdns.org/c.a7e8110a4146904f6f4c965617d0cc1dd5f5bb04',
  NUVIO: 'https://catalog.nuvio.tv/%7B%22language%22%3A%22es-MX%22%2C%22region%22%3A%22MX%7D',
  CINEMETA: 'https://v3-cinemeta.strem.io'
};
const sleep = ms => new Promise(r => setTimeout(r, ms));
async function pool(items, n, fn) {
  let i = 0;
  await Promise.all(Array.from({length:n}, async () => {
    while (i < items.length) { const j = i++; await fn(items[j], j); }
  }));
}
async function get(url, headers = {}, timeout = 12000) {
  return fetch(url, {headers, signal:AbortSignal.timeout(timeout), redirect:'follow'});
}
function dims(b) {
  if(b.length>=24 && b.toString('hex',0,8)==='89504e470d0a1a0a') return {width:b.readUInt32BE(16),height:b.readUInt32BE(20),format:'png'};
  if(b.length>4 && b[0]===255 && b[1]===216) {
    let p=2;
    while(p+9<b.length) {
      if(b[p]!==255){p++;continue;}
      const m=b[p+1],len=b.readUInt16BE(p+2);
      if([192,193,194,195,197,198,199,201,202,203,205,206,207].includes(m)) return {width:b.readUInt16BE(p+7),height:b.readUInt16BE(p+5),format:'jpeg'};
      if(len<2) break; p+=2+len;
    }
  }
  if(b.length>=30 && b.toString('ascii',0,4)==='RIFF' && b.toString('ascii',8,12)==='WEBP' && b.toString('ascii',12,16)==='VP8X') return {width:1+b.readUIntLE(24,3),height:1+b.readUIntLE(27,3),format:'webp'};
  return {width:null,height:null,format:'unknown'};
}
async function save(rows) {
  await fs.writeFile(checkpoint, JSON.stringify(rows));
}
async function measure(url) {
  if(!url) return {status:'missing'};
  try {
    const r=await get(url,{},15000);
    if(!r.ok){await r.body?.cancel();return {status:'HTTP_'+r.status};}
    let bytes=0; const chunks=[];
    for await(const c of r.body){chunks.push(c);bytes+=c.length;}
    return {status:'ok',bytes,...dims(Buffer.concat(chunks)),contentType:r.headers.get('content-type')};
  } catch(e) { return {status:/timeout|abort/i.test(e.name)?'timeout':'network_error',error:e.message}; }
}
const sample=JSON.parse(await fs.readFile(input,'utf8'));
if(!Array.isArray(sample)||sample.length!==500) throw Error('La muestra debe contener exactamente 500 títulos.');
const movies=sample.filter(x=>x.type==='movie').length, series=sample.filter(x=>x.type==='series').length;
if(movies!==250||series!==250) throw Error(`Muestra incorrecta: películas=${movies}, series=${series}`);
await fs.mkdir(out,{recursive:true});
let rows;
try {
  rows=JSON.parse(await fs.readFile(checkpoint,'utf8'));
  if(!Array.isArray(rows)||rows.length!==500) throw Error('checkpoint incompatible');
  console.log('Reanudando desde checkpoint existente.');
} catch {
  rows=sample.map(x=>({key:x.key,type:x.type,tmdbId:String(x.tmdbId),title:x.titulo,providers:{}}));
}
for(const [provider,base] of Object.entries(sources)) {
  console.log('\nConsultando '+provider+' (500 títulos; avance cada 25).');
  for(let start=0;start<rows.length;start+=25) {
    const batch=rows.slice(start,start+25).filter((row,j)=>!row.providers[provider]);
    await pool(batch,5,async(row)=>{
      const i=rows.indexOf(row);
      const imdb=(sample[i].idsOriginales||[]).find(x=>/^tt\d+$/.test(x));
      if(!imdb){row.providers[provider]={status:'no_imdb_id'};return;}
      try {
        const r=await get(`${base}/meta/${row.type}/${encodeURIComponent(imdb)}.json`,{accept:'application/json'});
        if(!r.ok){await r.body?.cancel();row.providers[provider]={status:'HTTP_'+r.status};return;}
        const m=(await r.json())?.meta;
        if(!m){row.providers[provider]={status:'no_meta'};return;}
        row.providers[provider]={status:'ok',id:m.id??null,name:m.name??null,year:m.year??null,description:!!m.description,genres:Array.isArray(m.genres)?m.genres.length:0,rating:m.imdbRating??null,posterUrl:m.poster??null,backdropUrl:m.background??m.backdrop??null};
      } catch(e){row.providers[provider]={status:/timeout|abort/i.test(e.name)?'timeout':'network_error',error:e.message};}
    });
    await save(rows);
    const done=rows.filter(x=>x.providers[provider]).length;
    console.log(provider+': '+done+'/500 guardados');
  }
}
const token=process.env.TMDB_READ_ACCESS_TOKEN, apiKey=process.env.TMDB_API_KEY;
console.log('\nConsultando TMDB (avance cada 25).');
for(let start=0;start<rows.length;start+=25) {
  const batch=rows.slice(start,start+25).filter(row=>!row.providers.TMDB);
  await pool(batch,5,async(row)=>{
    if(!token&&!apiKey){row.providers.TMDB={status:'missing_credentials'};return;}
    const type=row.type==='series'?'tv':'movie',u=new URL(`https://api.themoviedb.org/3/${type}/${encodeURIComponent(row.tmdbId)}`);
    u.searchParams.set('language','es-MX');if(!token)u.searchParams.set('api_key',apiKey);
    try {
      const r=await get(u,token?{authorization:'Bearer '+token}:{});
      if(!r.ok){await r.body?.cancel();row.providers.TMDB={status:'HTTP_'+r.status};return;}
      const d=await r.json();
      row.providers.TMDB={status:'ok',name:d.title??d.name??null,year:(d.release_date??d.first_air_date??'').slice(0,4),description:!!d.overview,genres:d.genres?.length??0,rating:d.vote_average??null,posterUrl:d.poster_path?'https://image.tmdb.org/t/p/original'+d.poster_path:null,backdropUrl:d.backdrop_path?'https://image.tmdb.org/t/p/original'+d.backdrop_path:null};
    } catch(e){row.providers.TMDB={status:/timeout|abort/i.test(e.name)?'timeout':'network_error',error:e.message};}
  });
  await save(rows);
  console.log('TMDB: '+rows.filter(x=>x.providers.TMDB).length+'/500 guardados');
}
const refs=new Map();
for(let i=0;i<rows.length;i++) for(const [provider,d] of Object.entries(rows[i].providers)) if(d.status==='ok') for(const field of ['posterUrl','backdropUrl']) if(d[field]) {if(!refs.has(d[field]))refs.set(d[field],[]);refs.get(d[field]).push({i,provider,field});}
console.log('\nMidiendo '+refs.size+' imágenes únicas; avance cada 20.');
const imageList=[...refs];
for(let start=0;start<imageList.length;start+=20) {
  const batch=imageList.slice(start,start+20);
  await pool(batch,3,async([url,locations])=>{
    const result=await measure(url);
    for(const x of locations) rows[x.i].providers[x.provider][x.field==='posterUrl'?'poster':'backdrop']={url,...result};
  });
  await save(rows);
  console.log('Imágenes: '+Math.min(start+20,imageList.length)+'/'+imageList.length+' guardadas');
}
const summary={generatedAt:new Date().toISOString(),sampleSize:500,movies,series,providers:{}};
for(const p of ['SCPLUS','NUVIO','CINEMETA','TMDB']){
  const a=rows.map(x=>x.providers[p]||{status:'not_checked'}),ok=a.filter(x=>x.status==='ok'),imgs=ok.flatMap(x=>[x.poster,x.backdrop]).filter(Boolean),good=imgs.filter(x=>x.status==='ok');
  summary.providers[p]={metadataFound:ok.length,posters:ok.filter(x=>x.posterUrl).length,backdrops:ok.filter(x=>x.backdropUrl).length,descriptions:ok.filter(x=>x.description).length,imagesMeasured:imgs.length,imagesOk:good.length,averageImageBytes:good.length?Math.round(good.reduce((s,x)=>s+x.bytes,0)/good.length):null,dimensionsKnown:good.filter(x=>x.width&&x.height).length,statuses:a.reduce((o,x)=>(o[x.status]=(o[x.status]||0)+1,o),{})};
}
const esc=x=>{const s=x==null?'':String(x);return /[",\n]/.test(s)?'"'+s.replaceAll('"','""')+'"':s;};
const csv=[['key','type','tmdbId','title','provider','status','year','description','poster','posterBytes','posterWidth','posterHeight','backdrop','backdropBytes','backdropWidth','backdropHeight'].join(',')];
for(const row of rows) for(const [p,d] of Object.entries(row.providers)) csv.push([row.key,row.type,row.tmdbId,row.title,p,d.status,d.year,d.description?1:0,d.posterUrl?1:0,d.poster?.bytes,d.poster?.width,d.poster?.height,d.backdropUrl?1:0,d.backdrop?.bytes,d.backdrop?.width,d.backdrop?.height].map(esc).join(','));
await fs.writeFile(out+'/comparison-500.json',JSON.stringify({summary,items:rows},null,2));
await fs.writeFile(out+'/comparison-500.csv',csv.join('\n'));
await fs.writeFile(out+'/summary-500.json',JSON.stringify(summary,null,2));
console.log('\nRESUMEN FINAL\n'+JSON.stringify(summary,null,2));
console.log('Informes completos: '+out+'/');
