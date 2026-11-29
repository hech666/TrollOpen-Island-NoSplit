from pathlib import Path
import json, re, subprocess
root = Path(__file__).resolve().parents[1]
compiler = '/var/minis/shared/toolchains/arm64e-modern/clang++'
sdk = '/var/minis/shared/toolchains/sdks/iPhoneOS16.5.sdk'
make = (root/'Makefile').read_text()
dirs = re.search(r'^TORE_COMPONENT_DIRS\s*=\s*(.+)$', make, re.M)[1].split()
priority = {'TOREIslandOriginalResolver.m', 'TOREIslandOriginalPolicy.m', 'TOREIslandOriginalCoreFlow.m', 'TOREIslandLyricsPolicy.m'}
units = sorted((p for d in dirs for p in (root/d).glob('*') if p.suffix in ('.m','.mm')), key=lambda p: (p.name not in priority, str(p)))
base = [compiler,'-target','arm64e-apple-ios16.0','-isysroot',sdk,'-fobjc-arc','-fblocks','-fexceptions','-fobjc-exceptions','-fobjc-arc-exceptions','-Wall','-Wextra','-Werror','-Wno-unused-parameter', '-DTOREIslandManagerState=DIMiniIslandManager', '-DTORE_ELEMENT_LAYOUT_PROVIDER_HEADER="DIMiniLayoutProvider.h"','-DTOJBRLyricsLabel=DILyricsDoubleScrollLabel']
base += ['-I'+str(root/d) for d in dirs]
out = root/'standalone-validation'
out.mkdir(exist_ok=True)
results=[]
for p in units:
    name = str(p.relative_to(root))
    target=out/(p.stem+'.o')
    args=base+(['-std=c++17'] if p.suffix=='.mm' else [])
    # Compile even the excluded adapter for inspection, without linking it.
    result=subprocess.run(args+['-c',str(p),'-o',str(target)],capture_output=True,text=True)
    entry={'source':name,'compiled_release_source':p.name!='TOJBRLyricsAdapter.mm','returncode':result.returncode,'diagnostics':result.stdout+result.stderr}
    results.append(entry)
    print(('PASS' if not result.returncode else 'FAIL')+' '+name,flush=True)
    if result.returncode: print(entry['diagnostics'],flush=True)
    (out/'compile-results.json').write_text(json.dumps({'compiler':compiler,'target':'arm64e-apple-ios16.0','sdk':sdk,'results':results},indent=2)+'\n')
(out/'compile-results.json').write_text(json.dumps({'compiler':compiler,'target':'arm64e-apple-ios16.0','sdk':sdk,'results':results},indent=2)+'\n')
print('UNITS',len(units),'PASS',sum(x['returncode']==0 for x in results),'FAIL',sum(x['returncode']!=0 for x in results),flush=True)
raise SystemExit(any(x['returncode'] for x in results))
