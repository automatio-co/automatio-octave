# automatio for GNU Octave

Values from the web, to calculate with. You name the columns you need, and get a struct with one vector for each, with the
addresses of the sources. Each answer is kept in a file beside your script, so the script gives the same result the next
time, offline and at no cost.

The answers come from a large language model at [automatio.ai](https://automatio.ai) that searches the web. It can be
wrong: look at the sources before you use a value.

```octave
pkg load automatio
[t, info] = automatio_table ("The eight planets of the Solar System, nearest to the Sun first", ...
                             {"planet", "distance from the Sun in AU", "year in Earth years"});
p = polyfit (log (t.distance_from_the_Sun_in_AU), log (t.year_in_Earth_years), 1)
```

The first number is 1.500: the year grows with the distance to the power of 3/2, Kepler's third law.

![The eight planets as points on a line, with both axes logarithmic](docs/kepler.png)

The whole script is [example/kepler.m](https://github.com/automatio-co/automatio-octave/blob/main/example/kepler.m), with
the answer of 1 January 2027 beside it. So it runs without a key. The question cost 33 credits.

## Install

```octave
pkg install "https://github.com/automatio-co/automatio-octave/releases/download/v1.0.0/automatio-1.0.0.tar.gz"
```

It needs Octave 7.1 or newer and the program `curl`, which comes with Windows, macOS and most Linux systems.

1. Get an account at [automatio.ai](https://automatio.ai). It is free to start with 1,000 credits and no card; paid plans
   start at $18 a month.
2. Make an API key there under Integrations, API keys, and switch on agent runs for it.
3. Put it in the file `automatio-key.txt` in your home folder, or in the environment variable `AUTOMATIO_API_KEY`.

## The functions

| | |
| --- | --- |
| `[t, info] = automatio_table (question, columns)` | A struct with one field for each column: a vector of numbers, or a cell array of strings. What was not found is `NaN` or an empty string. |
| `[text, info] = automatio_ask (question)` | The answer as text. |
| `automatio_limit (n)` | How many new questions may be asked until Octave is closed, 20 at first, so that a loop cannot use up your credits. |

`info` has the fields `sources`, `asked` (the day) and `credits` (the cost of this call, 0 from the file). Both functions
take the options `"again", true` to ask once more and `"file", name` for another file than `automatio-answers.json`.
`help automatio_table` shows more.

## What goes where

The question and the names of the columns go to automatio.ai, nothing else. The key goes to `curl` through a pipe, not on
the command line.

Tested with Octave 7.1, 9.4 and 11.1 on Linux, 9.2 on Windows, and the one of Homebrew on macOS.

This package is made by Automatio, the company behind automatio.ai, and it was written with the help of an AI coding tool.
Questions and problems: [issues](https://github.com/automatio-co/automatio-octave/issues) or support@automatio.ai.
GPL 3 or later.
