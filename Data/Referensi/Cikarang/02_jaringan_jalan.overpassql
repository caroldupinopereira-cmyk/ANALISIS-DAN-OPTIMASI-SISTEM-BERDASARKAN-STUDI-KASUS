// Jalan calon jaringan kendaraan; akses belum disaring pada tahap unduh.
// Sertakan node geometri dan relasi larangan belok yang terkait.
[out:json][timeout:90][bbox:-6.34,107.10,-6.26,107.19];
way["highway"~"^(motorway|motorway_link|trunk|trunk_link|primary|primary_link|secondary|secondary_link|tertiary|tertiary_link|unclassified|residential|service|living_street)$"]->.roads;
rel(bw.roads)["type"="restriction"]->.restrictions;
(.roads; .restrictions;);
(._; >;);
out meta qt;
