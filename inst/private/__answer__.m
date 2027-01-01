## Copyright (C) 2027 Automatio
##
## This program is free software: you can redistribute it and/or modify it under
## the terms of the GNU General Public License as published by the Free Software
## Foundation, either version 3 of the License, or (at your option) any later
## version.  See the file COPYING.

## Look for an answer in the file, otherwise ask and write it down.

function [reply, info] = __answer__ (caller, question, columns, varargin)

  if (! ischar (question) || rows (question) != 1 || isempty (strtrim (question)))
    error ("%s: QUESTION must be a string", caller);
  endif
  again = false;
  file = "automatio-answers.json";
  if (mod (numel (varargin), 2))
    error ("%s: options come in pairs of name and value", caller);
  endif
  for k = 1:2:numel (varargin)
    switch (varargin{k})
      case "again"
        again = logical (varargin{k+1});
      case "file"
        file = varargin{k+1};
      otherwise
        error ("%s: unknown option \"%s\"", caller, disp (varargin{k})(1:end-1));
    endswitch
  endfor

  ## Each entry holds the answer as it came, so that it is read the same way now and later.
  entries = {};
  if (exist (file, "file"))
    try
      entries = jsondecode (fileread (file), "makeValidName", false);
      if (isstruct (entries))
        entries = num2cell (entries);
      endif
      names = cellfun (@(e) [e.question, sprintf("\n%s", cellstr (e.columns){:})], entries, "UniformOutput", false);
    catch
      error ("%s: the file %s cannot be read.  Repair it, or delete it to ask again", caller, file);
    end_try_catch
  else
    names = {};
  endif
  name = [question, sprintf("\n%s", cellstr (columns){:})];
  at = find (strcmp (names, name), 1);
  if (! isempty (at) && ! again)
    entry = entries{at};
    reply = __read__ (caller, entry.reply, columns);
    info = struct ("sources", {reply.sources}, "asked", entry.asked, "credits", 0);
    return;
  endif

  left = automatio_limit ();
  if (left < 1)
    error ("%s: no more new questions until Octave is closed, see automatio_limit", caller);
  endif
  key = getenv ("AUTOMATIO_API_KEY");
  keyfile = fullfile (get_home_directory (), "automatio-key.txt");
  if (isempty (key) && exist (keyfile, "file"))
    key = fileread (keyfile);
  endif
  key = key(key > 32 & key < 127);
  if (isempty (key))
    error ("%s: no API key.  Make one at automatio.ai and put it in the file %s", caller, keyfile);
  endif
  automatio_limit (left - 1);

  if (isempty (columns))
    form = ["{\"answer\": \"...\", \"sources\": [...]}. The answer is in the language of the question, plain text of at" ...
            " most 600 characters, without addresses in it."];
  else
    form = sprintf (["{\"rows\": [...], \"sources\": [...]}. Each row is an array of %d values in the order of these columns:" ...
                     " %s. Write numbers as JSON numbers without units or separators for thousands. Write null for a value you" ...
                     " did not find, never a guess. At most 100 rows."], numel (columns), strjoin (columns, "; "));
  endif
  goal = [question, "\n\nAnswer with one JSON object and nothing else: no Markdown, no text around it. ", form, ...
          " sources: the addresses of the pages with these facts, at most three."];
  [text, credits] = __web__ (caller, key, goal);
  reply = __read__ (caller, text, columns);

  entry = struct ("question", question, "columns", {columns}, "asked", strftime ("%Y-%m-%d", localtime (time ())), ...
                  "credits", credits, "reply", text);
  if (isempty (at))
    at = numel (entries) + 1;
  endif
  entries{at} = entry;
  lines = cellfun (@(e) jsonencode (e), entries, "UniformOutput", false);
  [fid, problem] = fopen (file, "w");
  if (fid < 0)
    warning ("automatio:file", "%s: the answer is not kept, %s: %s", caller, file, problem);
  else
    fprintf (fid, "[\n%s\n]\n", strjoin (lines, ",\n"));
    fclose (fid);
  endif
  info = struct ("sources", {reply.sources}, "asked", entry.asked, "credits", credits);

endfunction
