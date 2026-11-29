import struct
from macho_classes import defined_objc_classes


def fixture():
    prefix = b'_OBJC_CLASS_$_'
    symbols = [(prefix+b'NIIslandElement', 0x0f, 1),
               (b'_OBJC_METACLASS_$_NIIslandElement', 0x0f, 1),
               (prefix+b'DIMiniElement', 0x01, 0),
               (prefix+b'NotAClass', 0xe1, 0)]
    strings = bytearray(b'\0')
    entries = bytearray()
    for name, typ, section in symbols:
        entries.extend(struct.pack('<IBBHQ', len(strings), typ, section, 0, 0))
        strings.extend(name+b'\0')
    segment_size = 72+160
    command_bytes = segment_size+24
    class_start = 32+command_bytes
    # Invalid UTF-8 outside class symbols deliberately reproduces the old bug.
    raw_names = b'NIIslandElement\0\xa1\xff\0'
    name_start = class_start+8
    symbol_start = name_start+len(raw_names)
    string_start = symbol_start+len(entries)
    header = struct.pack('<8I', 0xfeedfacf, 0x100000c, 0x80000002,
                         6, 2, command_bytes, 0, 0)
    segment = struct.pack('<II16sQQQQiiII', 0x19, segment_size,
                          b'__DATA', 0, 0, 0, 0, 7, 3, 2, 0)
    def section(name, start, size):
        return struct.pack('<16s16sQQ8I', name, b'__DATA', 0, size,
                           start, 3, 0, 0, 0, 0, 0, 0)
    commands = segment+section(b'__objc_classlist', class_start, 8)
    commands += section(b'__objc_classname', name_start, len(raw_names))
    commands += struct.pack('<6I', 2, 24, symbol_start, len(symbols),
                            string_start, len(strings))
    return bytearray(header+commands+b'\0'*8+raw_names+entries+strings), symbol_start


sample, symbol_start = fixture()
assert defined_objc_classes(sample) == {'NIIslandElement'}
negative = []
# A hidden/undefined definition must not evade the class-list coverage check.
for typ in (0x0e, 0x01):
    changed = sample.copy(); changed[symbol_start+4] = typ
    negative.append(changed)
# Bounds errors and missing/short class lists must fail closed.
changed = sample.copy(); struct.pack_into('<I', changed, 20, 0xffffffff)
negative.append(changed)
changed = sample.copy(); struct.pack_into('<Q', changed, 32+72+40, 16)
negative.append(changed)
negative.append(sample[:35])
for index, changed in enumerate(negative):
    try:
        defined_objc_classes(changed)
    except ValueError:
        continue
    raise AssertionError('Malformed fixture was accepted: %d' % index)
print('PASS: defined class only, imported/meta/STAB excluded, invalid unrelated UTF-8 tolerated; 5 malformed cases rejected')
