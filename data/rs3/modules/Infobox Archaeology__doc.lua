=Direct inclusion=
Top-level page for archaeology infoboxes and lists. Contents:
{|class=wikitable
! Module !! Function !! Invoking template !! Usage
|-
| [[Module:Infobox Archaeology/Excavation hotspot]] || <code>main</code> || [[Template:Infobox Excavation hotspot]] || For use on individual [[excavation hotspot]] pages. Writes to Bucket.
|-
| [[Module:Infobox Archaeology/Lists]] || <code>excavation_hotspots_at_digsite_table</code> || [[Template:ExcavationHotspotList]] || For use on [[dig site]] pages. Lists all excavation hotspots at an excavation site. Reads from Bucket.
|-
| [[Module:Infobox Archaeology/Lists]] || <code>excavation_hotspots_all_table</code> || [[Template:ExcavationHotspotList/All]] || For use at [[excavation hotspots]]. Lists all excavation hotspots at an excavation site. Reads from Bucket.
|-
| [[Module:Infobox Archaeology/Lists]] || <code>excavation_hotspots_at_site_table</code> || [[Template:Excavation hotspots table]] || For use on [[excavation site]] pages. Lists all excavation hotspots at an excavation site. Reads from Bucket.
|-
| [[Module:Infobox Archaeology/Lists]] || <code>material_caches_at_site</code> || [[Template:Infobox Excavation/Site]] || Lists [[material cache]]s at an [[excavation site]].
|-
| [[Module:Infobox Archaeology/Lists]] || <code>material_list_digsite_or_all</code> || [[Template:Material caches list]] || Lists [[material cache]]s at a [[dig site]].
|-
| [[Module:Infobox Archaeology/Lists]] || <code>material_list_digsite_or_all</code> || [[Template:MicrositeList]] || Lists [[material cache]]s at [[archaeology microsite]]s.
|-
| [[Module:Infobox Archaeology/Lists]] || <code>simple_site_list</code> || [[Template:MaterialCacheList/All]] || Lists all [[excavation sites]].
|-
| [[Module:Infobox Archaeology/Lists]] || <code>sites_with_material_caches_table</code> || [[Template:MaterialCacheList]] || Lists all [[excavation sites]] with a particular [[material cache]].
|-
| [[Module:Infobox_Archaeology/Common]] || <code>n/a</code> || <code>n/a</code> || Utility functions.
|-
|}
=Related=
{|class=wikitable
! Module !! Function !! Invoking template !! Usage
|-
| [[Module:Hotspot artefacts]] || <code>main</code> || [[Template:Hotspot artefacts]] || Lists artefacts gatherable at a hotspot, along with related information about research, collectors, and other artefact uses.
|-
| [[Module:Infobox Excavation Site]] || <code>main</code> || [[Template:Infobox Excavation Site]] || Top-level infobox for excavation sites. Lists requirements.
|-
|}