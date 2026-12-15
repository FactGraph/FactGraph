"use strict";
// Both tests read signs from the paper calculation. It finds X by a
// different method from the browser (one parameter versus a cross product).
const {execFileSync} = require("node:child_process");
const {join} = require("node:path");

function reference() {
  const script = `
import json
from check import example, dot, params, location, threshold, primitive
marks, cuts, _, _ = example()
def bits(rows, w):
    return [int(dot(c,w)>0) for c in rows]
marked = [bits(cuts,p) for p in marks]
answer = []
for i in range(1,4):
    p,q = params[i:i+2]
    a,z = params[0], params[-1]
    t = (p*z-a*q)/(p+z-a-q)
    x = location(t,(t-a)*(q-t))
    j = cuts.index(threshold(location(q)[0]))
    variants = []
    for h in (location(q)[0],x[0],(x[0]+location(p)[0])/2):
        new = cuts.copy()
        new[j] = threshold(h)
        assert marked == [bits(new,w) for w in marks]
        assert all(sum(row)==48 for row in marked)
        variants.append(bits(new,primitive(x)))
    answer.append(dict(moved=j, variants=variants))
print(json.dumps(dict(marks=marked, gaps=answer)))
`;
  return JSON.parse(execFileSync("python3",["-B","-c",script],{
    cwd:join(__dirname,"../../papers/six-in-space"), encoding:"utf8"
  }));
}

module.exports = {reference};
