## Works the installed package against test/stand_in.py. Run by CI in an empty folder.
pkg load automatio
global failed = 0;
function check (name, good)
  global failed
  printf ("%s %s\n", ifelse (good, "ok   ", "FAIL "), name);
  failed += ! good;
endfunction
function r = ifelse (c, a, b)
  if (c) r = a; else r = b; endif
endfunction
function m = message_of (work)
  m = "";
  try
    work ();
  catch problem
    m = problem.message;
  end_try_catch
endfunction
cafe = "Caf\303\251 \"Zur Br\303\274cke\"\nopens at 9 \342\202\254.";

check ("no key", ! isempty (strfind (message_of (@() automatio_ask ("KEY")), "automatio-key.txt")));
setenv ("AUTOMATIO_API_KEY", "wrong");
m = message_of (@() automatio_ask ("KEY")); disp (m)
check ("a wrong key", strcmp (m, "automatio_ask: the API key was refused"));
setenv ("AUTOMATIO_API_KEY", "test-key");

[text, info] = automatio_ask ("SHAKY: where is \"coffee\" in K\303\266ln? 50% \\ off");
check ("an answer, after one lost look", strcmp (text, cafe));
check ("sources", isequal (info.sources, {"https://example.org/a_b?c=%C3%A9", "https://example.com/"}));
check ("cost and day", info.credits == 57 && strcmp (info.asked, strftime ("%Y-%m-%d", localtime (time ()))));
[text, info] = automatio_ask ("SHAKY: where is \"coffee\" in K\303\266ln? 50% \\ off");
check ("from the file at no cost", strcmp (text, cafe) && info.credits == 0 && numel (info.sources) == 2);

columns = {"river", "length in km", "a rank"};
for k = 1:2
  [t, info] = automatio_table ("Rivers", columns);
  check ("a table", isequal (fieldnames (t), {"river"; "length_in_km"; "a_rank"}) ...
         && isequal (t.river, {"Volga"; "Danube"; ""; "Caf\303\251"}) && isequal (t.length_in_km, [3530; 2850.5; 1870; -3]) ...
         && isequaln (t.a_rank, [1; NaN; 3; 4]) && info.credits == ifelse (k == 1, 57, 0));
endfor
t = automatio_table ("NUMBERS", {"a", "b"});  check ("numbers only", isequal (t, struct ("a", [1;3], "b", [2;4.5])));
t = automatio_table ("GAPS", {"a", "b"});     check ("numbers with a gap", isequaln (t, struct ("a", [1;3], "b", [NaN;4])));
t = automatio_table ("UNKNOWN", {"a", "b"});  check ("a column without any value", isequal (t.a, {"x"; "y"}) && isequaln (t.b, [NaN; NaN]));
t = automatio_table ("ONE", {"a", "b"});      check ("one row", isequal (t.a, {"Volga"}) && isequal (t.b, 3530));
t = automatio_table ("SINGLE", "a");          check ("one value", isequal (t.a, 7));
t = automatio_table ("WORDS", {"a", "a!"});   check ("words, and two names that become the same", isequal (struct2cell (t), {{"a";"c"}; {"b";"d"}}));
t = automatio_table ("MIXED", {"1st", "b"});  check ("numbers among words", isequal (t.b, {"1"; "two"}));
check ("a row too short", ! isempty (strfind (message_of (@() automatio_table ("SHORT", {"a", "b"})), "has not the form")));
check ("no rows", ! isempty (strfind (message_of (@() automatio_table ("EMPTY", {"a", "b"})), "has not the form")));
check ("no object", ! isempty (strfind (message_of (@() automatio_ask ("NOTHING")), "has not the form")));
[~, info] = automatio_ask ("LONELY");         check ("no sources", isequal (info.sources, {}));
check ("a run that fails", strcmp (message_of (@() automatio_ask ("ENDS")), "automatio_ask: no answer, the run ended as failed"));

[~, info] = automatio_ask ("LONELY", "again", true);
n = numel (jsondecode (fileread ("automatio-answers.json")));
check ("asked again and put in the same place", info.credits == 57 && n == 10); disp (n)
automatio_ask ("LONELY", "file", "other.json"); check ("another file", exist ("other.json", "file") == 2);
automatio_limit (0);
check ("the limit", ! isempty (strfind (message_of (@() automatio_ask ("OVER")), "no more new questions")));
check ("known answers still come", strcmp (automatio_ask ("LONELY"), cafe));
automatio_limit (5);
fid = fopen ("broken.json", "w"); fputs (fid, "[{\"question\": oops"); fclose (fid);
check ("a broken file is not written over", ! isempty (strfind (message_of (@() automatio_ask ("LONELY", "file", "broken.json")), "cannot be read")));
setenv ("AUTOMATIO_URL", "http://127.0.0.1:9001");
m = message_of (@() automatio_ask ("NOBODY")); disp (m)
check ("no server", ! isempty (strfind (m, "no connection to automatio.ai")));
setenv ("AUTOMATIO_URL", "");
m = message_of (@() automatio_ask ("REAL")); disp (m)
check ("the real server refuses a wrong key", strcmp (m, "automatio_ask: the API key was refused"));
printf ("DONE: %d failed\n", failed);
exit (failed > 0);
