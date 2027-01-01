## Copyright (C) 2027 Automatio
##
## This program is free software: you can redistribute it and/or modify it under
## the terms of the GNU General Public License as published by the Free Software
## Foundation, either version 3 of the License, or (at your option) any later
## version.  See the file COPYING.

## -*- texinfo -*-
## @deftypefn  {} {@var{text} =} automatio_ask (@var{question})
## @deftypefnx {} {[@var{text}, @var{info}] =} automatio_ask (@var{question}, @var{name}, @var{value}, @dots{})
## Ask a question on the web and return the answer as text.
##
## A large language model at automatio.ai searches the web and writes the
## answer, usually in less than a minute.  It can be wrong: look at the
## addresses in @code{@var{info}.sources} before you use it.
##
## The answer is kept in the file @file{automatio-answers.json} in the current
## folder.  The same question is answered from there, at no cost.
##
## Options:
##
## @table @asis
## @item @qcode{"again"}
## true: ask once more and replace the answer in the file.
##
## @item @qcode{"file"}
## Another file for the answers.
## @end table
##
## @var{info} is a struct with the fields @code{sources} (a cell array of
## addresses), @code{asked} (the day of the answer) and @code{credits} (what
## this call cost, 0 from the file).
##
## The API key comes from the environment variable @env{AUTOMATIO_API_KEY} or
## from the file @file{automatio-key.txt} in your home folder.
##
## @example
## @group
## [text, info] = automatio_ask ("When was the last transit of Venus?");
## disp (text), disp (info.sources)
## @end group
## @end example
## @seealso{automatio_table, automatio_limit}
## @end deftypefn

function [text, info] = automatio_ask (question, varargin)

  if (nargin < 1)
    print_usage ();
  endif
  [reply, info] = __answer__ ("automatio_ask", question, {}, varargin{:});
  text = reply.answer;

endfunction

%!error <Invalid call> automatio_ask ()
%!error <QUESTION must be> automatio_ask (1)
%!error <QUESTION must be> automatio_ask ("  ")
%!error <unknown option "fresh"> automatio_ask ("a", "fresh", true)
