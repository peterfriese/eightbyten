#import "@local/eightbyten:0.2.1": *

#chapter("Unnumbered Chapter", numbering: none)

This chapter should have no number. Sections inside it should also be unnumbered.

#section("First Section")
This section should be unnumbered (not "0.1").

#section("Second Section")
This section should also be unnumbered.

#subsection("A Subsection")
This subsection should be unnumbered.

#subsubsection("A Sub-subsection")
This sub-subsection should be unnumbered.

#chapter("Numbered Chapter One")

Sections here should start at "2.1" — numbering resumes cleanly after the unnumbered chapter.

#section("After Unnumbered")
This section should render as "2.1".

#section("Second")
This section should render as "2.2".

#subsection("Numbered Subsection")
This should render as "2.2.1".

#chapter("Unnumbered Interlude", numbering: none)

An unnumbered interlude between numbered chapters. Sections should be unnumbered.

#section("Interlude Section")
Should be unnumbered.

#chapter("Numbered Chapter Two")

Sections should resume at "3.1" — the counter was not polluted by the unnumbered interlude.

#section("Resuming")
Should render as "3.1".

#section("Second")
Should render as "3.2".
