const app=document.getElementById('app');
const resource=typeof GetParentResourceName==='function'?GetParentResourceName():'bcgaming-map';
const layers=[
 ['postals','Postal codes'],['pois','Points of interest'],['zones','Safe / restricted zones'],
 ['businesses','Player businesses'],['roads','Traffic / speed limits'],['jurisdictions','Department districts'],
 ['buildings','Buildings / floor plans']
];
let mapData={};
function nui(name,data={}){return fetch(`https://${resource}/${name}`,{method:'POST',headers:{'Content-Type':'application/json; charset=UTF-8'},body:JSON.stringify(data)}).then(r=>r.json()).catch(()=>({ok:false}));}
function buildLayers(){const root=document.getElementById('layers');root.innerHTML='';for(const [key,label] of layers){const row=document.createElement('label');row.className='layer';const input=document.createElement('input');input.type='checkbox';input.checked=true;input.dataset.layer=key;input.addEventListener('change',renderMarkers);row.append(input,document.createTextNode(label));root.append(row);}}
function allItems(key){const data=mapData[key];if(!data)return[];return Array.isArray(data.items)?data.items:(Array.isArray(data.postals)?data.postals:[]);}
function renderMarkers(){const root=document.getElementById('markers');root.innerHTML='';/* Do not plot world coordinates until the real map projection is calibrated. */}
function applyData(data){mapData=data||{};document.getElementById('status').textContent=mapData.ok?'Map data loaded • Geographic base map pending':'Map data unavailable';document.getElementById('editor-tools').classList.toggle('hidden',!mapData.permissions?.editor);document.getElementById('postal').textContent=mapData.postal?.postals?.length?'DATA LOADED':'NOT VERIFIED';renderMarkers();}
async function refresh(){applyData(await nui('refresh'));}
async function dispatch(){const data=await nui('getDispatch');const info=document.getElementById('details');info.innerHTML='<div class="section-title">EMERGENCY DISPATCH</div>';if(!data.available){const p=document.createElement('p');p.textContent=data.error||'Dispatch integration unavailable';info.append(p);return;}const calls=data.calls||[],units=data.units||[];const h=document.createElement('h3');h.textContent=`Active calls: ${calls.length}`;info.append(h);for(const call of calls){const card=document.createElement('div');card.className='detail-card';const b=document.createElement('b');b.textContent=call.call_number+' • '+call.priority;const s=document.createElement('span');s.textContent=call.title+' — '+call.location;card.append(b,s);info.append(card);}const uh=document.createElement('h3');uh.textContent=`On-duty units: ${units.length}`;info.append(uh);for(const unit of units){const card=document.createElement('div');card.className='detail-card';const b=document.createElement('b');b.textContent=unit.callsign+' • '+unit.status;const s=document.createElement('span');s.textContent=unit.department||'Department';card.append(b,s);info.append(card);}}
document.getElementById('close').addEventListener('click',()=>nui('close'));
document.getElementById('refresh').addEventListener('click',refresh);
document.getElementById('dispatch').addEventListener('click',dispatch);
document.getElementById('save-item').addEventListener('click',async()=>{const result=await nui('createMapItem',{kind:document.getElementById('item-kind').value,label:document.getElementById('item-label').value,x:Number(document.getElementById('item-x').value),y:Number(document.getElementById('item-y').value)});document.getElementById('status').textContent=result.ok?'Map item saved as unverified':(result.error||'Save failed');if(result.ok)refresh();});
document.getElementById('search').addEventListener('input',e=>{const q=e.target.value.toLowerCase();const found=Object.values(mapData).flatMap(v=>v?.items||v?.postals||[]).find(x=>(x.label||x.code||'').toLowerCase().includes(q));if(found&&Number.isFinite(found.x)&&Number.isFinite(found.y))nui('setWaypoint',{x:found.x,y:found.y});});
buildLayers();
window.addEventListener('message',event=>{const msg=event.data||{};if(msg.action==='open'){app.classList.remove('hidden');refresh();}if(msg.action==='close')app.classList.add('hidden');if(msg.action==='mapData')applyData(msg.data);if(msg.action==='postal')document.getElementById('postal').textContent=msg.code;});
document.addEventListener('keydown',e=>{if(e.key==='Escape')nui('close');});
