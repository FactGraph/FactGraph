"""Expand the algebra shorthand in Grok's policy case data into model::Expr trees."""
import ast
import json
import math
import re
import sys
from pathlib import Path

FIELDS = set('reference_income deprivation_rate deprivation_weight count baseline_income horizon_years per_person_nzd fiscal_cost_nzd option_penalty mcf budget_total amount'.split())
OPS = {ast.Add:'add', ast.Sub:'sub', ast.Mult:'mul', ast.Div:'div', ast.Pow:'pow'}

def expression(src, params):
    if type(src) in (int,float):
        src = str(src)
    if not isinstance(src,str) or len(src)>8192 or not re.fullmatch(r'[A-Za-z0-9_+*/(),. \t-]+',src):
        raise ValueError(f'Invalid expression {str(src)[:140]}')
    def visit(t):
        if isinstance(t,ast.Constant) and type(t.value) in (int,float) and math.isfinite(t.value):
            return {'op':'lit','v':t.value}
        if isinstance(t,ast.Name) and t.id in params:
            return {'op':'param','name':t.id}
        if isinstance(t,ast.UnaryOp) and isinstance(t.op,ast.USub):
            return {'op':'neg','a':visit(t.operand)}
        if isinstance(t,ast.BinOp) and type(t.op) in OPS:
            return {'op':OPS[type(t.op)],'a':visit(t.left),'b':visit(t.right)}
        if isinstance(t,ast.Call) and isinstance(t.func,ast.Name) and t.func.id in ('min','max') and len(t.args)==2 and not t.keywords:
            return {'op':t.func.id,'a':visit(t.args[0]),'b':visit(t.args[1])}
        raise ValueError('Unsupported expression '+ast.dump(t)[:120])
    return visit(ast.parse(src.strip(),mode='eval').body)

def expand(data):
    case=data['case']
    params={p['name'] for p in case['params']}
    if len(params)!=len(case['params']):raise ValueError('Duplicate parameter name')
    def walk(x):
        if isinstance(x,dict):
            return {k:(expression(v,params|{'move_percent','move_tenths'}) if k in FIELDS and v is not None else walk(v)) for k,v in x.items()}
        if isinstance(x,list):return [walk(v) for v in x]
        return x
    return {'case':walk(case),'readings':data['readings']}

def repeated_channel_weights(case):
    """Find expanded effects that include a weight applied again in channel_factor."""
    weights = {"treaty_duty": "treaty_trump_factor", "language": "symbolic_trump_factor"}

    def uses(expr, name):
        if isinstance(expr, list):
            return any(uses(x, name) for x in expr)
        if not isinstance(expr, dict):
            return False
        if expr.get("op") == "param" and expr.get("name") == name:
            return True
        return any(uses(x, name) for x in expr.values())

    for mechanism in case["mechanisms"]:
        for effect in mechanism["effects"]:
            name = weights.get(effect["channel"])
            if name and uses(effect["per_person_nzd"], name):
                yield mechanism["id"], effect["group"], name


def unique(pairs):
    d=dict(pairs)
    if len(d)!=len(pairs):raise ValueError('Duplicate JSON field')
    return d

if __name__=='__main__':
    for path in sys.argv[1:]:
        obj=expand(json.loads(Path(path).read_text(),object_pairs_hook=unique))
        print(json.dumps(obj,allow_nan=False,ensure_ascii=False,separators=(',',':')))
