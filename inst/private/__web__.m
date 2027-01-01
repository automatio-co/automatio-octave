## Copyright (C) 2027 Automatio
##
## This program is free software: you can redistribute it and/or modify it under
## the terms of the GNU General Public License as published by the Free Software
## Foundation, either version 3 of the License, or (at your option) any later
## version.  See the file COPYING.

## One question to automatio.ai: start a run, look every four seconds until it has ended.

function [text, credits] = __web__ (caller, key, goal)

  server = getenv ("AUTOMATIO_URL");  # only the tests set it
  if (isempty (server))
    server = "https://automatio.ai";
  endif
  server = [server, "/api/v1/agent"];
  options = weboptions ("HeaderFields", {"Authorization", ["Bearer ", key]; "Content-Type", "application/json"}, ...
                        "UserAgent", "automatio-octave/1.0.0", "Timeout", 30, "ContentType", "text");
  id = ["octave-", hash("md5", sprintf ("%s %.9f %.17g", goal, time (), rand ()))];
  body = jsonencode (struct ("goal", goal, "idempotencyKey", id));
  job = jsondecode (send (caller, @() webwrite (server, body, options), true));
  since = time ();
  misses = 0;
  while (time () - since < 300)
    pause (4);
    answer = send (caller, @() webread ([server, "/", job.jobId], options), misses == 4);
    if (isempty (answer))
      misses++;
      continue;
    endif
    misses = 0;
    run = jsondecode (answer);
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

## An empty answer means: try again.  With LAST, or when trying again is no use, an error.
function answer = send (caller, work, last)
  try
    answer = work ();
  catch problem
    answer = "";
    if (! isempty (regexp (problem.message, '\<40[13]\>', "once")))
      error ("%s: the API key was refused", caller);
    elseif (! isempty (regexp (problem.message, '\<402\>', "once")))
      error ("%s: the Automatio account has no credits left", caller);
    elseif (last)
      error ("%s: no answer from automatio.ai: %s", caller, problem.message);
    endif
  end_try_catch
endfunction
