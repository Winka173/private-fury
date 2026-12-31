"""Run a program on a separate, invisible Windows desktop. Usage: python bg.py exe args...
No window shows and focus is never taken. Output and exit code pass through."""
import ctypes as C,sys,subprocess,msvcrt,os
from ctypes import wintypes as W
u=C.WinDLL('user32',use_last_error=True);k=C.WinDLL('kernel32',use_last_error=True)
class SI(C.Structure):
    _fields_=[('cb',W.DWORD),('r',W.LPWSTR),('desk',W.LPWSTR),('title',W.LPWSTR)]+[(n,W.DWORD) for n in('x','y','xs','ys','xc','yc','fill','flags')]+[('show',W.WORD),('cb2',W.WORD),('r2',C.c_void_p),('i',W.HANDLE),('o',W.HANDLE),('e',W.HANDLE)]
class PI(C.Structure):_fields_=[('p',W.HANDLE),('t',W.HANDLE),('pid',W.DWORD),('tid',W.DWORD)]
class BL(C.Structure):_fields_=[('a',C.c_longlong),('b',C.c_longlong),('flags',W.DWORD),('mn',C.c_size_t),('mx',C.c_size_t),('n',W.DWORD),('aff',C.c_size_t),('pr',W.DWORD),('sc',W.DWORD)]
class EX(C.Structure):_fields_=[('b',BL),('io',C.c_ulonglong*6),('m',C.c_size_t*4)]
u.CreateDesktopW.restype=W.HANDLE;u.CreateDesktopW.argtypes=[W.LPCWSTR,W.LPCWSTR,C.c_void_p,W.DWORD,W.DWORD,C.c_void_p]
k.CreateJobObjectW.restype=W.HANDLE;k.OpenProcess.restype=W.HANDLE
for f in('AssignProcessToJobObject','ResumeThread','WaitForSingleObject','GetExitCodeProcess','SetInformationJobObject'):getattr(k,f).argtypes=None
desk=u.CreateDesktopW('PirateBackground',None,None,0,0x10000000,None)
if not desk:sys.exit('no hidden desktop %d'%C.get_last_error())
s=SI();s.cb=C.sizeof(SI);s.desk='PirateBackground';s.flags=0x100
def h(fd):
    q=msvcrt.get_osfhandle(fd);os.set_handle_inheritable(q,True);return q
s.i,s.o,s.e=h(0),h(1),h(2)
p=PI();cmd=C.create_unicode_buffer(subprocess.list2cmdline(sys.argv[1:]))
job=W.HANDLE(k.CreateJobObjectW(None,None));x=EX();x.b.flags=0x2000   # the game dies with this wrapper
k.SetInformationJobObject(job,9,C.byref(x),C.sizeof(x))
if not k.CreateProcessW(None,cmd,None,None,True,0x4|0x8000000,None,None,C.byref(s),C.byref(p)):sys.exit('start failed %d'%C.get_last_error())
k.AssignProcessToJobObject(job,W.HANDLE(p.p));k.ResumeThread(W.HANDLE(p.t))
while k.WaitForSingleObject(W.HANDLE(p.p),200)==0x102:pass
c=W.DWORD();k.GetExitCodeProcess(W.HANDLE(p.p),C.byref(c));sys.exit(c.value if c.value<2**31 else c.value-2**32)
