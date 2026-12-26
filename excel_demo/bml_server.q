/ remove this line when using in production
/ bml_server.q:localhost:9101::
{ if[not x=0; @[x;"\\\\";()]]; value"\\p 9101"; } @[hopen;`:localhost:9101;0];

\l qlib.q
.import.require`bml;