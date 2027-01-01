## Copyright (C) 2027 Automatio
##
## This program is free software: you can redistribute it and/or modify it under
## the terms of the GNU General Public License as published by the Free Software
## Foundation, either version 3 of the License, or (at your option) any later
## version.  See the file COPYING.

## One question to automatio.ai: start a run, look every four seconds until it has ended.
## With curl, since webwrite can send the fields of a form only and not JSON.

function [text, credits] = __web__ (caller, key, goal)

  if (! isempty (regexp (key, '[^\w.-]', "once")))
    error ("%s: the API key was refused", caller);
  endif
  id = ["octave-", hash("md5", sprintf ("%s %.9f %.17g", goal, time (), rand ()))];
  body = jsonencode (struct ("goal", goal, "idempotencyKey", id));
  [job, problem] = call (caller, key, "", body);
  if (isempty (job))
    error ("%s: %s", caller, problem);
  endif
  since = time ();
  misses = 0;
  while (time () - since < 300)
    pause (4);
    [run, problem] = call (caller, key, ["/", job.jobId], "");
    if (isempty (run))
      if (++misses == 5)
        error ("%s: %s", caller, problem);
      endif
      continue;
    endif
    misses = 0;
    if (strcmp (run.status, "running"))
      continue;
    endif
    if (! strcmp (run.status, "completed") || ! isfield (run, "result") || isempty (run.result))
      error ("%s: no answer, the run ended as %s", caller, run.status);
    endif
    text = run.result;
    credits = 0;
    if (isfield (run, "creditsSpent") && isnumeric (run.creditsSpent) && ! isempty (run.creditsSpent))
      credits = run.creditsSpent;
    endif
    return;
  endwhile
  error ("%s: no answer after five minutes", caller);

endfunction

## REPLY is empty when it is worth to try again.
function [reply, problem] = call (caller, key, path, body)

  reply = [];
  problem = "";
  server = getenv ("AUTOMATIO_URL");  # only the tests set it
  if (isempty (server))
    server = "https://automatio.ai";
  endif
  base = strrep (tempname (), '\', "/");
  files = strcat (base, {".head", ".answer", ".data"});
  ## The key goes through a pipe, never into a file or a command line, where others could read it.
  lines = {["url = \"", server, "/api/v1/agent", path, "\""], ["header = \"Authorization: Bearer ", key, "\""], ...
           "silent", "user-agent = \"automatio-octave/1.0.0\"", "connect-timeout = 15", "max-time = 60", ...
           ["dump-header = \"", files{1}, "\""], ["output = \"", files{2}, "\""]};
  unwind_protect
    if (! isempty (body))
      fid = fopen (files{3}, "wb");
      if (fid < 0)
        error ("%s: cannot write in the folder %s", caller, tempdir ());
      endif
      fwrite (fid, body);
      fclose (fid);
      lines(end+1:end+2) = {"header = \"Content-Type: application/json\"", ["data-binary = \"@", files{3}, "\""]};
    endif
    pipe = popen ("curl --config -", "w");
    if (pipe < 0)
      error ("%s: the program curl is missing", caller);
    endif
    fputs (pipe, sprintf ("%s\n", lines{:}));
    code = pclose (pipe);
    if (any (code == [127, 127 * 256]))
      error ("%s: the program curl is missing", caller);
    endif
    status = 0;
    if (exist (files{1}, "file"))
      found = regexp (fileread (files{1}), 'HTTP/[\d.]+ (\d{3})', "tokens");
      if (! isempty (found))
        status = str2double (found{end}{1});
      endif
    endif
    switch (status)
      case 0
        problem = "no connection to automatio.ai";
      case {401, 403}
        error ("%s: the API key was refused", caller);
      case 402
        error ("%s: the Automatio account has no credits left", caller);
      case 429
        problem = "too many requests, try again later";
      case {200, 201, 202}
        try
          reply = jsondecode (fileread (files{2}));
        catch
          problem = "an answer of automatio.ai that cannot be read";
        end_try_catch
      otherwise
        problem = sprintf ("automatio.ai answered with %d", status);
    endswitch
  unwind_protect_cleanup
    for k = 1:3
      if (exist (files{k}, "file"))
        delete (files{k});
      endif
    endfor
  end_unwind_protect

endfunction
