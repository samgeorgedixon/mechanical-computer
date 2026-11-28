%org 0x00

ld l1 ten
sav

sub l1 seven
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
