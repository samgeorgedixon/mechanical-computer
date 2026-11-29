%org 0x00

ld l1 big
sav

sub l1 mid
st l0 0
nop

res
ld l0 0
nop

%org 0x10

:seven
%db 7

:ten
%db 10

:big
%db 0x00
:mid
%db 0x01
