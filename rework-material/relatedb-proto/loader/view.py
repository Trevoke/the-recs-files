import json,sys
M=json.load(open('model.json'))
for uc in M['use_cases']:
    print('#',uc['title'],'|',uc['goal_level'])
    for k,v in uc.items():
        if k not in('id','title','goal_level') and v: print('  ',k,':',v)
    for it in M['items']:
        if it['use_case']==uc['id']: print(f"   [{it['where'][0]} {it['key']}] {it['text']}" + (f"  NOTE: {it['note']}" if it['note'] else ''))
