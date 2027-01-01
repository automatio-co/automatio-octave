## Copyright (C) 2027 Automatio
##
## This program is free software: you can redistribute it and/or modify it under
## the terms of the GNU General Public License as published by the Free Software
## Foundation, either version 3 of the License, or (at your option) any later
## version.  See the file COPYING.

## -*- texinfo -*-
## @deftypefn  {} {@var{n} =} automatio_limit ()
## @deftypefnx {} {} automatio_limit (@var{n})
## The number of new questions that are allowed until Octave is closed.
##
## It starts at 20 and protects your account from a question in a loop.
## Answers from the file do not count.  Without an argument, return what is
## left.
## @seealso{automatio_ask, automatio_table}
## @end deftypefn

function n = automatio_limit (value)

  persistent left = 20;
  if (nargin == 1)
    if (! (isscalar (value) && isnumeric (value) && value >= 0 && value == fix (value)))
      error ("automatio_limit: N must be a whole number");
    endif
    left = value;
  endif
  if (nargin == 0 || nargout > 0)
    n = left;
  endif

endfunction

%!test
%! before = automatio_limit ();
%! automatio_limit (3);
%! assert (automatio_limit (), 3);
%! automatio_limit (before);
%!error <whole number> automatio_limit (1.5)
%!error <whole number> automatio_limit ("a")
