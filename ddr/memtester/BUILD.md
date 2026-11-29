memtester 4.5.1 (https://github.com/jnavila/memtester, commit c6f60dd), GPL-2.0.
Built as a static 32-bit ARM binary with zig 0.17.1:
    zig cc -target arm-linux-musleabihf -mcpu=cortex_a53 -O2 -static -D_GNU_SOURCE -DPOSIX \
        -D_FILE_OFFSET_BITS=64 -o memtester memtester.c tests.c output.c
sha256 b8eba572a2cf023c3620e8f5990760f0996043427a808f3bdc84e5d233cd67a3
