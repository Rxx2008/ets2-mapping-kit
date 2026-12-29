param($op='windows',[long]$id=0,[int]$x=0,[int]$y=0,[int]$x2=0,[int]$y2=0,[int]$modifier=0)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class W {
[DllImport("user32",CharSet=CharSet.Unicode)] public static extern IntPtr SendMessage(IntPtr h,int m,IntPtr w,string s);
[DllImport("user32")] public static extern void keybd_event(byte v,byte s,int f,int e);
[DllImport("user32")] public static extern int MapVirtualKey(int v,int m);
public delegate bool CB(IntPtr w,IntPtr l);
[DllImport("user32")] public static extern bool EnumWindows(CB cb,IntPtr l);
[DllImport("user32")] public static extern bool IsWindowVisible(IntPtr w);
[DllImport("user32")] public static extern int GetWindowThreadProcessId(IntPtr w,out int p);
[DllImport("user32")] public static extern int GetWindowText(IntPtr w,System.Text.StringBuilder s,int n);
[DllImport("user32")] public static extern bool GetWindowRect(IntPtr w,int[] r);
[DllImport("user32")] public static extern bool PrintWindow(IntPtr w,IntPtr d,int f);
[DllImport("user32")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
[DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w);
[DllImport("user32")] public static extern IntPtr GetForegroundWindow();
[DllImport("user32")] public static extern short GetAsyncKeyState(int key);
[DllImport("user32")] public static extern IntPtr WindowFromPoint(long pt);
[DllImport("user32")] public static extern IntPtr GetAncestor(IntPtr w,uint flag);
[DllImport("user32")] public static extern bool SetCursorPos(int x,int y);
[DllImport("user32")] public static extern void mouse_event(int f,int x,int y,int d,int e);
}
"@
[void][W]::SetThreadDpiAwarenessContext([IntPtr](-4))
$p=Get-Process eurotrucks2
if($p.Count -gt 1 -or !$env:ETS2_EXE -or $p.Path -ne $env:ETS2_EXE){throw 'Unexpected process'}
$wins=@{}
[void][W]::EnumWindows({param($h,$l)
$a=0;[void][W]::GetWindowThreadProcessId($h,[ref]$a)
if($a -eq $p.Id -and [W]::IsWindowVisible($h)){
$s=New-Object Text.StringBuilder 512
[void][W]::GetWindowText($h,$s,512)
$r=New-Object int[] 4
[void][W]::GetWindowRect($h,$r)
$wins[$h.ToInt64()]=[ordered]@{id=$h.ToInt64();title=$s.ToString();rect=@($r);active=($h -eq [W]::GetForegroundWindow())}
};return $true},[IntPtr]::Zero)
if(!(@($wins.Values | Where-Object { $_.title -match '^\*?Map editor -' }).Count)){throw 'No Map editor'}
if($op -eq 'windows'){ConvertTo-Json -InputObject @($wins.Values) -Compress;exit}
if(!$wins.ContainsKey($id)){throw 'Unknown ETS2 window'}
$h=[IntPtr]$id
$r=$wins[$id].rect
$w=$r[2]-$r[0];$height=$r[3]-$r[1]
if($op -in 'capture','screen','preview'){
$b=New-Object Drawing.Bitmap $w,$height
$g=[Drawing.Graphics]::FromImage($b)
if($op -ne "capture"){if([W]::GetForegroundWindow() -ne $h){throw "Not foreground"};$g.CopyFromScreen($r[0],$r[1],0,0,$b.Size)}else{$d=$g.GetHdc()
try{$ok=[W]::PrintWindow($h,$d,2)}finally{$g.ReleaseHdc($d)}
if(!$ok){throw 'Capture failed'}}
$g.Dispose()
if($op -eq 'preview'){$b=New-Object Drawing.Bitmap($b,[int]($w/2),[int]($height/2))}
$m=New-Object IO.MemoryStream
$b.Save($m,[Drawing.Imaging.ImageFormat]::Png)
[Convert]::ToBase64String($m.ToArray());exit
}
if($op -eq 'focus'){[W]::SetForegroundWindow($h);exit}
$lab=$op -in 'vertex','brush','sculpt','lab_save','lab_north','lab_south','hover','pan','stroke','lab_camera'
if($lab -or $op -eq 'lab_height'){
 if($wins[$id].title -notmatch '^\*?Map editor - /map/islelab\.mbd' -or [W]::GetForegroundWindow() -ne $h){throw 'Focus islelab first'}
 $line=(Get-CimInstance Win32_Process -Filter "ProcessId=$($p.Id)").CommandLine
 $dir=[IO.Path]::GetFullPath("$PSScriptRoot\..\terrain-lab\native")
 if(!$line -or !$line.Contains(('-homedir "'+$dir+'" -edit islelab '))){throw 'Practice home required'}
 foreach($key in 1,2,16,17,18,91,92){if([W]::GetAsyncKeyState($key) -lt 0){throw 'Release mouse and modifiers'}}
 if($op -eq 'lab_height'){
 if($x -lt 0 -or $x -gt 1000){throw 'Invalid height'}
 Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
 $panel=@($wins.Values|Where-Object title -eq 'Vertex manipulation')
 if($panel.Count -ne 1){throw 'Open vertex panel'}
 $ui=[Windows.Automation.AutomationElement]::FromHandle([intptr]$panel[0].id)
 $controls=$ui.FindAll([Windows.Automation.TreeScope]::Descendants,[Windows.Automation.Condition]::TrueCondition)
 $apply=@($controls|Where-Object {$_.Current.ClassName -eq 'Button' -and $_.Current.Name -eq 'Apply'})
 $edits=@($controls|Where-Object {$_.Current.ClassName -eq 'Edit' -and $_.Current.BoundingRectangle.Top -eq $apply[0].Current.BoundingRectangle.Top}|Sort-Object {$_.Current.BoundingRectangle.Left})
 if($edits.Count -ne 3 -or $apply.Count -ne 1 -or $edits[1].Current.Name -notmatch '^-?\d+\.\d+$'){throw 'Select a vertex first'}
 $value=($x/100.0).ToString('F2',[Globalization.CultureInfo]::InvariantCulture)
 [void][W]::SendMessage([intptr]$edits[1].Current.NativeWindowHandle,12,[intptr]::Zero,$value)
 if($edits[1].Current.Name -ne $value -or [W]::GetForegroundWindow() -ne $h){throw 'Check vertex field'}
 [void][W]::SendMessage([intptr]$apply[0].Current.NativeWindowHandle,245,[intptr]::Zero,$null)
 exit
 }
 if($op -notin 'hover','pan','stroke','lab_north','lab_south'){
 $key=@{vertex=86;brush=66;sculpt=72;lab_save=83;lab_camera=67}[$op]
 $ctrl=$op -in 'sculpt','lab_save'
 if([W]::GetForegroundWindow() -ne $h){throw 'Focus changed'}
 if($ctrl){[W]::keybd_event(17,29,0,0)}
 try{[W]::keybd_event($key,[W]::MapVirtualKey($key,0),0,0);Start-Sleep -Milliseconds 70}
 finally{[W]::keybd_event($key,[W]::MapVirtualKey($key,0),2,0);if($ctrl){[W]::keybd_event(17,29,2,0)}}
 exit
 }
}
if($op -in 'fly_toggle','fly_forward','fly_back','fly_left','fly_right','fly_turn'){
 if($wins[$id].title -notmatch '^Map editor - /map/europe\.mbd ' -or [W]::GetForegroundWindow() -ne $h){throw 'Expected clean focused Europe camera'}
 foreach($key in 1,2,16,17,18,65,68,83,87,91,92){if([W]::GetAsyncKeyState($key) -lt 0){throw 'Release movement keys and modifiers'}}
 if($op -eq 'fly_turn'){
 for($i=0;$i -lt 8;$i++){
 if([W]::GetForegroundWindow() -ne $h){throw 'Focus changed'}
 [W]::mouse_event(1,5,0,0,0)
 Start-Sleep -Milliseconds 18
 }
 exit
 }
 $vk=@{fly_toggle=32;fly_forward=87;fly_back=83;fly_left=65;fly_right=68}[$op]
 $scan=[W]::MapVirtualKey($vk,0)
 try{[W]::keybd_event($vk,$scan,0,0);Start-Sleep -Milliseconds 80}
 finally{[W]::keybd_event($vk,$scan,2,0)}
 exit
}
if($op -in 'water','sand','grass','console','escape','browser','landing','village','chain','cays','beidao','southsand','lab_north','lab_south','sandsection','northgrass','southgrass','pladepot','quay','spit','reefs','kh_fire','kh_garage','bankview','caydetail','quayinside','quayoutside','northwall','branch','postal','eastsea','sandedge'){
 if($op -in 'water','sand','grass'){if($wins[$id].title -ne 'Content browser'){throw 'Expected browser'}}elseif($wins[$id].title -notmatch '^\*?Map editor -'){throw 'Expected map viewport'}
 function SendEditorKey([int]$vk){
 if([W]::GetForegroundWindow() -ne $h){throw 'Focus changed'}
 $scan=[W]::MapVirtualKey($vk,0)
 [W]::keybd_event($vk,$scan,0,0)
 Start-Sleep -Milliseconds 100
 [W]::keybd_event($vk,$scan,2,0)
 Start-Sleep -Milliseconds 65
 }
 if($op -in 'water','sand','grass'){foreach($ch in $op.ToUpper().ToCharArray()){SendEditorKey ([int]$ch)};exit}
 if($op -eq 'console'){SendEditorKey 192;exit}
 if($op -eq 'browser'){SendEditorKey 113;exit}
 if($op -eq 'escape'){SendEditorKey 27;exit}
 $cmd=if($op -eq 'beidao'){'GOTO 464620;493;-153740;0;-1.1'}elseif($op -eq 'cays'){'GOTO 465370;720;-154280;0;-1.1'}elseif($op -eq 'landing'){'GOTO 464778;9;-154219;2.63;-0.19'}elseif($op -eq 'village'){'GOTO 464725;122;-154031;0;-1.1'}elseif($op -eq 'chain'){'GOTO 465290;1550;-153790;0;-1.1'}else{'GOTO 465950;320;-154926;0;-1.1'}
 if($op -eq 'lab_north'){$cmd='GOTO 465570;55;-155065;0;-1.48'}
 if($op -eq 'lab_south'){$cmd='GOTO 466555;55;-154180;0;-1.48'}
 if($op -eq 'sandsection'){$cmd='GOTO 465950;85;-155085;0;-1.57'}
 if($op -eq 'northgrass'){$cmd='GOTO 464574;4;-153900;1.57;-0.2'}
 if($op -eq 'southgrass'){$cmd='GOTO 465975;4;-155069;1.57;-0.21'}
 if($op -eq 'pladepot'){$cmd='GOTO 464726;9;-154093;1.57;-0.23'}
 if($op -eq 'kh_fire'){$cmd='GOTO 288388;112;-281748;0;-1.19'}
 if($op -eq 'kh_garage'){$cmd='GOTO 290024;145;-280272;0;-1.13'}
 if($op -eq 'bankview'){$cmd='GOTO 464739;4;-154157;3.12;-0.19'}
 if($op -eq 'caydetail'){$cmd='GOTO 465220;150;-154550;0;-1.1'}
 if($op -eq 'quayinside'){$cmd='GOTO 464724;4.6;-154149;3.6500000000000004;-0.26'}
 if($op -eq 'quayoutside'){$cmd='GOTO 464752;3;-154129;1.57;-0.14'}
 if($op -eq 'northwall'){$cmd='GOTO 464682;6;-154190;4.5200000000000005;-0.19'}
 if($op -eq 'sandedge'){$cmd='GOTO 466036;44;-155016;0;-1.1'}
 if($op -eq 'quay'){$cmd='GOTO 464732;56;-154118;0;-1.4'}
 if($op -eq 'spit'){$cmd='GOTO 466060;55;-155060;0;-1.1'}
 if($op -eq 'eastsea'){$cmd='GOTO 466041;4;-155059;0;-0.1'}
 if($op -eq 'postal'){$cmd='GOTO 464671;63;-154038;0;-1.57'}
 if($op -eq 'branch'){$cmd='GOTO 464558;220;-153805;0;-1.26'}
 if($op -eq 'reefs'){$cmd='GOTO 465430;820;-154270;0;-1.1'}
 foreach($ch in $cmd.ToCharArray()){if($ch -eq '.'){SendEditorKey 190}elseif($ch -eq ';'){SendEditorKey 186}elseif($ch -eq '-'){SendEditorKey 189}else{SendEditorKey ([int]$ch)}}
 SendEditorKey 13
 exit
}
if($op -notin 'hover','pan','stroke','click','right','down','up' -or $x -lt 0 -or $y -lt 0 -or $x -ge $w -or $y -ge $height){throw 'Invalid action'}
if($op -in 'pan','stroke'){
 foreach($px in $x,$x2){if($px -lt 12 -or $px -ge $w-12){throw 'Outside viewport'}}
 foreach($py in $y,$y2){if($py -lt 100 -or $py -ge $height-36){throw 'Outside viewport'}}
 if($modifier -lt 0 -or $modifier -gt 3){throw 'Invalid modifier'}
}
$x+=$r[0];$y+=$r[1]
function AssertTarget {
$a=0;$child=[W]::WindowFromPoint(([long]$y -shl 32) -bor ($x -band 4294967295L))
[void][W]::GetWindowThreadProcessId($child,[ref]$a)
if($a -ne $p.Id -or [W]::GetForegroundWindow() -ne $h){throw 'Focus or hit test failed'}
if($lab -and [W]::GetAncestor($child,2) -ne $h){throw 'Viewport obstructed'}
}
AssertTarget
if(![W]::SetCursorPos($x,$y)){throw 'Pointer move failed'}
Start-Sleep -Milliseconds 130
AssertTarget
if($op -eq 'hover'){exit}
if($op -in 'pan','stroke'){
 $press=if($op -eq "pan"){8}else{2}
 $mx=@(0,17,16,18)[$modifier]
 $sx=$x;$sy=$y
 if($mx){[W]::keybd_event($mx,[W]::MapVirtualKey($mx,0),0,0)}
 try{
 [W]::mouse_event($press,0,0,0,0)
 Start-Sleep -Milliseconds 55
 for($i=1;$i -le 12;$i++){
 $x=[int]($sx+($x2+$r[0]-$sx)*$i/12)
 $y=[int]($sy+($y2+$r[1]-$sy)*$i/12)
 AssertTarget
 if(![W]::SetCursorPos($x,$y)){throw 'Pointer move failed'}
 Start-Sleep -Milliseconds 16
 }
 }finally{
 [W]::mouse_event(($press*2),0,0,0,0)
 if($mx){[W]::keybd_event($mx,[W]::MapVirtualKey($mx,0),2,0)}
 }
 exit
}
if($op -eq "down"){[W]::mouse_event(2048,0,0,-360,0);exit}
if($op -eq "up"){[W]::mouse_event(2048,0,0,360,0);exit}
if($op -eq "right"){[W]::mouse_event(8,0,0,0,0);[W]::mouse_event(16,0,0,0,0);exit}
[W]::mouse_event(2,0,0,0,0)
[W]::mouse_event(4,0,0,0,0)
'clicked'









