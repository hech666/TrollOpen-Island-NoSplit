"""Negative audit tests, injecting source text in memory only."""
from pathlib import Path
import contextlib, io, runpy
root = Path(__file__).resolve().parents[1]
original = Path.read_text
cases = [
    ('identity query', 'continuation-resolver-r4/source/TOREIslandOriginalResolver.m', None, '\nMGCopyAnswer(@"UniqueDeviceID");\n'),
    ('MAC engine', 'continuation-policy-r4/source/TOREIslandOriginalPolicy.m', None, '\nCCHmacInit();\n'),
    ('guessed class', 'continuation-resolver-r4/source/TOREIslandOriginalResolver.m', '@"DILyricsDoubleScrollLabel"', '@"UIView"'),
    ('wrong reference words', 'continuation-resolver-r4/source/TOREIslandOriginalResolver.m', 'd2a41e7b90c35618:', 'd2a41e7b90c35619:'),
    ('forced feature enable', 'continuation-policy-r4/source/TOREIslandOriginalPolicy.m', 'TOREIslandNotificationEnabled()', 'YES'),
]
for label, name, old, new in cases:
    target=root/name
    def injected(self, *args, **kwargs):
        text=original(self,*args,**kwargs)
        if self == target:
            return text.replace(old,new) if old is not None else text+new
        return text
    Path.read_text=injected
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            runpy.run_path(str(root/'scripts/audit_source.py'),run_name='__main__')
    except SystemExit as error:
        if 'SOURCE AUDIT FAILED:' not in str(error): raise
        print('PASS rejected '+label+': '+str(error),flush=True)
    else:
        raise SystemExit('FAIL auditor accepted '+label)
    finally:
        Path.read_text=original
print('PASS 5/5 negative audit cases; no project source was mutated',flush=True)
