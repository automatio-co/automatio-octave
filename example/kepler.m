## Kepler's third law from the distances and the years of the planets.
## The answer is in automatio-answers.json already, so this runs without a key.
pkg load automatio
[t, info] = automatio_table ("The eight planets of the Solar System, nearest to the Sun first", ...
                             {"planet", "distance from the Sun in AU", "year in Earth years"});
d = t.distance_from_the_Sun_in_AU;
y = t.year_in_Earth_years;
p = polyfit (log (d), log (y), 1);
printf ("year = distance ^ %.3f\n", p(1));

loglog (d, d .^ p(1), "-k", d, y, "o", "markerfacecolor", [0.1 0.5 0.6], "markeredgecolor", "none", "markersize", 9);
text (d * 1.15, y * 0.8, t.planet);
xlim ([0.3, 120]);
grid on

xlabel ("distance from the Sun in AU");
ylabel ("year in Earth years");
title (sprintf ("year = distance^{%.3f}", p(1)));
