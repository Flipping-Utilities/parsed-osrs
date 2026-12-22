{{documentation}}
This module calculates the average value of a drop from a given monster. It includes a helper function for other modules to use.
{{Helper module
|name=Average drop value
|fname1=getVal(mob, parse, rdt)
|ftype1=string, boolean, boolean
|fuse1=Returns the average drop value for drops from <code>mob</code>, where mob should be a monster or its version eg <code>Chaos Elemental#P2P</code>. <code>parse</code>, when passed a truthy, attempts to parse text drop rarities (eg common, uncommon etc). <code>rdt</code>, when passed a truthy, adds the average drop value from the rare drop table to the total drop value (assuming 1/1024 chance or rolling rdt).
}}