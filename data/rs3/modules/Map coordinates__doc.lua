{{documentation}}
Converts map coordinates (for interactive wiki maps) to in game camera coordinates ([[Developer console#Developer Coordinates|developer coordinates]]) and vice versa.
{{Helper module
|name=Map coordinates
|fname1=convertMap(z,x,y)
|ftype1=integer, integer, integer
|fuse1=Converts interactive map coordinates into Runescape camera position coordinates
|fname2=convertRS(z,x1,y1,x2,y2)
|ftype2=integer, integer, integer, integer, integer
|fuse2=Converts Runescape camera position coordinates into interactive map coordinates
|fname3=convertInt(int)
|ftype3=integer
|fuse3=Converts integer coordinates (eg from cache) into interactive map coordinates
|fname4=convertDegMin(ns, ndeg, nmin, ew, edeg, emin)
|ftype4=integer or string (1, e, east, -1, w, west), integer, integer, integer or string (1, n, north, -1, s, south), integer, integer
|fuse4=Converts degree and minute coordinates into interactive map coordinates
|fname5=transform(z,x,y,map)
|ftype5=integer, integer, integer, integer
|fuse5=Converts x,y map position to actual rs3 wiki map position. Not normally needed as it is integrated in the other functions.
}}