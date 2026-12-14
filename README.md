# pinewood

Pinewood Bakery in Asheville has a small static website, and it is served from a container: the files in `site/` are copied into an nginx image and run on the shop's own server.

Three things went wrong last season. The security scan the town's farmers market runs on vendor sites flagged the missing browser headers. The printed flyers still say pinewoodbakery.example/old-menu, which has not existed for a year, so every customer who scanned one got an error. And the image had grown past 190 MB because nobody had chosen a small base, so every update took ten minutes to pull on the shop's slow line.

From now on every push builds the image, starts it, and checks it with real requests before anyone deploys it: the headers must be there, a missing page must show the friendly 404, the old menu address must redirect, stylesheets must be compressed, and the image must stay under 100 MB.
