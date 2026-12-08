# Describe endpoints and schemas in .upstream/theta/backend/openapi.json.
#   python3 tool/api/describe.py .upstream/theta/backend/openapi.json e "GET /feed" "POST /posts/{id}/comments"
#   python3 tool/api/describe.py .upstream/theta/backend/openapi.json c PostCard Group
#   python3 tool/api/describe.py .upstream/theta/backend/openapi.json find events   (list paths containing a word)
import json,sys
d=json.load(open(sys.argv[1]));P=d['paths'];C=d['components']['schemas']
SKIP={'ResponseMeta'}
def res(s,depth=0,top=False):
    if '$ref' in s:
        n=s['$ref'].split('/')[-1]
        return n if not top else res(C[n],depth)
    for k in ('anyOf','oneOf'):
        if k in s: return ' | '.join(res(x,depth) for x in s[k])
    if 'allOf' in s: return ' & '.join(res(x,depth) for x in s['allOf'])
    t=s.get('type')
    if 'enum' in s: return 'enum'+json.dumps(s['enum'],ensure_ascii=False)
    if 'const' in s: return json.dumps(s['const'])
    if t=='object' or 'properties' in s:
        req=set(s.get('required',[]));ind='  '*(depth+1);out=['{']
        for k,v in s.get('properties',{}).items():
            if k=='meta': continue
            out.append(f"{ind}{k}{'' if k in req else '?'}: {res(v,depth+1)}")
        out.append('  '*depth+'}');return '\n'.join(out)
    if t=='array' or (isinstance(t,list) and 'array' in t): return '['+res(s.get('items',{}),depth)+']'+('|null' if isinstance(t,list) and 'null' in t else '')
    if isinstance(t,list): t='|'.join(t)
    f=s.get('format');return (t or 'any')+(f'({f})' if f else '')
mode=sys.argv[2]
if mode=='find':
    for path,ops in P.items():
        if any(w in path for w in sys.argv[3:]):
            for m,o in ops.items():
                if m in ('get','post','put','patch','delete'): print(m.upper().ljust(6),path,'-',(o.get('summary') or '')[:90])
    sys.exit(0)
for spec in sys.argv[3:]:
    if mode=='c':
        print('#####',spec, res(C[spec],0,True)); continue
    m,p=spec.split(' ',1);o=P[p][m.lower()]
    print('=====',m,p)
    for prm in o.get('parameters',[]):
        print('  param',prm['in'],prm['name'],'' if prm.get('required') else '?',res(prm.get('schema',{})), (prm.get('description') or '')[:100].replace('\n',' '))
    for ct,v in o.get('requestBody',{}).get('content',{}).items(): print('  BODY',res(v['schema'],1,True))
    for code,r in o.get('responses',{}).items():
        if str(code).startswith('2'):
            for ct,v in r.get('content',{}).items(): print('  RESP',code,res(v['schema'],1))
            if not r.get('content'): print('  RESP',code,'(empty)')
