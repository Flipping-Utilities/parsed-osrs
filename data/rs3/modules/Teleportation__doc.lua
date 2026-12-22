{{documentation}}

This module generates a map of all possible teleportation methods, from data stored in [[bucket:coordinates]] with the <code>type</code> field set to <code>teleport_destination</code>.

It has a <code>blacklist</code> for pages to specifically be excluded, but otherwise includes all bucket entries. 

It combines multiple teleport methods that have the same destination into a single map marker, and uses a <code>whitelist</code> to determine which method is chosen for the marker icon.

It has a <code>sizelist</code> for specifying the size of map markers, otherwise defaulting to 24x24.