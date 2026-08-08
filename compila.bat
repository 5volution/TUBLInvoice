@echo off
REM compila.bat - Script para compilar os programas Harbour

echo Compilando UBL Class...
harbour TUBLInvoice.class /n /w /es2
harbour exemplo.prg /n /w /es2

echo Compilando objetos...
harbour -n -Ic:\hb30\include TUBLInvoice.class
harbour -n -Ic:\hb30\include exemplo.c

echo Linkando...
hblink TUBLInvoice.class exemplo.obj /Libpath:c:\hb30\lib /BIN:exemplo.exe /NUL /TRACE

echo Compilação concluída!
