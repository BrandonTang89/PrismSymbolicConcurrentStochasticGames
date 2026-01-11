digraph "DD" {
size = "7.5,10"
center = true;
edge [dir = none];
{ node [shape = plaintext];
  edge [style = invis];
  "CONST NODES" [style = invis];
" p1.a0 " -> " p1.a1 " -> " p2.a0 " -> " p2.a1 " -> " m.0 " -> " m'.0 " -> " m.1 " -> " m'.1 " -> "CONST NODES"; 
}
{ rank = same; node [shape = box]; edge [style = invis];
"  DD  "; }
{ rank = same; " p1.a0 ";
"0x6e3";
}
{ rank = same; " p1.a1 ";
"0x6e2";
"0x6de";
}
{ rank = same; " p2.a0 ";
"0x6e1";
"0x6dd";
}
{ rank = same; " p2.a1 ";
"0x6e0";
"0x6df";
"0x6dc";
"0x6db";
}
{ rank = same; " m.0 ";
"0x6ca";
"0x6ce";
}
{ rank = same; " m'.0 ";
"0x6ba";
"0x696";
"0x6c8";
}
{ rank = same; " m.1 ";
"0x6c7";
"0x695";
"0x6c6";
}
{ rank = same; " m'.1 ";
"0x694";
"0x68d";
}
{ rank = same; "CONST NODES";
{ node [shape = box]; "0x652";
}
}
"  DD  " -> "0x6e3" [style = solid];
"0x6e3" [label = ""];
"0x6e3" -> "0x6de";
"0x6e3" -> "0x6e2" [style = dotted];
"0x6e2" [label = ""];
"0x6e2" -> "0x6e1";
"0x6de" [label = ""];
"0x6de" -> "0x6dd" [style = dotted];
"0x6e1" [label = ""];
"0x6e1" -> "0x6df";
"0x6e1" -> "0x6e0" [style = dotted];
"0x6dd" [label = ""];
"0x6dd" -> "0x6db";
"0x6dd" -> "0x6dc" [style = dotted];
"0x6e0" [label = ""];
"0x6e0" -> "0x6ca";
"0x6df" [label = ""];
"0x6df" -> "0x6ca" [style = dotted];
"0x6dc" [label = ""];
"0x6dc" -> "0x6ce";
"0x6db" [label = ""];
"0x6db" -> "0x6ce" [style = dotted];
"0x6ca" [label = ""];
"0x6ca" -> "0x6c8" [style = dotted];
"0x6ce" [label = ""];
"0x6ce" -> "0x696";
"0x6ce" -> "0x6ba" [style = dotted];
"0x6ba" [label = ""];
"0x6ba" -> "0x694" [style = dotted];
"0x696" [label = ""];
"0x696" -> "0x695" [style = dotted];
"0x6c8" [label = ""];
"0x6c8" -> "0x6c6";
"0x6c8" -> "0x6c7" [style = dotted];
"0x6c7" [label = ""];
"0x6c7" -> "0x68d" [style = dotted];
"0x695" [label = ""];
"0x695" -> "0x694" [style = dotted];
"0x6c6" [label = ""];
"0x6c6" -> "0x694";
"0x694" [label = ""];
"0x694" -> "0x652" [style = dotted];
"0x68d" [label = ""];
"0x68d" -> "0x652";
"0x652" [label = "1"];
}
