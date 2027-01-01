## Copyright (C) 2027 Automatio
##
## This program is free software: you can redistribute it and/or modify it under
## the terms of the GNU General Public License as published by the Free Software
## Foundation, either version 3 of the License, or (at your option) any later
## version.  See the file COPYING.

## -*- texinfo -*-
## @deftypefn  {} {@var{t} =} automatio_table (@var{question}, @var{columns})
## @deftypefnx {} {[@var{t}, @var{info}] =} automatio_table (@var{question}, @var{columns}, @var{name}, @var{value}, @dots{})
## Ask a question on the web and return values to calculate with.
##
## @var{columns} is a cell array with the names of the columns, with units
## where they matter.  @var{t} is a struct with one field for each column, in
## the same order: a column vector when all values are numbers, otherwise a cell
## array of strings.  The name of a field is the name of the column with
## underscores for everything that cannot be in a name.  A value that was not
## found is NaN, or an empty string.
##
## The answer is kept in the file @file{automatio-answers.json} in the current
## folder.  The same question with the same columns is answered from there, at
## no cost, so a script gives the same result the next time.  See
## @code{automatio_ask} for the options, for @var{info} and for the API key.
##
## @example
## @group
## t = automatio_table ("The eight planets of the Solar System", ...
##       @{"planet", "distance from the Sun in AU", "year in Earth years"@});
## p = polyfit (log (t.distance_from_the_Sun_in_AU), ...
##              log (t.year_in_Earth_years), 1)
##   @result{} the first is 1.5, Kepler's third law
## @end group
## @end example
## @seealso{automatio_ask, automatio_limit}
## @end deftypefn

function [t, info] = automatio_table (question, columns, varargin)

  if (nargin < 2)
    print_usage ();
  endif
  if (ischar (columns))
    columns = {columns};
  endif
  if (! iscellstr (columns) || isempty (columns) || any (cellfun (@(c) isempty (strtrim (c)), columns)))
    error ("automatio_table: COLUMNS must be a cell array of strings");
  endif
  [reply, info] = __answer__ ("automatio_table", question, columns(:).', varargin{:});
  fields = matlab.lang.makeUniqueStrings (matlab.lang.makeValidName (regexprep (columns(:).', '[^A-Za-z0-9]+', '_')));
  t = struct ();
  for k = 1:numel (fields)
    values = reply.rows(:, k);
    ## jsondecode makes [] of a null, or NaN, as the other values of the row are.
    empty = cellfun (@(v) isempty (v) || (isnumeric (v) && isnan (v)), values);
    if (all (cellfun (@isnumeric, values) | empty))
      values(empty) = {NaN};
      t.(fields{k}) = double (vertcat (values{:}));
    else
      values(empty) = {""};
      number = ! cellfun (@ischar, values);
      values(number) = cellfun (@(v) num2str (v, 15), values(number), "UniformOutput", false);
      t.(fields{k}) = values;
    endif
  endfor

endfunction

%!error <Invalid call> automatio_table ("a")
%!error <COLUMNS must be> automatio_table ("a", {})
%!error <COLUMNS must be> automatio_table ("a", {"b", 1})
%!error <QUESTION must be> automatio_table ("", {"b"})
