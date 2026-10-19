# Immersive Anima, F10 (charscreen, Oct 12, 2026): presses Win+Alt+R once, the Windows Game Bar's own
# "start / stop recording" chord. It only sends that key chord through user32 keybd_event; nothing is
# downloaded, installed or changed. Game Bar saves the clip to Videos\Captures; the game copies it from there.
$sig = '[DllImport("user32.dll")] public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);'
$k = Add-Type -MemberDefinition $sig -Name Kbd -Namespace AnimaCapture -PassThru
$up = 2
$k::keybd_event(0x5B, 0, 0, [UIntPtr]::Zero)
$k::keybd_event(0x12, 0, 0, [UIntPtr]::Zero)
$k::keybd_event(0x52, 0, 0, [UIntPtr]::Zero)
Start-Sleep -Milliseconds 60
$k::keybd_event(0x52, 0, $up, [UIntPtr]::Zero)
$k::keybd_event(0x12, 0, $up, [UIntPtr]::Zero)
$k::keybd_event(0x5B, 0, $up, [UIntPtr]::Zero)
