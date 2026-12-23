/* Owner-only BPL report library: uses existing authenticated BPL Supabase client. */
(function(){
"use strict";
let rows=[];
const el=id=>document.getElementById(id);
function render(){
 const root=el("bplReportsList");if(!root)return;root.replaceChildren();
 const search=(el("bplReportsSearch")?.value||"").trim().toLowerCase();
 const source=el("bplReportsSource")?.value||"";
 const visible=rows.filter(r=>(!source||r.source===source)&&[r.client_name,r.title,r.report_number,r.site_address,r.service_type].join(" ").toLowerCase().includes(search));
 for(const r of visible){
  const div=document.createElement("div");div.className="bpl-report-row";
  const info=document.createElement("div");
  const title=document.createElement("strong");title.textContent=r.title||r.report_number||"Site report";
  const detail=document.createElement("small");detail.textContent=[r.client_name,r.site_address,r.report_number,r.report_date,r.source==="map_tasks"?"Map & Tasks":"Site Reports",r.report_status].filter(Boolean).join(" · ");
  info.append(title,detail);
  const buttons=document.createElement("div");buttons.className="report-actions";
  const view=document.createElement("button");view.type="button";view.className="btn outline small";view.textContent="Open PDF";
  view.onclick=()=>openPdf(r,false);
  const download=document.createElement("button");download.type="button";download.className="btn outline small";download.textContent="↓ Download";
  download.onclick=()=>openPdf(r,true);
  buttons.append(view,download);div.append(info,buttons);root.append(div);
 }
 if(!visible.length){const msg=document.createElement("div");msg.className="smallnote";msg.textContent=rows.length?"No reports match these filters.":"No cloud reports yet. Connect to the private archive on Reports or Map & Tasks and publish a PDF.";root.append(msg)}
 el("bplReportsStatus").textContent=visible.length+" of "+rows.length+" archived reports";
}
async function load(){
 if(typeof sb==="undefined"||!sb||typeof authUser==="undefined"||!authUser){rows=[];if(el("bplReportsStatus"))el("bplReportsStatus").textContent="Sign in to view reports.";return}
 const status=el("bplReportsStatus");status.textContent="Loading saved reports…";
 try{
  const {data,error}=await sb.from("site_reports").select("id,title,client_name,site_address,report_number,service_type,report_status,source,report_date,pdf_path,created_at,client_id").order("created_at",{ascending:false}).limit(400);
  if(error)throw error;rows=data||[];render();
 }catch(e){status.textContent="Unable to load reports: "+e.message}
}
async function openPdf(r,download){
 if(typeof sb==="undefined"||!sb||!authUser)return alert("Sign in to BPL first.");
 if(!r.pdf_path)return alert("This report has no PDF attached.");
 try{
  if(download){
   const {data,error}=await sb.storage.from("site-report-pdfs").download(r.pdf_path);
   if(error)throw error;
   const url=URL.createObjectURL(data),a=document.createElement("a");
   a.href=url;a.download=(r.report_number||r.title||"URBANCARE_Report").replace(/[^a-z0-9_-]/gi,"_")+".pdf";
   document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(url),15000);
  }else{
   const {data,error}=await sb.storage.from("site-report-pdfs").createSignedUrl(r.pdf_path,90);
   if(error)throw error;window.open(data.signedUrl,"_blank","noopener,noreferrer");
  }
 }catch(e){alert("Could not open PDF: "+e.message)}
}
el("bplReportsRefresh")?.addEventListener("click",load);
el("bplReportsSearch")?.addEventListener("input",render);
el("bplReportsSource")?.addEventListener("change",render);
document.querySelector('[data-page="reports"]')?.addEventListener("click",load);
window.UCBplReports={load,render};
})();