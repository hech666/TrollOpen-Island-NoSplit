"""Read defined ObjC classes, not arbitrary bytes in __objc_classname.

Require all registered classes to have defined external class symbols. This
release intentionally exports its ObjC classes; a stripped or hidden class
must fail the class-list count check, rather than silently escape the audit.
"""
import struct


def defined_objc_classes(data):
    def need(condition, message):
        if not condition:
            raise ValueError(message)

    need(len(data) >= 32, 'truncated Mach-O header')
    magic, cpu, subtype, kind, ncmds, sizeofcmds = struct.unpack_from('<6I', data)
    need(magic == 0xfeedfacf, 'expected thin little-endian Mach-O 64')
    end = 32 + sizeofcmds
    need(end <= len(data), 'truncated load commands')
    offset = 32
    symtab = None
    class_count = 0
    for _ in range(ncmds):
        need(offset + 8 <= end, 'missing load command')
        cmd, size = struct.unpack_from('<II', data, offset)
        need(size >= 8 and offset + size <= end, 'invalid load command size')
        if cmd == 2:  # LC_SYMTAB
            need(size >= 24 and symtab is None, 'invalid/duplicate symbol table')
            symtab = struct.unpack_from('<4I', data, offset + 8)
        elif cmd == 0x19:  # LC_SEGMENT_64
            need(size >= 72, 'truncated segment command')
            count = struct.unpack_from('<I', data, offset + 64)[0]
            need(72 + count * 80 <= size, 'truncated section table')
            for index in range(count):
                at = offset + 72 + index * 80
                name = data[at:at+16].rstrip(b'\0')
                if name != b'__objc_classlist':
                    continue
                length = struct.unpack_from('<Q', data, at + 40)[0]
                start = struct.unpack_from('<I', data, at + 48)[0]
                need(length % 8 == 0 and start + length <= len(data),
                     'invalid ObjC class list')
                class_count += length // 8
        offset += size
    need(offset == end and symtab is not None, 'missing/misaligned symbol table')
    start, count, strings, length = symtab
    need(start + count * 16 <= len(data), 'truncated symbol entries')
    need(strings + length <= len(data), 'truncated symbol strings')
    names = set()
    prefix = b'_OBJC_CLASS_$_'
    for index in range(count):
        strx, typ, section, desc, value = struct.unpack_from(
            '<IBBHQ', data, start + index * 16)
        # Only N_EXT | N_SECT definitions, excluding STAB and undefined imports.
        if typ & 0xe0 or not typ & 1 or (typ & 0x0e) != 0x0e:
            continue
        need(strx < length and section > 0, 'invalid defined symbol')
        stop = data.find(b'\0', strings + strx, strings + length)
        need(stop >= 0, 'unterminated symbol name')
        raw = data[strings + strx:stop]
        if raw.startswith(prefix):
            name = raw[len(prefix):].decode('utf-8')
            need(name and name not in names, 'empty/duplicate class definition')
            names.add(name)
    need(class_count > 0, 'missing ObjC class list')
    need(len(names) == class_count,
         'defined classes do not cover the full ObjC class list: %s/%s' %
         (len(names), class_count))
    return names
