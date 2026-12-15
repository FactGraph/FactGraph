# Can the count of copies be checked too?

06:07 UTC, 15 December. [Four sums](../../../experiments/034-priority/five.md) were enough for the test record. The machine check confirmed that each sum worked. Whether a short sum always exists was still a pencil argument.

Try proving a little more. Given a valid upper bound, there should be a short sum giving that bound or a stronger one. That would also handle a least upper bound without asking a solver to find an optimum. Use real coefficients for the existence argument and clear denominators with integer determinants. Test the version with exact ties mixed with strict replies. A theorem for weak inequalities would answer a different question about equality at the limit.

[Duality](https://github.com/madvorak/duality), [farkas_lean](https://github.com/jmoy/farkas_lean) and [CslibFrontier](https://www.cslib.io/cslib-frontier/CslibFrontier/Foundations/LinearAlgebra/Matrix/Farkas.html) already cover forms of the alternative for linear inequalities. Our pinned Lean version differs from those we found. We need bounds on integer coefficients specific to the comparison rows. Try to get these using the linear algebra already in the project.

Give the first pass forty minutes. At twenty minutes look for a checked result on certificates over the reals. If the obstacle is dependency management, keep the direct checker and move to the competing task of tracing which parts of the example a reader can still verify after an edit. A proof on paper is enough to publish the experiment with an explicit limit on what Lean checks.
