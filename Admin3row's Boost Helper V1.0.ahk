#NoEnv
#SingleInstance Force
SetBatchLines, -1

; ===== SETTINGS =====
imagePath := A_ScriptDir . "\precision.png"
scanInterval := 200
cooldownMax := 45
warningInterval := 3000
; =====================

cooldown := 0
imagePresent := false
warningActive := false
alignmentEnabled := false

; ===== DEBUG GUI =====
Gui, +AlwaysOnTop +ToolWindow   ; removed -SysMenu
Gui, Font, s10, Segoe UI
Gui, Add, Text, vPrecisionText w220 Center, Precision: 0s

Gui, Add, Text, vAlignText w160 Center, Q&E Alignment: Inactive
Gui, Add, Button, gToggleAlign x+5 yp-2 w40 h23, <

Gui, Show, x10 y10, Admin3row's Boost Helper

; ======================

SetTimer, ScanScreen, %scanInterval%
SetTimer, CountdownTick, 1000
return


; ===== IMAGE SCAN =====
ScanScreen:
    CoordMode, Pixel, Screen
    ImageSearch, fx, fy, 0, 0, A_ScreenWidth, A_ScreenHeight, *0 %imagePath%
    if (ErrorLevel = 0) {
        imagePresent := true
        cooldown := cooldownMax
        if (warningActive) {
            SetTimer, WarningVoice, Off
            warningActive := false
        }
    } else {
        imagePresent := false
    }
return


; ===== COUNTDOWN =====
CountdownTick:
    if (!imagePresent && cooldown > 0) {
        cooldown--
        if (cooldown <= 0) {
            cooldown := 0
            if (!warningActive) {
                warningActive := true
                Gosub, WarningVoice
                SetTimer, WarningVoice, %warningInterval%
            }
        }
    }

    GuiControl,, PrecisionText, Precision: %cooldown%s
return


; ===== WARNING SOUND =====
WarningVoice:
    SoundPlay, %A_ScriptDir%\precision_alert.mp3
return


; ===== ALIGNMENT TOGGLE =====

ToggleAlign:
alignmentEnabled := !alignmentEnabled

if (alignmentEnabled)
    GuiControl,, AlignText, Q&E Alignment: Active
else
    GuiControl,, AlignText, Q&E Alignment: Inactive
return


; ===== Q&E REMAP WHEN ACTIVE =====
#If alignmentEnabled
q::
Send, ,
return

e::
Send, .
return
#If


GuiClose:
ExitApp
