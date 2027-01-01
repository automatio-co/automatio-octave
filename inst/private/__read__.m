## Copyright (C) 2027 Automatio
##
## This program is free software: you can redistribute it and/or modify it under
## the terms of the GNU General Public License as published by the Free Software
## Foundation, either version 3 of the License, or (at your option) any later
## version.  See the file COPYING.

## The JSON object in an answer: answer or rows (a cell array, one row for each), and sources.

function reply = __read__ (caller, text, columns)

  from = index (text, "{");
  to = rindex (text, "}");
  try
    data = jsondecode (text(from:to));
    sources = {};
    if (isfield (data, "sources") && ! isempty (data.sources))
      sources = cellstr (data.sources)(:).';
      sources = sources(! cellfun (@isempty, regexp (sources, '^https?://\S+$', "once")));
    endif
    reply.sources = sources;
    if (isempty (columns))
      reply.answer = data.answer;
      good = ischar (data.answer) && ! isempty (data.answer);
    else
      ## jsondecode makes a matrix of rows with numbers only, and a cell array of anything else.
      found = data.rows;
      if (! iscell (found))
        found = num2cell (found, 2);
      endif
      found = cellfun (@(row) one_row (row), found(:), "UniformOutput", false);
      good = ! isempty (found) && all (cellfun (@numel, found) == numel (columns));
      reply.rows = vertcat (found{:});
      good = good && all (cellfun (@(v) isempty (v) || ischar (v) || (isscalar (v) && (isnumeric (v) || islogical (v))), reply.rows(:)));
    endif
  catch
    good = false;
  end_try_catch
  if (! good)
    error ("%s: the answer has not the form that was asked for: %s", caller, text(1:min (end, 200)));
  endif

endfunction

function row = one_row (row)
  if (! iscell (row))
    if (ischar (row))
      row = {row};
    else
      row = num2cell (row);
    endif
  endif
  row = row(:).';
endfunction
