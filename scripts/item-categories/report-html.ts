/** Self-contained, searchable HTML audit report (data embedded as JSON). */
import { type AuditFindings, type GroupOut, type ItemEvidence } from "./build";

export function renderAuditHtml(input: {
  meta: { generatedAt: string; itemCount: number; sources: Record<string, number> };
  groups: GroupOut[];
  evidence: ItemEvidence[];
  findings: AuditFindings;
}): string {
  const data = JSON.stringify({
    meta: input.meta,
    groups: input.groups,
    items: input.evidence,
    findings: {
      emptyCategories: input.findings.emptyCategories,
      unroutedClogTabs: input.findings.unroutedClogTabs,
      unusedNavboxes: input.findings.unusedNavboxes,
      contested: input.findings.contested.map((c) => ({ id: c.item.id, sectors: c.sectors })),
    },
  }).replace(/</g, "\\u003c");

  return `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>GE item categories — audit</title>
<style>
:root{color-scheme:light dark;--bg:#fff;--fg:#1d1d1f;--mut:#6b6b73;--line:#e3e3e8;--acc:#b8590f;--chip:#f3f3f6;--sel:#fff3e8}
@media(prefers-color-scheme:dark){:root{--bg:#141416;--fg:#ececf0;--mut:#9a9aa5;--line:#2b2b31;--acc:#f0913f;--chip:#22222a;--sel:#2c2118}}
*{box-sizing:border-box}body{margin:0;font:13px/1.45 system-ui,sans-serif;background:var(--bg);color:var(--fg);display:grid;grid-template-columns:330px 1fr;height:100vh}
aside{border-right:1px solid var(--line);overflow:auto;padding:10px}main{overflow:auto;padding:14px 20px}
h1{font-size:15px;margin:0 0 4px}h2{font-size:14px;margin:18px 0 6px}.mut{color:var(--mut)}
input{width:100%;padding:7px 9px;border:1px solid var(--line);border-radius:6px;background:var(--bg);color:var(--fg);margin:8px 0}
.g{margin-top:10px}.gh{font-weight:600;display:flex;justify-content:space-between;cursor:pointer}.kind{font-size:10px;text-transform:uppercase;color:var(--mut);margin-left:6px}
.c{display:flex;justify-content:space-between;padding:2px 6px 2px 14px;border-radius:4px;cursor:pointer}.c:hover,.c.sel{background:var(--sel)}.c.empty{color:#c0392b}
.n{color:var(--mut);font-variant-numeric:tabular-nums}
table{border-collapse:collapse;width:100%}td,th{text-align:left;padding:4px 6px;border-bottom:1px solid var(--line);vertical-align:top}th{position:sticky;top:0;background:var(--bg)}
img.i{width:22px;height:22px;object-fit:contain;vertical-align:middle}
.chip{display:inline-block;background:var(--chip);border-radius:10px;padding:0 7px;margin:1px 2px;font-size:11px;cursor:pointer}.chip.p{outline:1px solid var(--acc)}
.tabs button{border:1px solid var(--line);background:var(--chip);color:var(--fg);border-radius:6px;padding:4px 10px;margin-right:4px;cursor:pointer}.tabs button.on{border-color:var(--acc)}
.ev{color:var(--mut);font-size:11px}
</style></head><body>
<aside><h1>GE item categories</h1><div class="mut" id="meta"></div>
<input id="q" placeholder="Search items or categories…" autocomplete="off">
<div class="tabs"><button data-v="cats" class="on">Categories</button><button data-v="find">Findings</button></div>
<div id="nav"></div></aside>
<main id="main"></main>
<script id="data" type="application/json">${data}</script>
<script>
const D=JSON.parse(document.getElementById('data').textContent);
const items=new Map(D.items.map(i=>[i.id,i]));
const catByKey=new Map();for(const g of D.groups)for(const c of g.categories)catByKey.set(c.key,{...c,group:g});
const $=s=>document.querySelector(s);const esc=s=>String(s).replace(/[&<>"]/g,m=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[m]));
const icon=i=>i.icon?'<img class="i" loading="lazy" src="https://oldschool.runescape.wiki/images/'+encodeURIComponent(i.icon.replace(/ /g,'_'))+'">':'';
const wiki=i=>'<a href="https://oldschool.runescape.wiki/w/'+encodeURIComponent(i.page.replace(/ /g,'_'))+'" target="_blank">'+esc(i.name)+'</a>';
$('#meta').textContent=D.meta.itemCount+' items · '+new Date(D.meta.generatedAt).toLocaleString();
let view='cats',sel=null;
function nav(){const q=$('#q').value.trim().toLowerCase();let h='';
 if(view==='find'){h='<div class="c" data-f="empty">Empty categories <span class="n">'+D.findings.emptyCategories.length+'</span></div><div class="c" data-f="clog">Unrouted clog tabs <span class="n">'+D.findings.unroutedClogTabs.length+'</span></div><div class="c" data-f="nav">Unused navboxes <span class="n">'+D.findings.unusedNavboxes.length+'</span></div><div class="c" data-f="contested">Contested items <span class="n">'+D.findings.contested.length+'</span></div>';$('#nav').innerHTML=h;return}
 for(const g of D.groups){const cs=g.categories.filter(c=>!q||c.label.toLowerCase().includes(q)||g.label.toLowerCase().includes(q));if(!cs.length)continue;
  h+='<div class="g"><div class="gh">'+esc(g.label)+'<span><span class="n">'+g.count+'</span><span class="kind">'+g.kind+'</span></span></div>';
  for(const c of cs)h+='<div class="c'+(c.count?'':' empty')+(sel===c.key?' sel':'')+'" data-k="'+c.key+'">'+esc(c.label)+'<span class="n">'+(g.kind==='sector'?c.primaryCount+' / ':'')+c.count+'</span></div>';h+='</div>'}
 $('#nav').innerHTML=h}
function chips(i){return Object.keys(i.memberships).map(k=>{const c=catByKey.get(k);return '<span class="chip'+(k===i.primary?' p':'')+'" data-k="'+k+'" title="'+esc(i.memberships[k])+'">'+esc(c?c.group.label+' › '+c.label:k)+'</span>'}).join('')}
function showCat(k){sel=k;const c=catByKey.get(k);nav();
 const rows=c.itemIds.map(id=>items.get(id)).sort((a,b)=>a.name.localeCompare(b.name));
 const prim=rows.filter(i=>i.primary===k).length;
 $('#main').innerHTML='<h1>'+esc(c.group.label)+' › '+esc(c.label)+'</h1><div class="mut">'+esc(c.description||'')+' — <code>'+k+'</code> · '+c.count+' items'+(c.group.kind==='sector'?', '+prim+' primary here':'')+'</div>'+
 '<table><tr><th></th><th>Item</th><th>Evidence</th><th>Primary</th><th>All memberships</th></tr>'+rows.map(i=>'<tr><td>'+icon(i)+'</td><td>'+wiki(i)+' <span class="mut">#'+i.id+'</span></td><td class="ev">'+esc(i.memberships[k])+'</td><td>'+(i.primary===k?'✓':'<span class="chip" data-k="'+i.primary+'">'+esc(catByKey.get(i.primary)?.label||i.primary)+'</span>')+'</td><td>'+chips(i)+'</td></tr>').join('')+'</table>'}
function showItems(q){const rows=D.items.filter(i=>i.name.toLowerCase().includes(q)).slice(0,300);
 $('#main').innerHTML='<h1>Items matching “'+esc(q)+'”</h1><table><tr><th></th><th>Item</th><th>Primary</th><th>Memberships (hover for evidence)</th></tr>'+rows.map(i=>'<tr><td>'+icon(i)+'</td><td>'+wiki(i)+' <span class="mut">#'+i.id+'</span></td><td>'+esc(catByKey.get(i.primary)?.label||i.primary)+'</td><td>'+chips(i)+'</td></tr>').join('')+'</table>'}
function showFinding(f){const F=D.findings;let h='';
 if(f==='empty')h='<h1>Empty categories</h1><ul>'+F.emptyCategories.map(k=>'<li><code>'+k+'</code></li>').join('')+'</ul>';
 if(f==='clog')h='<h1>Collection log tabs not routed to a sector</h1><ul>'+F.unroutedClogTabs.map(t=>'<li>'+esc(t.tab)+' — '+t.items+'</li>').join('')+'</ul>';
 if(f==='nav')h='<h1>Navboxes no rule uses</h1><p class="mut">Navboxes linking ≥3 GE item pages that no category reads — candidates for new indexes.</p><ul>'+F.unusedNavboxes.map(n=>'<li><a target="_blank" href="https://oldschool.runescape.wiki/w/Template:'+encodeURIComponent(n.navbox)+'">'+esc(n.navbox)+'</a> — '+n.items+'</li>').join('')+'</ul>';
 if(f==='contested')h='<h1>Items matched by more than one sector</h1><p class="mut">Primary goes to the first sector in priority order (outlined chip).</p><table>'+F.contested.map(c=>{const i=items.get(c.id);return '<tr><td>'+icon(i)+'</td><td>'+wiki(i)+'</td><td>'+c.sectors.map(k=>'<span class="chip'+(k===i.primary?' p':'')+'" data-k="'+k+'" title="'+esc(i.memberships[k])+'">'+esc(catByKey.get(k).group.label+' › '+catByKey.get(k).label)+'</span>').join('')+'</td></tr>'}).join('')+'</table>';
 $('#main').innerHTML=h}
function overview(){let h='<h1>Primary sectors</h1><p class="mut">Each GE item has exactly one primary category: the first matching sector category in priority order. Facets are overlapping indexes.</p><table><tr><th>Sector</th><th>Primary</th><th>Categories</th></tr>';
 for(const g of D.groups.filter(g=>g.kind==='sector')){const p=g.categories.reduce((n,c)=>n+c.primaryCount,0);h+='<tr><td><b>'+esc(g.label)+'</b><div class="mut">'+esc(g.description)+'</div></td><td>'+p+'</td><td>'+g.categories.map(c=>'<span class="chip" data-k="'+c.key+'">'+esc(c.label)+' '+c.primaryCount+'</span>').join('')+'</td></tr>'}
 $('#main').innerHTML=h+'</table>'}
document.addEventListener('click',e=>{const k=e.target.closest('[data-k]');if(k){showCat(k.dataset.k);return}
 const f=e.target.closest('[data-f]');if(f){showFinding(f.dataset.f);return}
 const b=e.target.closest('.tabs button');if(b){view=b.dataset.v;document.querySelectorAll('.tabs button').forEach(x=>x.classList.toggle('on',x===b));nav();view==='cats'?overview():showFinding('nav')}});
$('#q').addEventListener('input',()=>{nav();const q=$('#q').value.trim().toLowerCase();if(q.length>=2)showItems(q);else if(sel)showCat(sel);else overview()});
nav();overview();
</script></body></html>`;
}
