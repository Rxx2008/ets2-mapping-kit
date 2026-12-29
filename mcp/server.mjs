
import {execFile} from 'node:child_process'
import {promisify} from 'node:util'
import {createInterface} from 'node:readline'
import {fileURLToPath} from 'node:url'
const bridge=fileURLToPath(new URL('./bridge.ps1',import.meta.url))
const descriptions={
 quayinside:'Empty console only. Inside face of Beidao quay.',
 quayoutside:'Empty console only. Seaward face of Beidao quay.',
 northwall:'Empty console only. Across the northern quay from the water.',
 branch:'Empty console only. Beidao northwest road.',
 postal:'Empty console only. Beidao China Post pad.',
 eastsea:'Empty console only. Look east from South Sand beach.',
 sandedge:'Empty console only. South Sand grass edge near the spit.',
 caydetail:'Empty console only. Close look at a grassy scenic cay.',
 kh_fire:'Empty console only. Inspect the AmurMap airport fire station.',
 kh_garage:'Empty console only. Inspect the AmurMap Khabarovsk garage roads.',
 bankview:'Empty console only. Look along the quay from the sea.',
 fly_toggle:'In a clean Europe 3D viewport with the console closed, toggle edit and free flight with Space. Check the markers before moving.',
 quay:'Empty console only. Inspect the Beidao helipad and fuel service.',
 spit:'Empty console only. Inspect the southern Nanshazhou shore.',
 reefs:'Empty console only. Overview of the scenic islands.',
 ...Object.fromEntries(['forward','back','left','right','turn'].map(d=>['fly_'+d,'Only in clean Europe free camera with console closed. Short '+d+' movement. Verify camera and focus first.'])),
 northgrass:'Empty console only. Beidao grass near ground level.',
 southgrass:'Empty console only. South Sand grass near ground level.',
 pladepot:'Empty console only. Road-level view of the Beidao PLA depot.',
 sandsection:'Empty console only. Inspect the South Sand cross-section from above.',
 lab_height:'Set selected islelab vertex absolute Y in centimeters (0 to 1000). Requires visible Vertex manipulation panel and focused viewport.',
 preview:'Half-size screen. Double pixel coordinates for actions.',
 lab_camera:'Toggle islelab camera.', vertex:'Enter vertex mode (V) in islelab.', brush:'Enter brush mode (B) in islelab.',
 sculpt:'Toggle Ctrl+H in vertex mode in islelab. Sculpting may not support undo.',
 lab_save:'Send Ctrl+S in islelab. Verify output files separately.',
 lab_north:'Empty console only. Close view of Beidao in islelab.',
 lab_south:'Empty console only. Close view of Nanshazhou in islelab.',
 hover:'Move over the islelab viewport.',
 pan:'Right drag in islelab top view from x,y to x2,y2.', stroke:'Left drag in islelab. Same endpoints for a dab. Modifier 0 none, 1 Ctrl, 2 Shift, 3 Alt.',
 water:'Type water into a focused Content Browser search field.', sand:'Type sand into a focused Content Browser search field.', grass:'Type grass into a focused Content Browser search field.', landing:'Console camera to Beidao ferry landing.', village:'Console camera to North Island sheds.', chain:'Console overview of six islands.', browser:'Toggle editor content browser with F2.', cays:'With empty console open: navigate to island chain.', console:'Toggle console in focused map editor.', escape:'Press Escape in focused map editor.', beidao:'Only with empty console open: go to North Island.', southsand:'Only with empty console open: go to South Sand.',

 windows:'List ETS2 window IDs, physical screen bounds and focus. Refresh before actions.',
 capture:'Print an ETS2 window as PNG. For DirectX use screen.',
 screen:'Capture foreground ETS2 rectangle including any overlays. Keep it unobstructed.',
 focus:'Bring an ETS2 window forward. Check windows for success.',
 click:'Single left click in focused editor. May change data.',
 right:'Right click in focused editor.',
 up:'Scroll up three notches.', down:'Scroll down three notches.'
}
const tools=Object.entries(descriptions).map(([name,description])=>{
 const required=['windows','island_check'].includes(name)?[]:['capture','screen','focus','console','escape','water','sand','grass','browser','landing','village','chain','cays','beidao','southsand'].includes(name)?['id']:['id','x','y']
 if(['preview','lab_camera','vertex','brush','sculpt','lab_save','lab_north','lab_south'].includes(name))required.splice(1)
 if(['quay','spit','reefs','kh_fire','kh_garage','bankview','quayinside','quayoutside','northwall','sandedge','eastsea','branch','postal','caydetail','fly_toggle','fly_forward','fly_back','fly_left','fly_right','fly_turn','sandsection','northgrass','southgrass','pladepot'].includes(name))required.splice(1)
 if(name==='pan')required.push('x2','y2')
 if(name==='stroke')required.push('x2','y2','modifier')
 if(name==='lab_height')required.splice(1,2,'centimeters')
 const properties=Object.fromEntries(required.map(k=>[k,{type:'integer',minimum:0,maximum:k==='modifier'?3:2147483647}]))
 if(name==='lab_height')properties.centimeters.maximum=1000
 return {name,description:description+' Coordinates are full-size window pixels including title bar.',inputSchema:{type:'object',properties,required,additionalProperties:false}}
})
async function call({name,arguments:a={}}){
 const t=tools.find(t=>t.name===name)
 if(!t) throw Error('Unknown tool')
 const keys=t.inputSchema.required
 if(Object.keys(a).length!==keys.length||keys.some(k=>!Number.isInteger(a[k])||a[k]<0||a[k]>t.inputSchema.properties[k].maximum))throw Error('Invalid arguments')

 const {stdout}=await promisify(execFile)(process.env.SystemRoot+'\\System32\\WindowsPowerShell\\v1.0\\powershell.exe',
 ['-NoProfile','-NonInteractive','-File',bridge,name,...keys.map(k=>String(a[k]))],{windowsHide:true,timeout:15000,maxBuffer:48*1024*1024})
 const text=stdout.trim()
 if(['screen','capture','preview'].includes(name)){
 if(!text.startsWith('iVBOR'))throw Error('No PNG')
 return {content:[{type:'image',mimeType:'image/png',data:text}]}
 }
 return {content:[{type:'text',text:text||'Input dispatched. Check screen.'}]}
}
for await(const line of createInterface({input:process.stdin})){
 let id=null
 const reply=o=>console.log(JSON.stringify({jsonrpc:'2.0',id,...o}))
 try{
 const req=JSON.parse(line);id=req.id
 if(id===undefined)continue
 switch(req.method){
 case 'initialize':reply({result:{protocolVersion:req.params.protocolVersion,capabilities:{tools:{}},serverInfo:{name:'ets2-editor',version:'0.5.0'}}});break
 case 'ping':reply({result:{}});break
 case 'tools/list':reply({result:{tools}});break
 case 'tools/call':try{reply({result:await call(req.params)})}catch(e){reply({result:{isError:true,content:[{type:'text',text:e.message.slice(-1200)}]}})}break
 default:reply({error:{code:-32601,message:'Unknown method'}})
 }
 }catch{reply({error:{code:-32700,message:'Invalid request'}})}
}



