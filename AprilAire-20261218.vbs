'##############################################################################
'#  TEST MODE
'#    True  = cheat keys active: the keyboard stands in for switches so every
'#            feature can be stepped through without a ball
'#    False = real play: cheat keys do nothing
'##############################################################################
Const TEST_MODE = True
'
'  CHEAT KEYS (all features)
'  --------------------------------------------------------------------------
'  Key            Feature         Pretends to be
'  M              MERV            htMAC hit - collect the blinking icon
'  G              MERV            ball through LeftTopReEntry - earn the level when READY
'  N              MERV            new MERV game (level 1)
'  A S D          Skill shot      ball through lane 1 / 2 / 3
'  B              Skill shot      new ball served (starts a skill shot)
'  H              Selector        one revolution of spHeatCool (Thermostat <-> Humidifier)
'  J              Heat/Cool       ball through trgLoop (one ramp loop; 3 starts the mode)
'  W E R Y U I    Heat/Cool       hit target dtHotCold1 .. dtHotCold6 (Heat Blast too)
'  X C V          AQI bumpers     hit bumper 1 / 2 / 3
'  L              IAQ Monitor     every bumper reaches Unhealthy
'  K              IAQ Monitor     ball into kckrIAQMonitor
'  0              IAQ Monitor     restart at level 1
'  O              Zoning          all top lanes complete (lights the next lock)
'  9              Zoning          ball into kickZoning
'  7              Zoning          end multiball now
'  [              Heat Blast      ball through LeftOutLane  (lights ltHeatBlast001)
'  2              Heat Blast      ball through LeftInlane   (lights ltHeatBlast002)
'  3              Heat Blast      ball through RightInlane  (lights ltHeatBlast003)
'  ]              Heat Blast      ball through RightOutLane (lights ltHeatBlast004)
'  4              Heat Blast      all four lights collected (starts the countdown)
'  6              Heat Blast      hit the active (flashing) target - win
'  8              Heat Blast      run the countdown out now
'  ;              UV              hit dtUV
'  '              UV              ball into kickUV (after the hold the kicker fires and the UV tube lights)
'  /              UV              the next target-up kickUV shot wins the mystery draw
'  ,              Game            end the current ball (a ball left on the table plays on)
'  .              Game            add a player (only during player 1's first ball)
'  -              Ball save       start the ball save now (then , to see the save)
'  F              Music           cycle a forced music scene (auto -> plunger -> ... -> off -> auto)
'  P              all             print every feature's status to the debugger
'                                 (feature win lights have no keys: win a feature
'                                  with its own keys and its win light turns on)
'
'  Keys left alone: flippers, plunger, nudge (Z / Space), 1 (start), 5 (coin),
'  Q and T. Results appear in the VPX script debugger ("TEST:" lines).
'##############################################################################



'##############################################################################
'#  MERV PROGRESSION FEATURE
'##############################################################################
'
'  Four levels, each played the same way:
'    1. ICONS  - htMAC / htMAC1 hits collect the level's icons one at a time.
'                Waiting icons are dim (Idle), the target icon blinks, collected
'                icons are solid (Lit). The level light is Idle.
'    2. READY  - once every icon is solid, the level light blinks. A ball rolling
'                through LeftTopReEntry earns the level: its light stays Lit
'                and the next level starts.
'    3. DONE   - after the last level is earned everything stays lit.
'
'  Every light in the feature (icons AND level lights) uses the same four
'  display modes, in its level's colour:
'    "Off"      blacked out: state Off, colour 0,0,0, 0 %
'    "Idle"     On at MERV_DIM_PCT
'    "Blinking" Blinking at MERV_FULL_PCT
'    "Lit"      On at MERV_FULL_PCT
'
'  To change the feature, edit MervDefineLevels / MervDefineColors and the
'  constants below - nothing else should need touching.
'##############################################################################



' ============================================================================
'  CONFIGURATION
' ============================================================================
Const MERV_DIM_PCT  = 5       ' brightness of Idle lights
Const MERV_FULL_PCT = 100      ' brightness of Blinking / Lit lights
Const MERV_DEBUG    = True     ' print progress to the VPX script debugger

Sub MervDefineColors()
    MervColor_Add "MERV10Yellow", 255, 209, 0
    MervColor_Add "MERV13Orange", 247, 119, 30
    MervColor_Add "MERV13CTeal",  11, 164, 180
    MervColor_Add "MERV16Green",  58, 173, 42
    MervColor_Add "White",        255, 255, 255
    MervColor_Add "Black",        0, 0, 0
End Sub

' One line per level, in play order. Icons are cumulative: each level gets the
' previous level's icons plus the ones listed here.
'            group name  colour          icons added at this level                                                    level light
Sub MervDefineLevels()
    MervAddLevel "MERV10",  "MERV10Yellow", Array("ltDustIcon", "ltDanderIcon", "ltMoldIcon", "ltPollenIcon", "ltBacteriaIcon"), "ltMerv10"
    MervAddLevel "MERV13",  "MERV13Orange", Array("ltDustMitesIcon"),                                                        "ltMerv13"
    MervAddLevel "MERV13C", "MERV13CTeal",  Array("ltOdorIcon"),                                                             "ltMerv13C"
    MervAddLevel "MERV16",  "MERV16Green",  Array("ltPollutionIcon", "ltSmokeIcon", "ltVirusIcon"),                          "ltMerv16"
End Sub

' ============================================================================
'  SWITCH HOOKS
' ============================================================================
Sub htMAC_Hit()
    MervOnMacHit
End Sub

Sub htMAC1_Hit()
    MervOnMacHit
End Sub

Sub LeftTopReEntry_Hit()        ' ball came through GateTopLeft
    MervOnReEntry
End Sub

Sub MervOnMacHit()
    Dim lvlName, iconNo, result
    ScoreEvent "MACTarget"
    lvlName = MervCurrentLevel().Name : iconNo = gMervStep + 1     ' the icon this hit captures
    result = MervCollectIcon()
    Select Case result
        Case "step"
            ScoreEvent "MervIcon"
            MervSound MervIconSound(lvlName, iconNo)
            MervLog "icon collected - " & MervCurrentLevel().Name & " step " & (gMervStep + 1)
        Case "levelcomplete"
            ScoreEvent "MervIcon"
            MervSound MervIconSound(lvlName, iconNo)              ' the top of the ladder (with its flourish)
            MervLog MervCurrentLevel().Name & " icons complete - shoot the top left gate"
        Case "ready"
            MervSound MERV_SND_FULL
            MervLog "icons already complete - shoot the top left gate"
        Case "done"
            MervLog "all levels earned - new game (test behaviour)"
            MervNewGame
    End Select
End Sub

Sub MervOnReEntry()
    Dim earned : earned = MervCurrentLevel().Name                  ' the level this pass may earn
    Select Case MervEarnLevel()
        Case "ignored"
            MervLog "top left gate - level not ready yet"
        Case "level"
            MervSound MERV_SND_EARN & Mid(earned, 5)               ' MERV10 -> aqm_merv_earn_10
            MervLog "level earned - now playing " & MervCurrentLevel().Name
        Case "finished"
            MervSound MERV_SND_WIN                                 ' MERV 16 = the CLEAN AIR WIN
            MervLog "final level earned - all lights lit"
    End Select
End Sub

' ---- sounds: air being filtered (suction, vacuum, clean glass and bells) -------------
'   aqm_merv<L>_icon_<n>   icon n of level L (10/13/13C/16): a ladder up the C-major pentatonic;
'                          the last icon of a level has a flourish
'   aqm_merv_full          MAC hit while the icons are already complete: soft reminder
'   aqm_merv_earn_<L>      MERV 10 / 13 / 13C earned: the filter seals, vacuum + bell chord
'                          (chords C -> F -> G across the levels ...)
'   aqm_cleanair_win       ... resolving to C: MERV 16, the huge Clean Air win
Const MERV_SND_FULL   = "aqm_merv_full"
Const MERV_SND_EARN   = "aqm_merv_earn_"
Const MERV_SND_WIN    = "aqm_cleanair_win"
Const MERV_SOUND_VOL  = 0.9

Function MervIconSound(levelName, iconNo)          ' "MERV13C", 3 -> "aqm_merv13C_icon_3"
    MervIconSound = "aqm_merv" & Mid(levelName, 5) & "_icon_" & iconNo
End Function

Sub MervSound(snd)
    PlaySound snd, 0, MERV_SOUND_VOL, 0, 0, 0, 1, 1
End Sub

' ---- cheat keys (TEST_MODE) -------------------------------------------------
'   M = htMAC hit      G = LeftTopReEntry      N = new MERV game
Function MervCheatKey(keycode)
    MervCheatKey = True
    Select Case keycode
        Case KEY_M : TestLog "MERV htMAC hit"       : MervOnMacHit
        Case KEY_G : TestLog "MERV LeftTopReEntry"  : MervOnReEntry
        Case KEY_N : TestLog "MERV new game"        : MervNewGame
        Case Else  : MervCheatKey = False
    End Select
End Function

Sub MervStatus()
    TestLog "MERV status: " & MervCurrentLevel().Name & ", phase " & gMervPhase & ", icon " & (gMervStep + 1)
End Sub

' ============================================================================
'  STATE MACHINE
' ============================================================================
Dim gMervLevel        ' current level, 1-based
Dim gMervStep         ' index of the blinking icon (0-based)
Dim gMervPhase        ' "icons", "ready" or "done"

' Start of game: every level light off, Level 1 begins
Sub MervNewGame()
    MervShowList gMervGroups("LEVELS"), "Off", ""
    MervStartLevel 1
End Sub

' Start a level: icons reset, first icon blinking. Earned level lights stay lit.
Sub MervStartLevel(n)
    gMervLevel = n : gMervStep = 0 : gMervPhase = "icons"
    Dim L : Set L = MervCurrentLevel
    MervShowList gMervGroups("ALL"), "Off", ""
    MervShowList L.Icons, "Idle", L.ColorName
    MervShow L.LevelLight, "Idle", L.ColorName
    If UBound(L.Icons) >= 0 Then MervShow L.Icons(0), "Blinking", L.ColorName
End Sub

' htMAC hit. Returns "step", "levelcomplete", "ready" or "done"
Function MervCollectIcon()
    Select Case gMervPhase
        Case "ready" : MervCollectIcon = "ready"     : Exit Function
        Case "done"  : MervCollectIcon = "done"      : Exit Function
    End Select
    Dim L : Set L = MervCurrentLevel
    MervShow L.Icons(gMervStep), "Lit", L.ColorName
    If gMervStep < UBound(L.Icons) Then
        gMervStep = gMervStep + 1
        MervShow L.Icons(gMervStep), "Blinking", L.ColorName
        MervCollectIcon = "step"
    Else
        gMervPhase = "ready"
        MervShow L.LevelLight, "Blinking", L.ColorName
        MervCollectIcon = "levelcomplete"
    End If
End Function

' LeftTopReEntry pass. Earns the level only in the READY phase.
' Returns "ignored", "level" or "finished"
Function MervEarnLevel()
    If gMervPhase <> "ready" Then MervEarnLevel = "ignored" : Exit Function
    Dim L : Set L = MervCurrentLevel
    MervShow L.LevelLight, "Lit", L.ColorName
    ScoreEvent "MervEarn_" & L.Name
    If gMervLevel < gMervLevelCount Then
        MervStartLevel gMervLevel + 1
        MervEarnLevel = "level"
    Else
        gMervPhase = "done"
        MervEarnLevel = "finished"
        ScoreEvent "MervComplete"
        FeatureWin "CleanAir"                    ' MERV 16 earned
    End If
End Function

' ---- read-only status, for displays / callouts ----
Function MervCurrentLevel()
    Set MervCurrentLevel = gMervLevels(gMervLevel - 1)
End Function

Function MervPhase()
    MervPhase = gMervPhase
End Function

Function MervLevelComplete()               ' True during the READY phase
    MervLevelComplete = (gMervPhase = "ready")
End Function

' ============================================================================
'  DISPLAY MODES  (shared by icons and level lights)
' ============================================================================
' Show one light in a display mode. Nothing (a light missing from the table) is ignored.
Sub MervShow(lt, mode, colorName)
    If Not IsObject(lt) Then Exit Sub
    If lt Is Nothing Then Exit Sub
    Select Case LCase(mode)
        Case "off"      : SetLightLook lt, "Black",   "Off",      0
        Case "idle"     : SetLightLook lt, colorName, "On",       MERV_DIM_PCT
        Case "blinking" : SetLightLook lt, colorName, "Blinking", MERV_FULL_PCT
        Case "lit"      : SetLightLook lt, colorName, "On",       MERV_FULL_PCT
        Case Else : Err.Raise vbObjectError + 4, "MERV", "Unknown display mode: " & mode
    End Select
End Sub

Sub MervShowList(lights, mode, colorName)
    Dim lt
    For Each lt In lights
        MervShow lt, mode, colorName
    Next
End Sub

' ============================================================================
'  SETUP
' ============================================================================
Class MervLevelDef
    Public Name          ' group name, e.g. "MERV13"
    Public ColorName     ' palette colour, e.g. "MERV13Orange"
    Public Icons         ' array of icon lights (cumulative)
    Public LevelLight    ' the level's light, or Nothing if missing
End Class

Dim gMervLevels(), gMervLevelCount
Dim gMervGroups       ' name -> array of lights: "MERV10".."MERV16", "ALL", "LEVELS"
Dim gMervColors       ' colour name -> RGB value
Dim gMervMissing      ' light names not found on the table

Sub MervInit()
    Set gMervColors = CreateObject("Scripting.Dictionary")
    gMervColors.CompareMode = vbTextCompare
    MervDefineColors

    Set gMervGroups = CreateObject("Scripting.Dictionary")
    gMervGroups.CompareMode = vbTextCompare
    gMervMissing = "" : gMervLevelCount = 0
    MervDefineLevels

    Dim levelLights(), i, n : n = -1
    ReDim levelLights(gMervLevelCount - 1)
    For i = 0 To gMervLevelCount - 1
        If Not gMervLevels(i).LevelLight Is Nothing Then
            n = n + 1 : Set levelLights(n) = gMervLevels(i).LevelLight
        End If
    Next
    If n < 0 Then
        gMervGroups("LEVELS") = Array()
    Else
        ReDim Preserve levelLights(n)
        gMervGroups("LEVELS") = levelLights
    End If
    gMervGroups("ALL") = gMervLevels(gMervLevelCount - 1).Icons

    If gMervMissing <> "" Then
        MsgBox "MERV lights not found on the table (check the names):" & vbCrLf & gMervMissing, vbExclamation, "MERV setup"
    End If
End Sub

Sub MervAddLevel(groupName, colorName, newIconNames, levelLightName)
    Dim L, prevIcons
    Set L = New MervLevelDef
    L.Name = groupName : L.ColorName = colorName
    If gMervLevelCount = 0 Then prevIcons = Array() Else prevIcons = gMervLevels(gMervLevelCount - 1).Icons
    L.Icons = ArrayAppend(prevIcons, MervFindLights(newIconNames))
    Set L.LevelLight = MervFindLight(levelLightName)
    ReDim Preserve gMervLevels(gMervLevelCount)
    Set gMervLevels(gMervLevelCount) = L
    gMervLevelCount = gMervLevelCount + 1
    gMervGroups(groupName) = L.Icons
End Sub

' A table light by name, or Nothing (and the name is reported) if it doesn't exist
Function MervFindLight(lightName)
    Dim obj : Set obj = Nothing
    On Error Resume Next
    Set obj = Eval(lightName)
    On Error GoTo 0
    If Not IsObject(obj) Then Set obj = Nothing
    If obj Is Nothing Then gMervMissing = gMervMissing & MissingLine(lightName)
    Set MervFindLight = obj
End Function

' ============================================================================
'  MISSING-OBJECT REPORTS  (used by every feature's setup pop-up)
' ============================================================================
' One line for a "not found on the table" pop-up. If the table has objects
' with a similar name (same letters, ignoring case, spaces, _ - and leading
' zeros), they are listed so a typo or naming mismatch is easy to spot:
'     ltLoop1   <- table has: ltLoop01, ltLoop2
Function MissingLine(objName)
    Dim hint : hint = SimilarTableNames(objName)
    If hint = "" Then
        MissingLine = "  " & objName & "   <- nothing similar on the table" & vbCrLf
    Else
        MissingLine = "  " & objName & "   <- table has: " & hint & vbCrLf
    End If
End Function

Function SimilarTableNames(objName)
    Dim el, nm, stem, found, cnt
    stem = NameStem(objName)
    On Error Resume Next
    For Each el In GetElements
        nm = "" : nm = el.Name
        If nm <> "" Then
            If InStr(1, NameStem(nm), stem, vbTextCompare) > 0 Or InStr(1, stem, NameStem(nm), vbTextCompare) = 1 And Len(NameStem(nm)) >= 4 Then
                If cnt < 6 Then found = found & ", " & nm
                cnt = cnt + 1
            End If
        End If
    Next
    On Error GoTo 0
    If cnt > 6 Then found = found & ", ..."
    If found <> "" Then found = Mid(found, 3)
    SimilarTableNames = found
End Function

' "ltLoop_01" -> "ltloop" : lower case, no spaces/_/-, trailing digits removed
Function NameStem(objName)
    Dim s : s = LCase(Trim(objName))
    s = Replace(Replace(Replace(s, " ", ""), "_", ""), "-", "")
    Do While Len(s) > 0
        If IsNumeric(Right(s, 1)) Then s = Left(s, Len(s) - 1) Else Exit Do
    Loop
    NameStem = s
End Function

' Array of table lights by name; missing ones are skipped (and reported)
Function MervFindLights(names)
    Dim result(), i, n, obj
    n = -1
    If UBound(names) >= 0 Then ReDim result(UBound(names))
    For i = 0 To UBound(names)
        Set obj = MervFindLight(names(i))
        If Not obj Is Nothing Then n = n + 1 : Set result(n) = obj
    Next
    If n < 0 Then
        MervFindLights = Array()
    Else
        ReDim Preserve result(n)
        MervFindLights = result
    End If
End Function

Sub MervLog(msg)
    If MERV_DEBUG Then Debug.Print "MERV: " & msg
End Sub

' ============================================================================
'  LIGHT TOOLKIT  (general purpose: any light, or any named group)
'    SetLight lt, "MERV10Yellow", "Blinking"      SetGroup "MERV13", "MERV13Orange", "On"
'    SetLightColor / SetLightRGB / SetLightState / SetLightBrightness (0-100)
'    SetGroupColor / SetGroupRGB / SetGroupState / SetGroupBrightness
'    GetLightColor / GetLightState / GetLightBrightness
'    GetGroupColor / GetGroupState / GetGroupBrightness   (-> value, or "Mixed")
'  Groups: "MERV10", "MERV13", "MERV13C", "MERV16", "ALL" (icons), "LEVELS"
' ============================================================================

' ---- colours ----
Sub MervColor_Add(colorName, r, g, b)
    gMervColors(colorName) = RGB(r, g, b)      ' adds, or replaces an existing name
End Sub

Function ColorValue(colorName)
    If Not gMervColors.Exists(colorName) Then Err.Raise vbObjectError + 1, "MERV", "Unknown colour: " & colorName
    ColorValue = gMervColors(colorName)
End Function

Function ColorName(value)
    Dim k
    For Each k In gMervColors.Keys
        If gMervColors(k) = value Then ColorName = k : Exit Function
    Next
    ColorName = "RGB(" & (value And &HFF) & "," & ((value \ &H100) And &HFF) & "," & ((value \ &H10000) And &HFF) & ")"
End Function

' ---- states ----
Function StateValue(stateName)
    Select Case LCase(stateName)
        Case "off"      : StateValue = 0
        Case "on"       : StateValue = 1
        Case "blinking" : StateValue = 2
        Case Else : Err.Raise vbObjectError + 2, "MERV", "Unknown state: " & stateName
    End Select
End Function

Function StateName(value)
    Select Case value
        Case 0 : StateName = "Off"
        Case 1 : StateName = "On"
        Case 2 : StateName = "Blinking"
        Case Else : StateName = "Unknown(" & value & ")"
    End Select
End Function

' ---- single light ----
Sub SetLightRGB(lt, r, g, b)
    lt.Color = RGB(r, g, b) : lt.ColorFull = RGB(r, g, b)
End Sub

Sub SetLightColor(lt, colorName)
    Dim c : c = ColorValue(colorName)
    lt.Color = c : lt.ColorFull = c
End Sub

Sub SetLightState(lt, stateName)
    lt.State = StateValue(stateName)
End Sub

Sub SetLightBrightness(lt, pct)
    lt.IntensityScale = pct / 100
End Sub

Sub SetLight(lt, colorName, stateName)
    SetLightColor lt, colorName
    SetLightState lt, stateName
End Sub

Sub SetLightLook(lt, colorName, stateName, pct)
    SetLight lt, colorName, stateName
    SetLightBrightness lt, pct
End Sub

Function GetLightColor(lt)
    GetLightColor = ColorName(lt.Color)
End Function

Function GetLightState(lt)
    GetLightState = StateName(lt.State)
End Function

Function GetLightBrightness(lt)
    GetLightBrightness = Round(lt.IntensityScale * 100)
End Function

' ---- groups ----
Function GetGroup(groupName)
    If Not gMervGroups.Exists(groupName) Then Err.Raise vbObjectError + 3, "MERV", "Unknown group: " & groupName
    GetGroup = gMervGroups(groupName)
End Function

Sub SetGroup(groupName, colorName, stateName)
    Dim lt
    For Each lt In GetGroup(groupName)
        SetLight lt, colorName, stateName
    Next
End Sub

Sub SetGroupColor(groupName, colorName)
    Dim lt
    For Each lt In GetGroup(groupName)
        SetLightColor lt, colorName
    Next
End Sub

Sub SetGroupRGB(groupName, r, g, b)
    Dim lt
    For Each lt In GetGroup(groupName)
        SetLightRGB lt, r, g, b
    Next
End Sub

Sub SetGroupState(groupName, stateName)
    Dim lt
    For Each lt In GetGroup(groupName)
        SetLightState lt, stateName
    Next
End Sub

Sub SetGroupBrightness(groupName, pct)
    Dim lt
    For Each lt In GetGroup(groupName)
        SetLightBrightness lt, pct
    Next
End Sub

Function GetGroupColor(groupName)
    GetGroupColor = GroupCommonValue(groupName, "color")
End Function

Function GetGroupState(groupName)
    GetGroupState = GroupCommonValue(groupName, "state")
End Function

Function GetGroupBrightness(groupName)
    GetGroupBrightness = GroupCommonValue(groupName, "brightness")
End Function

' The value shared by every light in the group, or "Mixed"
Function GroupCommonValue(groupName, kind)
    Dim lt, v, first : first = True
    For Each lt In GetGroup(groupName)
        If first Then
            v = LightValue(lt, kind) : first = False
        ElseIf LightValue(lt, kind) <> v Then
            GroupCommonValue = "Mixed" : Exit Function
        End If
    Next
    GroupCommonValue = v
End Function

Function LightValue(lt, kind)
    Select Case kind
        Case "color"      : LightValue = GetLightColor(lt)
        Case "state"      : LightValue = GetLightState(lt)
        Case "brightness" : LightValue = GetLightBrightness(lt)
    End Select
End Function

' ---- helpers ----
' Copy blink speed/pattern from the first MERV icon to a list of lights
Sub MatchBlinkToMervIcons(lights)
    Dim ref, lt
    Set ref = Nothing
    If gMervLevelCount > 0 Then
        If UBound(gMervLevels(0).Icons) >= 0 Then Set ref = gMervLevels(0).Icons(0)
    End If
    If ref Is Nothing Then Exit Sub
    For Each lt In lights
        If IsObject(lt) Then
            If Not lt Is Nothing Then lt.BlinkInterval = ref.BlinkInterval : lt.BlinkPattern = ref.BlinkPattern
        End If
    Next
End Sub

Function ArrayAppend(a, b)
    Dim result(), i, n
    If UBound(a) + UBound(b) + 1 < 0 Then ArrayAppend = Array() : Exit Function
    ReDim result(UBound(a) + UBound(b) + 1)
    n = 0
    For i = 0 To UBound(a)
        Set result(n) = a(i) : n = n + 1
    Next
    For i = 0 To UBound(b)
        Set result(n) = b(i) : n = n + 1
    Next
    ArrayAppend = result
End Function

'##############################################################################
'#  END MERV PROGRESSION FEATURE
'##############################################################################



'##############################################################################
'#  FEATURE WIN LIGHTS  (toward Wizard mode)
'##############################################################################
'
'  One light per feature. Each light is dim (Idle, MERV_DIM_PCT) until its
'  feature is won, then blinks for FW_JUST_WON_MS and stays Lit. Winning the
'  same feature again changes nothing. Lights stay lit across balls and only
'  reset on a new game (FeatureWinsNewGame).
'
'    Key             Light                 Earned by
'    "Humidification" ltHumidificationWin  winning Humidity mode (exactly 45 % RH; spinner on Humidifier)
'    "CleanAir"      ltCleanAirWin         earning MERV 16 (last MERV level)
'    "UV"            ltUVWin               winning the UV feature (kickUV)
'    "Zoning"        ltZoningWin           starting Zoning multiball (3rd lock)
'    "HotCold"       ltHotColdWin          winning Heat/Cool (exactly 72 F; spinner on Thermostat)
'    "FreshAir"      ltFreshAirWin         completing IAQ Monitor level 5
'
'  A feature reports a win with:   FeatureWin "HotCold"
'  When all six are lit, WizardModeReady is called (empty for now).
'  Each light blinks on its own timer (hooks written at start-up).
'  To theme a light later, change its colour in FeatureWinsDefine.
'##############################################################################

' ---- configuration -----------------------------------------------------------
Const FW_JUST_WON_MS = 2000      ' blink time when a light is first won

' One line per light: key, light name, palette colour
Sub FeatureWinsDefine()
    FW_Add "Humidification", "ltHumidificationWin", "White"
    FW_Add "CleanAir",       "ltCleanAirWin",       "White"
    FW_Add "UV",             "ltUVWin",             "White"
    FW_Add "Zoning",         "ltZoningWin",         "White"
    FW_Add "HotCold",        "ltHotColdWin",        "White"
    FW_Add "FreshAir",       "ltFreshAirWin",       "White"
End Sub

' ---- state -------------------------------------------------------------------
Dim gFWKeys(), gFWLights(), gFWColors(), gFWWon(), gFWCount, gFWMissing
Dim gFWWizardCalled   ' True once WizardModeReady has fired this game

Sub FeatureWinsStartFeature()
    gFWCount = 0 : gFWMissing = ""
    FeatureWinsDefine
    If gFWMissing <> "" Then MsgBox "Feature win lights not found on the table:" & vbCrLf & gFWMissing, vbExclamation, "Feature win setup"
    FeatureWinsNewGame
End Sub

Sub FW_Add(key, lightName, colorName)
    Dim lt, i
    i = gFWCount
    ReDim Preserve gFWKeys(i), gFWLights(i), gFWColors(i), gFWWon(i)
    Set lt = AqFind(lightName, False)
    If lt Is Nothing Then gFWMissing = gFWMissing & MissingLine(lightName)
    gFWKeys(i) = key : Set gFWLights(i) = lt : gFWColors(i) = colorName : gFWWon(i) = False
    If Not lt Is Nothing Then
        lt.TimerEnabled = False
        ExecuteGlobal "Sub " & lightName & "_Timer()" & vbNewLine & "    FW_JustWonDone " & i & vbNewLine & "End Sub"
    End If
    gFWCount = gFWCount + 1
End Sub

' New game: every win light back to dim
Sub FeatureWinsNewGame()
    Dim i
    gFWWizardCalled = False
    For i = 0 To gFWCount - 1
        gFWWon(i) = False
        If Not gFWLights(i) Is Nothing Then gFWLights(i).TimerEnabled = False
        MervShow gFWLights(i), "Idle", gFWColors(i)
    Next
End Sub

' ---- events --------------------------------------------------------------------
' A feature was won. key = "HotCold", "Zoning", "CleanAir", "FreshAir", ...
Sub FeatureWin(key)
    Dim i
    If IsEmpty(gFWCount) Then Exit Sub                 ' feature not started
    i = FW_Index(key)
    If i < 0 Then FWLog "unknown feature key: " & key : Exit Sub
    If gFWWon(i) Then FWLog key & " won again - light already lit" : Exit Sub
    gFWWon(i) = True
    ScoreEvent "FeatureWinLight"
    FWLog key & " WON  (" & FW_WonCount() & " of " & gFWCount & ")"
    MervShow gFWLights(i), "Blinking", gFWColors(i)
    If Not gFWLights(i) Is Nothing Then
        gFWLights(i).TimerInterval = FW_JUST_WON_MS
        gFWLights(i).TimerEnabled = True
    End If
    If AllFeatureWinsLit() And Not gFWWizardCalled Then
        gFWWizardCalled = True
        FWLog "ALL FEATURES WON - Wizard mode ready"
        ScoreEvent "WizardReady"
        WizardModeReady
    End If
End Sub

' The just-won blink is over: solid from now on
Sub FW_JustWonDone(i)
    If Not gFWLights(i) Is Nothing Then gFWLights(i).TimerEnabled = False
    If gFWWon(i) Then MervShow gFWLights(i), "Lit", gFWColors(i)
End Sub

' Placeholder: Wizard mode starts here later
Sub WizardModeReady()
End Sub

' ---- read-only -----------------------------------------------------------------
Function AllFeatureWinsLit()
    AllFeatureWinsLit = (gFWCount > 0 And FW_WonCount() = gFWCount)
End Function

Function FeatureWon(key)
    Dim i : i = FW_Index(key)
    FeatureWon = False
    If i >= 0 Then FeatureWon = gFWWon(i)
End Function

Function FW_WonCount()
    Dim i, n : n = 0
    For i = 0 To gFWCount - 1
        If gFWWon(i) Then n = n + 1
    Next
    FW_WonCount = n
End Function

Function FW_Index(key)
    Dim i
    FW_Index = -1
    For i = 0 To gFWCount - 1
        If StrComp(gFWKeys(i), key, vbTextCompare) = 0 Then FW_Index = i : Exit Function
    Next
End Function

Sub FeatureWinsStatus()
    Dim i, s
    For i = 0 To gFWCount - 1
        If gFWWon(i) Then s = s & "  " & gFWKeys(i) & "=WON" Else s = s & "  " & gFWKeys(i) & "=-"
    Next
    TestLog "WINS status: " & FW_WonCount() & " of " & gFWCount & " |" & s
End Sub

Sub FWLog(msg)
    If MERV_DEBUG Then Debug.Print "WINS: " & msg
End Sub

'##############################################################################
'#  END FEATURE WIN LIGHTS
'##############################################################################







'##############################################################################
'#  AQI BUMPER FEATURE  (AprilAire Healthy Air Monitor jet bumpers)
'##############################################################################
'
'  One template, any number of bumpers. Each bumper is a set of table objects
'  that share a name SUFFIX ("" for the first, "2" for the second, ...):
'
'    AQBumper<sfx>          Bumper      Cap Visible OFF (physics, ring, skirt)
'    AQCapTop<sfx>          Primitive   aqm_cap_top.obj    / aqm_cap_top.png
'    AQRingLight<sfx>       Primitive   aqm_ring_light.obj / aqm_ring_light.png
'    AQWordGood<sfx>        Primitive   aqm_word_plane.obj / aqm_word_good_colored.png
'    AQWordFair<sfx>        Primitive   aqm_word_plane.obj / aqm_word_fair_colored.png
'    AQWordConcerning<sfx>  Primitive   aqm_word_plane.obj / aqm_word_concerning_colored.png
'    AQWordUnhealthy<sfx>   Primitive   aqm_word_plane.obj / aqm_word_unhealthy_colored.png
'    AQRingGlow<sfx>        Light       optional playfield glow
'  Materials (shared): AQ_RingOff, AQ_RingGood, AQ_RingFair, AQ_RingConcerning, AQ_RingUnhealthy
'
'  Each bumper is a state machine with a hit counter inside it:
'
'    State         Ring / word        Hits to move on           Next state
'    "Off"         dark               1                         "Good"
'    "Good"        green  / Good      AQ_LEVEL_HITS(lvl)(0)     "Fair"
'    "Fair"        yellow / Fair      AQ_LEVEL_HITS(lvl)(1)     "Concerning"
'    "Concerning"  orange / Concern.  AQ_LEVEL_HITS(lvl)(2)     "Unhealthy"
'    "Unhealthy"   red    / Unhealthy stays here until the next IAQ Monitor level
'    "Attract"     cycles colours     hits ignored              (AQ(i).Attract False -> previous state)
'
'  The hit counts come from the current IAQ Monitor level (see below).
'
'  Every hit (in a lit state) also flashes the ring; the counter resets to 0
'  each time the bumper changes state.
'
'  To add a bumper: copy/paste a full set in the editor, rename with the next
'  suffix, and add one AQ_Add line in AQ_DefineBumpers. That's all - its hit
'  and timer hooks are generated automatically.
'
'  API (index 0 = first bumper, 1 = second, ...):
'    AQ(i).SetLevel lvl      lvl = AQ_GOOD | AQ_FAIR | AQ_CONCERNING | AQ_UNHEALTHY | AQ_OFF
'    AQ(i).SetRing lvl       ring colour only
'    AQ(i).SetWord lvl, on   one word on/off (deadfront: off = invisible)
'    AQ(i).AllWords on       every word on/off
'    AQ(i).Flash             ring flash
'    AQ(i).Attract on        slow colour cycle
'    AQ(i).Level             current level (AQ_OFF..AQ_UNHEALTHY)
'    AQ(i).State             current state name ("Off", "Good", ... "Attract")
'    AQ(i).Hits              hits counted in the current state
'    AQ_SetLevelAll lvl      every bumper at once
'##############################################################################

Const AQ_OFF = -1, AQ_GOOD = 0, AQ_FAIR = 1, AQ_CONCERNING = 2, AQ_UNHEALTHY = 3

' ---- tuning ------------------------------------------------------------------
Const AQ_RING_IDLE   = 0.35   ' ring BlendDisableLighting while lit and idle (0..1)
Const AQ_RING_PEAK   = 1.00   ' ring flash peak
Const AQ_FLASH_MS    = 220    ' flash decay time
Const AQ_WORD_LEVEL  = 0.85   ' word brightness
Const AQ_GLOW_PEAK   = 60     ' optional glow light intensity at flash peak
Const AQ_GLOW_IDLE   = 12
Const AQ_TICK_MS     = 16
Const AQ_ATTRACT_MS  = 900    ' attract mode: time per colour
Const AQ_ALARM_MS        = 3000   ' all three Unhealthy: they blink fast this long ('loaded and ready')
Const AQ_ALARM_TOGGLE_MS = 90     ' ... on/off this fast

' Hits needed per bumper state, one row per IAQ Monitor level (1-5):
'        Good>Fair  Fair>Concerning  Concerning>Unhealthy  Unhealthy>Good (unused: Unhealthy sticks)
Dim AQ_LEVEL_HITS : AQ_LEVEL_HITS = Array( _
    Array(1, 3, 5, 8), _
    Array(1, 3, 5, 8), _
    Array(1, 3, 5, 8), _
    Array(1, 3, 5, 8), _
    Array(1, 3, 5, 8))

' ---- bumpers on this table: ONE line per bumper ---------------------------------
' AQ_Add creates the bumper AND writes its AQBumper<sfx>_Hit / _Timer hook Subs,
' so nothing else needs adding for a new bumper.
Sub AQ_DefineBumpers()
    AQ_Add ""          ' AQBumper,  AQCapTop,  AQRingLight,  AQWord...
    AQ_Add "2"         ' AQBumper2, AQCapTop2, AQRingLight2, AQWord...2
    AQ_Add "3"         ' AQBumper3, AQCapTop3, AQRingLight3, AQWord...3
End Sub

' ============================================================================
'  ONE BUMPER
' ============================================================================
Class AqiBumper
    Public Name                         ' e.g. "AQBumper2" (for logs)
    Public Index                        ' 0, 1, 2 ... (picks this bumper's slam sample)
    Public Bumper, Cap, Ring, Glow      ' table objects (Nothing if missing)
    Public Words                        ' Good, Fair, Concerning, Unhealthy
    Public State                        ' "Off", "Good", "Fair", "Concerning", "Unhealthy", "Attract"
    Public Level                        ' AQ_OFF..AQ_UNHEALTHY (the colour currently shown)
    Public Hits                         ' hits counted in the current state
    Private mFlashT, mAttractT, mResumeLevel
    Private mAlarmT                     ' ms of 'ready' alarm blinking left (0 = none)

    Public Sub Setup(sfx)
        Dim w(3), wordNames, i
        Name = "AQBumper" & sfx
        Set Bumper = AqFind("AQBumper" & sfx, True)
        Set Cap    = AqFind("AQCapTop" & sfx, True)
        Set Ring   = AqFind("AQRingLight" & sfx, True)
        Set Glow   = AqFind("AQRingGlow" & sfx, False)
        wordNames = Array("Good", "Fair", "Concerning", "Unhealthy")
        For i = 0 To 3
            Set w(i) = AqFind("AQWord" & wordNames(i) & sfx, True)
            If Not w(i) Is Nothing Then w(i).Visible = False : w(i).BlendDisableLighting = AQ_WORD_LEVEL
        Next
        Words = w
        mFlashT = -1 : mAttractT = 0 : mResumeLevel = AQ_GOOD : mAlarmT = 0
        If Not Bumper Is Nothing Then Bumper.TimerInterval = AQ_TICK_MS : Bumper.TimerEnabled = False
        EnterLevel AQ_OFF
    End Sub

    ' ---- state entry ----------------------------------------------------------
    ' Enter a colour state (AQ_OFF..AQ_UNHEALTHY): counter resets, ring + word update
    Public Sub EnterLevel(lvl)
        Hits = 0
        mAlarmT = 0                                 ' a new reading ends any alarm blinking
        If lvl = AQ_OFF Then State = "Off" Else State = AqLevelName(lvl)
        ShowLevel lvl
    End Sub

    ' kept for the API: same as EnterLevel
    Public Sub SetLevel(lvl)
        EnterLevel lvl
    End Sub

    ' ---- events ---------------------------------------------------------------
    ' Ball hit: count it; enough hits moves to the next state. Lit states flash.
    Public Sub Hit()
        Select Case State
            Case "Attract"
                AqLog Name & " hit during attract - ignored"
                Exit Sub
            Case "Off"
                EnterLevel AQ_GOOD
                AqLog Name & " Off -> Good"
            Case "Unhealthy"
                Hits = Hits + 1                          ' stays Unhealthy until the next level
            Case Else
                Hits = Hits + 1
                If Hits >= AqHitsNeeded(Level) Then
                    Dim fromName : fromName = State
                    EnterLevel Level + 1
                    ScoreEvent "BumperWorse"
                    AqLog Name & " " & fromName & " -> " & State
                    If State = "Unhealthy" Then IAQM_BumperUnhealthy
                Else
                    AqLog Name & " " & State & " hit " & Hits & " of " & AqHitsNeeded(Level)
                End If
        End Select
        ScoreEvent "BumperHit"
        AQ_PlayHitSound Level, Bumper, Index    ' this bumper's slam + the tone of the reading AFTER this hit
        Flash
    End Sub

    ' 'Loaded and ready': blink the current reading fast for ms (ring + word on/off)
    Public Sub AlarmBlink(ms)
        mAlarmT = ms
        RunTimer
    End Sub

    Public Sub Attract(onOff)
        If CBool(onOff) Then
            If State = "Attract" Then Exit Sub
            mResumeLevel = Level : State = "Attract" : mAttractT = 0
        ElseIf State = "Attract" Then
            EnterLevel mResumeLevel
        End If
        RunTimer
    End Sub

    ' called from the bumper's own timer
    Public Sub Tick()
        Dim k, lvl
        If mFlashT >= 0 Then
            mFlashT = mFlashT + AQ_TICK_MS
            k = 1 - mFlashT / AQ_FLASH_MS
            If k <= 0 Then k = 0 : mFlashT = -1
            k = k * k                                   ' ease-out
            If Not Ring Is Nothing Then Ring.BlendDisableLighting = AQ_RING_IDLE + (AQ_RING_PEAK - AQ_RING_IDLE) * k
            If Not Glow Is Nothing Then Glow.Intensity = AQ_GLOW_IDLE + (AQ_GLOW_PEAK - AQ_GLOW_IDLE) * k
        End If
        If State = "Attract" Then
            mAttractT = mAttractT + AQ_TICK_MS
            lvl = (mAttractT \ AQ_ATTRACT_MS) Mod 4
            If lvl <> Level Then ShowLevel lvl
        End If
        If mAlarmT > 0 Then
            mAlarmT = mAlarmT - AQ_TICK_MS
            If mAlarmT <= 0 Then
                mAlarmT = 0 : PaintLevel Level              ' blinking over: steady again
            ElseIf ((mAlarmT \ AQ_ALARM_TOGGLE_MS) Mod 2) = 0 Then
                PaintLevel Level
            Else
                PaintLevel AQ_OFF
            End If
        End If
        RunTimer
    End Sub

    ' ---- display (drawn from the state) ---------------------------------------
    Public Sub Flash()
        If Level = AQ_OFF Then Exit Sub         ' an unlit (deadfront) ring stays dark
        mFlashT = 0
        RunTimer
    End Sub

    ' ring colour + only the matching word (product behaviour)
    Private Sub ShowLevel(lvl)
        Level = lvl
        PaintLevel lvl
    End Sub

    ' draw ring + word for lvl WITHOUT changing the bumper's reading (used by the alarm blink)
    Private Sub PaintLevel(lvl)
        Dim i
        For i = 0 To 3
            If Not Words(i) Is Nothing Then Words(i).Visible = (i = lvl)
        Next
        PaintRing lvl
    End Sub

    Public Sub SetRing(lvl)
        Level = lvl
        PaintRing lvl
    End Sub

    Private Sub PaintRing(lvl)
        If Not Ring Is Nothing Then
            If lvl = AQ_OFF Then
                Ring.Material = "AQ_RingOff" : Ring.BlendDisableLighting = 0
            Else
                Ring.Material = AqRingMaterial(lvl) : Ring.BlendDisableLighting = AQ_RING_IDLE
            End If
        End If
        If Not Glow Is Nothing Then
            If lvl = AQ_OFF Then
                Glow.State = 0
            Else
                Glow.Color = AqGlowColor(lvl) : Glow.ColorFull = AqGlowColor(lvl)
                Glow.Intensity = AQ_GLOW_IDLE : Glow.State = 1
            End If
        End If
    End Sub

    Public Sub SetWord(lvl, onOff)
        If lvl < 0 Or lvl > 3 Then Exit Sub
        If Not Words(lvl) Is Nothing Then Words(lvl).Visible = CBool(onOff)
    End Sub

    Public Sub AllWords(onOff)
        Dim i
        For i = 0 To 3
            SetWord i, onOff
        Next
    End Sub

    ' timer runs only while a flash or attract needs it
    Private Sub RunTimer()
        If Not Bumper Is Nothing Then Bumper.TimerEnabled = (mFlashT >= 0) Or (State = "Attract") Or (mAlarmT > 0)
    End Sub
End Class

' ============================================================================
'  SETUP + SHARED HELPERS
' ============================================================================
Dim gAQ(), gAqCount, gAqMissing

Sub AQ_Init()
    gAqCount = 0 : gAqMissing = ""
    AQ_DefineBumpers
    If gAqMissing <> "" Then
        MsgBox "AQI bumper objects not found on the table (check the names):" & vbCrLf & gAqMissing, vbExclamation, "AQI bumper setup"
    End If
End Sub

Sub AQ_Add(sfx)
    Dim b : Set b = New AqiBumper
    b.Index = gAqCount
    b.Setup sfx
    ReDim Preserve gAQ(gAqCount)
    Set gAQ(gAqCount) = b
    AQ_CreateHooks sfx, gAqCount
    gAqCount = gAqCount + 1
End Sub

' Write the two event Subs VPX needs for bumper AQBumper<sfx> -> slot idx
Sub AQ_CreateHooks(sfx, idx)
    Dim nm : nm = "AQBumper" & sfx
    ExecuteGlobal "Sub " & nm & "_Hit()" & vbNewLine & "    AQ(" & idx & ").Hit" & vbNewLine & "End Sub" & vbNewLine & _
                  "Sub " & nm & "_Timer()" & vbNewLine & "    AQ(" & idx & ").Tick" & vbNewLine & "End Sub"
End Sub

Function AQ(i)
    Set AQ = gAQ(i)
End Function

Sub AQ_SetLevelAll(lvl)
    Dim i
    For i = 0 To gAqCount - 1
        gAQ(i).SetLevel lvl
    Next
End Sub

' A table object by name, or Nothing. Required objects that are missing are reported.
Function AqFind(objName, required)
    Dim obj : Set obj = Nothing
    On Error Resume Next
    Set obj = Eval(objName)
    On Error GoTo 0
    If Not IsObject(obj) Then Set obj = Nothing
    If obj Is Nothing And required Then gAqMissing = gAqMissing & MissingLine(objName)
    Set AqFind = obj
End Function

' ---- hit sounds ----------------------------------------------------------------
' Every hit plays TWO sounds at once:
'   1. the mechanical slam - a real recorded bumper sample, a different one per
'      bumper (AQ_MECH_SOUNDS, by bumper index) so the three sound like a real table
'   2. the reading's tone, rising on a C-major chord:
'      Good C5, Fair E5, Concerning G5, Unhealthy C6 (aqm_tone_*)
' useexisting = 1 / restart = 1: a storm of hits restarts each sound instead of
' piling up copies (max one voice per bumper slam + one per tone).
Const AQ_MECH_VOL = 0.7          ' slam volume
Const AQ_TONE_VOL = 0.6          ' tone volume
Dim AQ_MECH_SOUNDS : AQ_MECH_SOUNDS = Array("fx_bumper1", "fx_bumper2", "fx_bumper3", "fx_bumper4")

Function AqToneSoundName(lvl)
    AqToneSoundName = Array("aqm_tone_good", "aqm_tone_fair", "aqm_tone_concerning", "aqm_tone_unhealthy")(lvl)
End Function

Sub AQ_PlayHitSound(lvl, bmp, idx)
    Dim pn : pn = 0
    If IsObject(bmp) Then
        If Not bmp Is Nothing Then pn = AqPan(bmp.X)
    End If
    '         name                                        loops volume       pan randompitch pitch useexisting restart
    PlaySound AQ_MECH_SOUNDS(idx Mod (UBound(AQ_MECH_SOUNDS) + 1)), 0, AQ_MECH_VOL, pn, 0, 0, 1, 1
    If lvl >= AQ_GOOD And lvl <= AQ_UNHEALTHY Then
        PlaySound AqToneSoundName(lvl), 0, AQ_TONE_VOL, pn, 0, 0, 1, 1
    End If
End Sub

' Stereo position from a table X coordinate (same curve as the table's Pan())
Function AqPan(x)
    Dim tmp : tmp = x * 2 / Table1.Width - 1
    If tmp > 0 Then AqPan = CSng(tmp ^ 10) Else AqPan = CSng(-((-tmp) ^ 10))
End Function

Function AqRingMaterial(lvl)
    AqRingMaterial = Array("AQ_RingGood", "AQ_RingFair", "AQ_RingConcerning", "AQ_RingUnhealthy")(lvl)
End Function

Function AqGlowColor(lvl)
    AqGlowColor = Array(RGB(44, 218, 8), RGB(244, 232, 97), RGB(242, 164, 88), RGB(255, 57, 56))(lvl)
End Function

' Hits needed to leave colour state lvl, for the current IAQ Monitor level
Function AqHitsNeeded(lvl)
    Dim row : row = 0
    If Not IsEmpty(gIAQMLevel) Then row = gIAQMLevel - 1
    AqHitsNeeded = AQ_LEVEL_HITS(row)(lvl)
End Function

Function AqAllUnhealthy()
    Dim i
    AqAllUnhealthy = (gAqCount > 0)
    For i = 0 To gAqCount - 1
        If gAQ(i).State <> "Unhealthy" Then AqAllUnhealthy = False
    Next
End Function

Function AqLevelName(lvl)
    If lvl = AQ_OFF Then AqLevelName = "Off" Else AqLevelName = Array("Good", "Fair", "Concerning", "Unhealthy")(lvl)
End Function

Sub AqLog(msg)
    If MERV_DEBUG Then Debug.Print "AQI: " & msg
End Sub


' ============================================================================
'  IAQ MONITOR LEVELS  (kckrIAQMonitor + ltIAQM001-005)
' ============================================================================
'
'  Five levels, one light each. Explicit phases:
'
'    Phase        Level light              Starts when                 Ends when
'    "building"   half on (IAQM_HALF_PCT)  level starts; bumpers Good  every bumper is Unhealthy -> "ready"
'    "ready"      blinking                 all bumpers Unhealthy       ball enters kckrIAQMonitor -> "holding"
'    "holding"    blinking                 kicker captured the ball    kick after IAQM_HOLD_MS -> light Lit,
'                                                                        next level "building" (or "celebrate")
'    "celebrate"  all five chase           level 5 completed           IAQM_CELEBRATE_MS -> all dark, level 1
'
'  Completed levels stay Lit. A ball in the kicker outside "ready" is kicked
'  back out after IAQM_EJECT_MS. Runs on kckrIAQMonitor's own timer.
'
'  SUSPENSE (same as the UV and Zoning kickers): every ball that enters the kicker
'  first just sits for IAQM_SUSPENSE_MS with nothing decided. Then the entry is
'  handled as above (level sound + hold, or 'not yet' + eject), so each sound's big
'  moment still lands on the kick.
' ----------------------------------------------------------------------------
Const IAQM_LEVELS       = 5
Const IAQM_COLOR        = "White"   ' palette colour for the five lights
Const IAQM_HALF_PCT     = 50        ' brightness of the current level's light
Const IAQM_HOLD_MS      = 1000      ' kicker holds the ball when completing a level
Const IAQM_EJECT_MS     = 300       ' kicker delay when the level isn't ready
Const IAQM_SUSPENSE_MS  = 1500      ' EXTRA hold on every entry, before anything happens (suspense)
' kckrIAQMonitor is a VUK: it kicks STRAIGHT UP (KickZ) into the small elbow (vuk75) onto the
' track at height 75. Tune IAQM_KICK_SPEED on the table:
'   ball falls back into the kicker -> raise it. Never below 45 (needed for the height); if the
'   ball arrives too hot, calm it on the track (friction / a gate) instead of lowering the speed.
Const IAQM_KICK_ANGLE       = 0       ' KickZ direction (irrelevant when straight up)
Const IAQM_KICK_SPEED       = 45      ' KickZ speed: 45 MINIMUM for the height we use (tune upward only)
Const IAQM_KICK_INCLINATION = 1.56    ' radians from horizontal: 1.56 ~ straight up (pi/2 = 1.5708)
Const IAQM_KICK_HEIGHTZ     = 0       ' KickZ start height offset
Const IAQM_TICK_MS      = 20
Const IAQM_CELEBRATE_MS = 3000
Const IAQM_CHASE_MS     = 100
' sounds - each starts as the ball is captured; its big moment lands at IAQM_HOLD_MS (the kick)
Const IAQM_SND_READY    = "aqm_iaqm_ready"     ' all bumpers Unhealthy: loaded and ready
Const IAQM_SND_LEVEL    = "aqm_iaqm_level_"    ' + 1..4: a gust of fresh air + wind chimes, growing per level
Const IAQM_SND_WIN      = "aqm_freshair_win"   ' level 5: the HUGE Fresh Air celebration
Const IAQM_SND_NOTYET   = "aqm_iaqm_notyet"    ' kicker shot before the bumpers are ready
Const IAQM_SOUND_VOL    = 0.9

Sub kckrIAQMonitor_Hit()
    MechSound MECH_SND_ENTER, kckrIAQMonitor
    IAQM_KickerEnter
End Sub

Sub kckrIAQMonitor_Timer()
    IAQM_Tick
End Sub

Dim gIAQMLights        ' ltIAQM001-005 (Nothing if missing)
Dim gIAQMLevel         ' 1..5
Dim gIAQMPhase         ' "building", "ready", "holding", "celebrate"
Dim gIAQMKickMs, gIAQMCelebT
Dim gIAQMSuspenseMs   ' ms of suspense left (ball held, entry not handled yet)

Sub IAQM_StartFeature()
    Dim w(4), i, missing, nm
    For i = 0 To IAQM_LEVELS - 1
        nm = "ltIAQM" & Right("00" & (i + 1), 3)
        Set w(i) = AqFind(nm, False)
        If w(i) Is Nothing Then missing = missing & MissingLine(nm)
    Next
    If AqFind("kckrIAQMonitor", False) Is Nothing Then missing = missing & MissingLine("kckrIAQMonitor")
    gIAQMLights = w
    MatchBlinkToMervIcons gIAQMLights
    If missing <> "" Then MsgBox "IAQ Monitor objects not found on the table:" & vbCrLf & missing, vbExclamation, "IAQ Monitor setup"
    gIAQMKickMs = 0
    kckrIAQMonitor.TimerInterval = IAQM_TICK_MS
    kckrIAQMonitor.TimerEnabled = False
    IAQM_NewGame
End Sub

' Level 1, all lights dark except the first at half
Sub IAQM_NewGame()
    gIAQMLevel = 1
    IAQM_EnterBuilding
End Sub

' ---- phase entries -------------------------------------------------------------
Sub IAQM_EnterBuilding()
    gIAQMPhase = "building"
    AQ_SetLevelAll AQ_GOOD                    ' every bumper back to Good, counters reset
    IAQM_Show
    IAQMLog "level " & gIAQMLevel & " - BUILDING (get every bumper to Unhealthy)"
End Sub

Sub IAQM_EnterReady()
    Dim i
    gIAQMPhase = "ready"
    ScoreEvent "AllUnhealthy"
    For i = 0 To gAqCount - 1 : gAQ(i).AlarmBlink AQ_ALARM_MS : Next     ' all three blink fast
    PlaySound IAQM_SND_READY, 0, IAQM_SOUND_VOL, 0, 0, 0, 1, 1           ' loaded and ready
    IAQM_Show
    IAQMLog "level " & gIAQMLevel & " - READY (all bumpers Unhealthy) - shoot the IAQ Monitor kicker"
End Sub

' ---- events --------------------------------------------------------------------
' Called by a bumper the moment it reaches Unhealthy
Sub IAQM_BumperUnhealthy()
    If gIAQMPhase = "building" And AqAllUnhealthy() Then IAQM_EnterReady
End Sub

' Ball arrives: hold it in suspense first (IAQM_KickerHit runs when the suspense ends)
Sub IAQM_KickerEnter()
    If gIAQMSuspenseMs > 0 Or gIAQMKickMs > 0 Then Exit Sub      ' already holding a ball
    gIAQMSuspenseMs = IAQM_SUSPENSE_MS
    IAQMLog "ball held for suspense (" & IAQM_SUSPENSE_MS & " ms)"
    kckrIAQMonitor.TimerEnabled = True
End Sub

Sub IAQM_KickerHit()
    If gIAQMPhase = "ready" Then
        gIAQMPhase = "holding"
        IAQMLog "level " & gIAQMLevel & " - ball captured"
        IAQM_ScheduleKick IAQM_HOLD_MS
        If gIAQMLevel >= IAQM_LEVELS Then                ' level 5 = the FRESH AIR WIN
            PlaySound IAQM_SND_WIN, 0, IAQM_SOUND_VOL, 0, 0, 0, 1, 1
        Else
            PlaySound IAQM_SND_LEVEL & gIAQMLevel, 0, IAQM_SOUND_VOL, 0, 0, 0, 1, 1
        End If
    Else
        IAQM_ScheduleKick IAQM_EJECT_MS       ' too early: give it back
        PlaySound IAQM_SND_NOTYET, 0, IAQM_SOUND_VOL, 0, 0, 0, 1, 1      ' sorry, not yet
    End If
End Sub

Sub IAQM_ScheduleKick(ms)
    gIAQMKickMs = ms
    kckrIAQMonitor.TimerEnabled = True
End Sub

' Level completed (ball kicked back out of the monitor)
Sub IAQM_CompleteLevel()
    IAQMLog "level " & gIAQMLevel & " COMPLETE"
    ScoreEventTimes "IAQMLevel", gIAQMLevel
    If gIAQMLevel < IAQM_LEVELS Then
        gIAQMLevel = gIAQMLevel + 1
        IAQM_EnterBuilding
    Else
        gIAQMPhase = "celebrate" : gIAQMCelebT = 0
        IAQMLog "all " & IAQM_LEVELS & " levels complete - CELEBRATE"
        ScoreEvent "IAQMComplete"
        FeatureWin "FreshAir"                    ' IAQ Monitor level 5 complete
    End If
End Sub

' ---- timer: kicker delays + celebration -----------------------------------------
Sub IAQM_Tick()
    If gIAQMSuspenseMs > 0 Then
        gIAQMSuspenseMs = gIAQMSuspenseMs - IAQM_TICK_MS
        If gIAQMSuspenseMs <= 0 Then gIAQMSuspenseMs = 0 : IAQM_KickerHit
    End If
    If gIAQMKickMs > 0 Then
        gIAQMKickMs = gIAQMKickMs - IAQM_TICK_MS
        If gIAQMKickMs <= 0 Then
            gIAQMKickMs = 0
            kckrIAQMonitor.KickZ IAQM_KICK_ANGLE, IAQM_KICK_SPEED, IAQM_KICK_INCLINATION, IAQM_KICK_HEIGHTZ
            MechSound MECH_SND_EJECT, kckrIAQMonitor
            If gIAQMPhase = "holding" Then IAQM_CompleteLevel
        End If
    End If
    If gIAQMPhase = "celebrate" Then
        gIAQMCelebT = gIAQMCelebT + IAQM_TICK_MS
        IAQM_Show
        If gIAQMCelebT >= IAQM_CELEBRATE_MS Then IAQM_NewGame
    End If
    If gIAQMKickMs = 0 And gIAQMSuspenseMs = 0 And gIAQMPhase <> "celebrate" Then kckrIAQMonitor.TimerEnabled = False
End Sub

' ---- display: drawn from level + phase -----------------------------------------
Sub IAQM_Show()
    Dim i, chase
    For i = 1 To IAQM_LEVELS
        If gIAQMPhase = "celebrate" Then
            chase = ((gIAQMCelebT \ IAQM_CHASE_MS) Mod IAQM_LEVELS) + 1
            If i = chase Then
                MervShow gIAQMLights(i - 1), "Lit", IAQM_COLOR
            Else
                MervShow gIAQMLights(i - 1), "Off", ""
            End If
        ElseIf i < gIAQMLevel Then
            MervShow gIAQMLights(i - 1), "Lit", IAQM_COLOR            ' completed
        ElseIf i = gIAQMLevel Then
            If gIAQMPhase = "building" Then
                IAQM_ShowHalf gIAQMLights(i - 1)                       ' current level
            Else
                MervShow gIAQMLights(i - 1), "Blinking", IAQM_COLOR    ' ready / holding
            End If
        Else
            MervShow gIAQMLights(i - 1), "Off", ""                     ' not reached
        End If
    Next
End Sub

Sub IAQM_ShowHalf(lt)
    If lt Is Nothing Then Exit Sub
    SetLightLook lt, IAQM_COLOR, "On", IAQM_HALF_PCT
End Sub

Function IAQM_Level()
    IAQM_Level = gIAQMLevel
End Function

Function IAQM_Phase()
    IAQM_Phase = gIAQMPhase
End Function

Sub IAQMLog(msg)
    If MERV_DEBUG Then Debug.Print "IAQM: " & msg
End Sub

' ---- cheat keys (TEST_MODE) -------------------------------------------------
'   X C V = hit bumper 1 / 2 / 3       L = every bumper Unhealthy
'   K = ball into kckrIAQMonitor        0 = restart IAQ Monitor at level 1
Function AQ_CheatKey(keycode)
    Dim i
    AQ_CheatKey = True
    Select Case keycode
        Case KEY_X : AQ_CheatBumper 0
        Case KEY_C : AQ_CheatBumper 1
        Case KEY_V : AQ_CheatBumper 2
        Case KEY_L
            TestLog "IAQM every bumper to Unhealthy"
            For i = 0 To gAqCount - 1
                gAQ(i).EnterLevel AQ_UNHEALTHY
            Next
            IAQM_BumperUnhealthy
        Case KEY_K : TestLog "IAQM ball into kckrIAQMonitor" : IAQM_KickerEnter
        Case KEY_0 : TestLog "IAQM restart at level 1"       : IAQM_NewGame
        Case Else  : AQ_CheatKey = False
    End Select
End Function

Sub AQ_CheatBumper(i)
    If i < gAqCount Then
        gAQ(i).Hit
    Else
        TestLog "AQI no bumper " & (i + 1) & " on this table"
    End If
End Sub

Sub AQ_Status()
    Dim i, b
    For i = 0 To gAqCount - 1
        b = b & "  " & gAQ(i).Name & "=" & gAQ(i).State & "(" & gAQ(i).Hits & ")"
    Next
    TestLog "IAQM status: level " & gIAQMLevel & ", phase " & gIAQMPhase & " |" & b
End Sub


'##############################################################################
'#  END AQI BUMPER FEATURE
'##############################################################################



'##############################################################################
'#  SKILL SHOT / LANE CHANGE FEATURE
'##############################################################################
'
'  Three top lanes (SS_LANES): swSkillShot1-3 (switches) and ltSkillShot1-3 (lights),
'  lane 1 = leftmost. One phase at a time:
'
'    "skillshot"  Waiting for the skill shot. Starts at table start and every
'                 time a new ball is served after a drain. One random UNLIT lane
'                 blinks; lanes already lit stay lit. Flippers rotate the whole
'                 pattern. The first lane hit ends this phase:
'                   blinking lane -> SKILL SHOT!   any other lane -> missed.
'                 That lane lights solid  -> "lanes"  (or "award" if all lanes lit)
'    "lanes"      Complete the lanes. Each hit lights its lane solid. Flippers
'                 rotate the pattern. All lanes lit -> "award"
'    "award"      All lanes blink for SS_AWARD_MS, then all go dark -> "lanes".
'                 Hits and flipper taps are ignored meanwhile.
'
'  Lights use the shared display modes (Off / Lit / Blinking) in SS_COLOR.
'##############################################################################

' ---- configuration -----------------------------------------------------------
Const SS_LANES    = 3
Const SS_COLOR    = "White"     ' any palette colour from MervDefineColors
Const SS_AWARD_MS = 1500        ' how long all lanes blink after completing them

' ---- switch hooks ------------------------------------------------------------
Sub swSkillShot1_Hit()
    SkillShotLaneHit 0
End Sub
Sub swSkillShot2_Hit()
    SkillShotLaneHit 1
End Sub
Sub swSkillShot3_Hit()
    SkillShotLaneHit 2
End Sub

' swSkillShot1's own timer ends the award (no extra timer object needed)
Sub swSkillShot1_Timer()
    swSkillShot1.TimerEnabled = False
    If gSSPhase = "award" Then SkillShotClearLanes : gSSPhase = "lanes" : SkillShotShow : MusicUpdate
End Sub

' ---- state -------------------------------------------------------------------
Dim gSSPhase         ' "skillshot", "lanes" or "award"  (Empty = not started)
Dim gSSLit(2)        ' True = lane lit solid
Dim gSSPos           ' lane of the blinking light during "skillshot"
Dim gSSLights        ' lane lights, index 0..3 (Nothing if missing)

Sub SkillShotInit()
    Dim w(2), i, missing
    Randomize
    For i = 0 To SS_LANES - 1
        Set w(i) = MervFindLight("ltSkillShot" & (i + 1))
        If w(i) Is Nothing Then missing = missing & MissingLine("ltSkillShot" & (i + 1))
    Next
    gSSLights = w
    SkillShotMatchBlink
    If missing <> "" Then MsgBox "Skill shot lights not found on the table:" & vbCrLf & missing, vbExclamation, "Skill shot setup"
End Sub

' Table start: all lanes dark, then wait for a skill shot
Sub SkillShotStartGame()
    SkillShotClearLanes
    SkillShotEnterSkillShot
End Sub

' New ball after a drain: lit lanes are kept, wait for a skill shot
Sub SkillShotNewBall()
    If IsEmpty(gSSPhase) Then Exit Sub
    If gSSPhase = "award" Then SkillShotClearLanes      ' drained mid-award: finish it
    swSkillShot1.TimerEnabled = False
    SkillShotEnterSkillShot
End Sub

' ---- phase: skillshot ----------------------------------------------------------
Sub SkillShotEnterSkillShot()
    Dim i, unlit(), n
    n = -1
    ReDim unlit(SS_LANES - 1)
    For i = 0 To SS_LANES - 1
        If Not gSSLit(i) Then n = n + 1 : unlit(n) = i
    Next
    If n < 0 Then                       ' can't normally happen: all lit triggers the award
        gSSPhase = "lanes" : MusicUpdate
        SkillLog "new ball - all lanes already lit, no skill shot"
    Else
        gSSPos = unlit(Int(Rnd * (n + 1)))
        gSSPhase = "skillshot" : MusicUpdate
        SkillLog "SKILLSHOT phase - lane " & (gSSPos + 1) & " blinking"
    End If
    SkillShotShow
End Sub

' ---- events --------------------------------------------------------------------
Sub SkillShotLaneHit(lane)
    Dim wasLit, isSkill
    BallSaveLaneHit                  ' the first top lane of a ball starts the ball save
    ScoreEvent "TopLane"
    SkillLog "switch swSkillShot" & (lane + 1) & " hit (phase: " & gSSPhase & ")"
    wasLit = gSSLit(lane)
    isSkill = (gSSPhase = "skillshot" And lane = gSSPos)
    Select Case gSSPhase
        Case "skillshot"
            If isSkill Then
                SkillLog "SKILL SHOT! lane " & (lane + 1)
                ScoreEvent "SkillShot"
            Else
                SkillLog "skill shot missed - target was lane " & (gSSPos + 1)
            End If
            SkillShotLightLane lane          ' -> "lanes" or "award"
        Case "lanes"
            SkillShotLightLane lane
        Case "award"
            wasLit = True                    ' ignored while the award plays (sounds like a lit lane)
        Case Else
            SkillLog "not started - see the 'Table setup' pop-up"
            Exit Sub
    End Select
    SkillShotSound lane, wasLit, isSkill
End Sub

' ---- sounds (C major, same key as the bumpers) -------------------------------------
'   just completed all lanes   aqm_lanes_complete  (+ aqm_skillshot if it was the skill shot)
'   skill shot                 aqm_skillshot
'   dark lane now lit          aqm_lane_new_1/2/3  (pitch climbs with lanes lit: C6, E6, G6)
'   lane already lit           aqm_lane_lit        (soft, nothing new)
Const SS_SOUND_VOL = 0.8
Sub SkillShotSound(lane, wasLit, isSkill)
    Dim pn, sw, n
    pn = 0
    Set sw = AqFind("swSkillShot" & (lane + 1), False)
    If Not sw Is Nothing Then pn = AqPan(sw.X)
    If gSSPhase = "award" And Not wasLit Then
        SSPlay "aqm_lanes_complete", 0
        If isSkill Then SSPlay "aqm_skillshot", pn
    ElseIf isSkill Then
        SSPlay "aqm_skillshot", pn
    ElseIf Not wasLit Then
        n = SkillShotLitCount() : If n < 1 Then n = 1
        If n > 3 Then n = 3
        SSPlay "aqm_lane_new_" & n, pn
    Else
        SSPlay "aqm_lane_lit", pn
    End If
End Sub

Sub SSPlay(snd, pn)
    '         name loops volume        pan randompitch pitch useexisting restart
    PlaySound snd, 0,    SS_SOUND_VOL, pn, 0,          0,    1,          1
End Sub

Function SkillShotLitCount()
    Dim i, c : c = 0
    For i = 0 To SS_LANES - 1
        If gSSLit(i) Then c = c + 1
    Next
    SkillShotLitCount = c
End Function

' Flipper tap: dir = -1 (left) or +1 (right)
Sub SkillShotRotate(dir)
    If gSSPhase <> "skillshot" And gSSPhase <> "lanes" Then Exit Sub
    Dim old(3), i
    For i = 0 To SS_LANES - 1 : old(i) = gSSLit(i) : Next
    For i = 0 To SS_LANES - 1
        gSSLit((i + dir + SS_LANES) Mod SS_LANES) = old(i)
    Next
    gSSPos = (gSSPos + dir + SS_LANES) Mod SS_LANES
    SkillShotShow
End Sub

' ---- phase changes -------------------------------------------------------------
' Light a lane solid, then move to "lanes" or start the award
Sub SkillShotLightLane(lane)
    gSSLit(lane) = True
    If SkillShotAllLit() Then
        gSSPhase = "award" : MusicUpdate
        ScoreEvent "TopLanesComplete"
        SkillLog "all " & SS_LANES & " lanes lit! (AWARD phase)"
        swSkillShot1.TimerInterval = SS_AWARD_MS
        swSkillShot1.TimerEnabled = True
        ZoningLanesComplete                       ' lights the next Zoning lock
    Else
        gSSPhase = "lanes" : MusicUpdate
    End If
    SkillShotShow
End Sub

Function SkillShotAllLit()
    Dim i
    SkillShotAllLit = True
    For i = 0 To SS_LANES - 1
        If Not gSSLit(i) Then SkillShotAllLit = False
    Next
End Function

Sub SkillShotClearLanes()
    Dim i
    For i = 0 To SS_LANES - 1 : gSSLit(i) = False : Next
End Sub

' ---- display: draw the lanes from the phase + lit pattern ----------------------
Sub SkillShotShow()
    Dim i
    For i = 0 To SS_LANES - 1
        Select Case True
            Case gSSPhase = "award"                      : MervShow gSSLights(i), "Blinking", SS_COLOR
            Case gSSPhase = "skillshot" And i = gSSPos   : MervShow gSSLights(i), "Blinking", SS_COLOR
            Case gSSLit(i)                               : MervShow gSSLights(i), "Lit",      SS_COLOR
            Case Else                                    : MervShow gSSLights(i), "Off",      SS_COLOR
        End Select
    Next
End Sub

' Blink at the same speed/pattern as the MERV icons
Sub SkillShotMatchBlink()
    MatchBlinkToMervIcons gSSLights
End Sub

Function SkillShotPhase()
    SkillShotPhase = gSSPhase
End Function

' ---- cheat keys (TEST_MODE) -------------------------------------------------
'   A S D = lane 1 / 2 / 3    B = new ball served
Function SkillShotCheatKey(keycode)
    SkillShotCheatKey = True
    Select Case keycode
        Case KEY_A : SkillShotLaneHit 0
        Case KEY_S : SkillShotLaneHit 1
        Case KEY_D : SkillShotLaneHit 2
        Case KEY_B : TestLog "SKILL new ball served" : SkillShotNewBall
        Case Else  : SkillShotCheatKey = False
    End Select
End Function

Sub SkillShotStatus()
    Dim i, p
    For i = 0 To SS_LANES - 1
        If gSSPhase = "skillshot" And i = gSSPos Then
            p = p & "*"
        ElseIf gSSLit(i) Then
            p = p & "O"
        Else
            p = p & "."
        End If
    Next
    TestLog "SKILL status: phase " & gSSPhase & ", lanes [" & p & "]  (* blinking, O lit, . dark)"
End Sub

Sub SkillLog(msg)
    If MERV_DEBUG Then Debug.Print "SKILL: " & msg
End Sub

'##############################################################################
'#  END SKILL SHOT FEATURE
'##############################################################################



'##############################################################################
'#  HEAT / COOL MODE  (thermostat)
'##############################################################################
'
'  An explicit state machine:
'
'    "idle"       Loop collection. Each ball through trgLoop (a full ramp shot)
'                 counts one loop. ltLoop1-3 show progress: the next loop to
'                 make blinks, loops already made stay lit. Third loop ->
'                 "running" (or "waiting" if Heat Blast is running).
'    "waiting"    Three loops made while Heat Blast owns the targets. Starts
'                 the moment Heat Blast ends.
'    "running"    A random start temperature (60-85, never 72). Targets
'                 dtHotCold1-6 / lights ltHotCold1-6 come in pairs, one red
'                 (heat up) and one blue (cool down) per pair, shuffled:
'                   targets 1+2 = 3 degrees, 3+4 = 2 degrees, 5+6 = 1 degree.
'                 Lights pulse slowly; a hit target flashes rapidly.
'                   reach exactly 72        -> "celebrate"
'                   time runs out           -> "idle" (closeness bonus)
'    "celebrate"  Light chase for HC_CELEBRATE_MS -> "idle".
'
'  Loops made during waiting / running / celebrate don't count. Back in
'  "idle" the loop count restarts at 0. Loop progress is kept between balls.
'  Uses the shared light toolkit (palette, SetLightLook, MervShow).
'  Everything runs on trgLoop's own timer - no extra timer object.
'##############################################################################

' ---- configuration -----------------------------------------------------------
Const HC_LOOPS_NEEDED = 3         ' ramp loops to start the mode (one ltLoop light each)
Const HC_LOOP_COLOR   = "HeatRed" ' loop lights (palette colour)
Const HC_GOAL         = 72        ' HEAT/COOL mode: exactly 72 F ...
Const HC_START_MIN    = 60        ' ... from a random start temperature in this range
Const HC_START_MAX    = 85
Const HUM_GOAL        = 45        ' HUMIDITY mode: exactly 45 % RH ...
Const HUM_START_MIN   = 25        ' ... from a random start humidity in this range
Const HUM_START_MAX   = 65
Const HC_TIME_MS      = 30000     ' mode length
Const HC_TICK_MS      = 20        ' animation timer interval
Const HC_PULSE_MS     = 1200      ' one slow pulse (bright -> dim -> bright)
Const HC_PULSE_MIN    = 25        ' pulse brightness range (%)
Const HC_PULSE_MAX    = 100
Const HC_FLASH_TOGGLE = 60        ' rapid flash: on/off every N ms ...
Const HC_FLASH_COUNT  = 8         ' ... for this many toggles (4 flashes)
Const HC_CELEBRATE_MS = 3000      ' win celebration length
Const HC_CHASE_MS     = 120       ' celebration step speed
Const HC_LOG_EVERY_MS = 5000      ' "time left" debugger message interval
Const HC_CLOSE_RANGE  = 10        ' time up within this many degrees of 72 scores a closeness bonus

Dim HC_STEP : HC_STEP = Array(3, 3, 2, 2, 1, 1)   ' degrees per hit, target 1..6

Sub HotColdDefineColors()
    MervColor_Add "HeatRed",  255, 40, 30      ' Heat/Cool: heat up
    MervColor_Add "CoolBlue", 30, 90, 255      ' Heat/Cool: cool down
    MervColor_Add "MistBlue", 60, 200, 255     ' Humidity: add moisture
    MervColor_Add "DryTan",   230, 150, 60     ' Humidity: dry it out
End Sub

' ---- which mode the three loops start --------------------------------------------
'   The spinner (spHeatCool) picks: Thermostat -> "HeatCool" (goal 72 F, win light Hot/Cold),
'   Humidifier -> "Humidity" (goal 45 % RH, win light Humidification). Once ONE of them is
'   won, the selector locks onto the other (HeatCoolSelectorSet). Both won: free choice again.
Dim gHCMode            ' "HeatCool" or "Humidity" - the mode running (or about to)
Dim gHCGoal            ' 72 or 45
Dim gHCUpColor, gHCDownColor   ' target colours: raise the value / lower it

Function HotColdNextMode()
    HeatCoolSelectorRefresh                        ' applies the lock if one mode is already won
    If HeatCoolSelection() = "Humidifier" Then HotColdNextMode = "Humidity" Else HotColdNextMode = "HeatCool"
End Function

Sub HotColdApplyMode(mode)
    gHCMode = mode
    If mode = "Humidity" Then
        gHCGoal = HUM_GOAL : gHCUpColor = "MistBlue" : gHCDownColor = "DryTan"
    Else
        gHCGoal = HC_GOAL : gHCUpColor = "HeatRed" : gHCDownColor = "CoolBlue"
    End If
End Sub

Function HotColdWinKey()                           ' the feature win light for the running mode
    If gHCMode = "Humidity" Then HotColdWinKey = "Humidification" Else HotColdWinKey = "HotCold"
End Function

' ---- sounds: HEAT/COOL = fire & cold air (aqm_hc_*), HUMIDITY = water & mist (aqm_hum_*) ----
'   <prefix>loop_1..3   a ramp loop (themed to the mode the spinner is on)
'   <prefix>start       the mode starts         aqm_hc_heat / aqm_hc_cool    Heat/Cool targets
'   <prefix>win         exactly on the goal     aqm_hum_up  / aqm_hum_down   Humidity targets
'   <prefix>loss        time's up
Const HC_SOUND_VOL = 0.9
Function HCSoundPrefix(mode)
    If mode = "Humidity" Then HCSoundPrefix = "aqm_hum_" Else HCSoundPrefix = "aqm_hc_"
End Function
Sub HCSound(snd)
    PlaySound snd, 0, HC_SOUND_VOL, 0, 0, 0, 1, 1
End Sub

' ---- switch hooks ------------------------------------------------------------
' The six targets are hit targets, but on the table they keep their old
' drop-target names dtHotCold1-6. Their _Hit Subs are written at start-up by
' HotColdCreateHooks; each one calls HotColdTargetSwitch, which feeds both
' Heat/Cool and Heat Blast.
Const HC_TARGET_PREFIX = "dtHotCold"

Sub HotColdCreateHooks()
    Dim i
    For i = 1 To 6
        ExecuteGlobal "Sub " & HC_TARGET_PREFIX & i & "_Hit()" & vbNewLine & _
                      "    HotColdTargetSwitch " & (i - 1) & vbNewLine & "End Sub"
    Next
End Sub

' One target hit (i = 0-5): every mode that uses the targets gets it
Sub HotColdTargetSwitch(i)
    MechSound MECH_SND_DOINK, AqFind(HC_TARGET_PREFIX & (i + 1), False)   ' every target hit
    HTF_Flash i                    ' regular play only: red flash + fade (HIT TARGET FLASH)
    HotColdTargetHit i
    HeatBlastTargetHit i
End Sub

' trgLoop sits on the falling side of the ramp: every hit is a completed loop
Sub trgLoop_Hit()
    ScoreEvent "RampLoop"
    HotColdLoopHit
End Sub

Sub trgLoop_Timer()
    HotColdTick
End Sub

' ---- state -------------------------------------------------------------------
Dim gHCLights          ' ltHotCold1-6 (Nothing if missing)
Dim gHCLoopLights      ' ltLoop1-3    (Nothing if missing)
Dim gHCLoops           ' loops made so far (0 .. HC_LOOPS_NEEDED)
Dim gHCColor(5)        ' "HeatRed" / "CoolBlue" per target
Dim gHCDelta(5)        ' signed degrees per hit
Dim gHCFlash(5)        ' ms of rapid flash left per target
Dim gHCPhase           ' "idle", "waiting", "running", "celebrate"
Dim gHCTemp, gHCTimeLeft, gHCPulseT, gHCCelebT, gHCNextLog

Sub HotColdInit()
    Dim w(5), lp(), i, missing
    HotColdDefineColors
    For i = 0 To 5
        Set w(i) = MervFindLight("ltHotCold" & (i + 1))
        If w(i) Is Nothing Then missing = missing & MissingLine("ltHotCold" & (i + 1))
    Next
    gHCLights = w
    ReDim lp(HC_LOOPS_NEEDED - 1)
    For i = 0 To HC_LOOPS_NEEDED - 1
        Set lp(i) = MervFindLight("ltLoop" & (i + 1))
        If lp(i) Is Nothing Then missing = missing & MissingLine("ltLoop" & (i + 1))
    Next
    gHCLoopLights = lp
    MatchBlinkToMervIcons gHCLoopLights
    For i = 1 To 6
        If AqFind(HC_TARGET_PREFIX & i, False) Is Nothing Then missing = missing & MissingLine(HC_TARGET_PREFIX & i)
    Next
    If AqFind("trgLoop", False) Is Nothing Then missing = missing & MissingLine("trgLoop")
    HotColdCreateHooks
    If missing <> "" Then MsgBox "Heat/Cool objects not found on the table:" & vbCrLf & missing, vbExclamation, "Heat/Cool setup"
    trgLoop.TimerInterval = HC_TICK_MS
    trgLoop.TimerEnabled = False
    MervShowList gHCLights, "Off", ""
    HotColdEnterIdle
End Sub

' ---- phase changes -------------------------------------------------------------
Sub HotColdEnterIdle()
    gHCPhase = "idle" : MusicUpdate
    gHCLoops = 0
    trgLoop.TimerEnabled = False
    HotColdShowLoops
End Sub

' ---- events --------------------------------------------------------------------
Sub HotColdLoopHit()
    If gHCPhase <> "idle" Then
        HCLog "loop made - not counted, phase is " & gHCPhase
        Exit Sub
    End If
    gHCLoops = gHCLoops + 1
    HCLog "loop " & gHCLoops & " of " & HC_LOOPS_NEEDED & " (toward " & HotColdNextMode() & ")"
    If gHCLoops < HC_LOOPS_NEEDED Or HeatBlastBusy() Then
        HCSound HCSoundPrefix(HotColdNextMode()) & "loop_" & MinOf(gHCLoops, 3)
    End If
    If gHCLoops >= HC_LOOPS_NEEDED Then
        If HeatBlastBusy() Then
            gHCPhase = "waiting" : MusicUpdate
            HCLog "three loops - the mode waits for Heat Blast to finish"
            HotColdShowLoops
        Else
            HotColdStart
        End If
    Else
        HotColdShowLoops
    End If
End Sub

' Called from HeatBlastReset: a waiting Heat/Cool starts now
Sub HotColdHeatBlastEnded()
    If gHCPhase = "waiting" Then HotColdStart
End Sub

' ---- the mode ------------------------------------------------------------------
Sub HotColdStart()
    Dim p, redFirst, lo, hi
    HotColdApplyMode HotColdNextMode()            ' Heat/Cool or Humidity, from the spinner
    If gHCMode = "Humidity" Then lo = HUM_START_MIN : hi = HUM_START_MAX Else lo = HC_START_MIN : hi = HC_START_MAX
    gHCTemp = gHCGoal
    Do While gHCTemp = gHCGoal
        gHCTemp = lo + Int(Rnd * (hi - lo + 1))
    Loop
    For p = 0 To 4 Step 2                         ' each pair: one 'up', one 'down'
        redFirst = (Rnd < 0.5)
        If redFirst Then
            gHCColor(p) = gHCUpColor : gHCColor(p + 1) = gHCDownColor
        Else
            gHCColor(p) = gHCDownColor : gHCColor(p + 1) = gHCUpColor
        End If
    Next
    For p = 0 To 5
        If gHCColor(p) = gHCUpColor Then gHCDelta(p) = HC_STEP(p) Else gHCDelta(p) = -HC_STEP(p)
        gHCFlash(p) = 0
        MervShow gHCLights(p), "Lit", gHCColor(p)
    Next
    gHCTimeLeft = HC_TIME_MS : gHCPulseT = 0 : gHCNextLog = HC_TIME_MS - HC_LOG_EVERY_MS
    gHCPhase = "running" : MusicUpdate
    ScoreEvent "HeatCoolStart"
    HCSound HCSoundPrefix(gHCMode) & "start"
    HotColdShowLoops
    trgLoop.TimerEnabled = True
    HCLog UCase(gHCMode) & "! value " & gHCTemp & ", goal " & gHCGoal & ", " & (HC_TIME_MS \ 1000) & " s  [" & HotColdLayout() & "]"
End Sub

Sub HotColdTargetHit(i)
    If gHCPhase <> "running" Then Exit Sub
    gHCTemp = gHCTemp + gHCDelta(i)
    gHCFlash(i) = HC_FLASH_TOGGLE * HC_FLASH_COUNT
    ScoreEvent "HeatCoolTarget"
    If gHCMode = "Humidity" Then
        If gHCDelta(i) > 0 Then HCSound "aqm_hum_up" Else HCSound "aqm_hum_down"
    Else
        If gHCDelta(i) > 0 Then HCSound "aqm_hc_heat" Else HCSound "aqm_hc_cool"
    End If
    HCLog "target " & (i + 1) & " (" & HotColdSigned(gHCDelta(i)) & ") -> " & gHCTemp & " (goal " & gHCGoal & ")"
    If gHCTemp = gHCGoal Then HotColdWin
End Sub

Sub HotColdWin()
    HCLog "PERFECT " & gHCGoal & "! " & gHCMode & " complete with " & Round(gHCTimeLeft / 1000, 1) & " s left"
    gHCPhase = "celebrate" : gHCCelebT = 0 : MusicUpdate
    ScoreEvent "HeatCoolWin"
    ScoreEventTimes "HeatCoolSecondLeft", Int(gHCTimeLeft / 1000)
    HCSound HCSoundPrefix(gHCMode) & "win"
    FeatureWin HotColdWinKey()                     ' Hot/Cold or Humidification
    HeatCoolSelectorRefresh                        ' the won mode's light stays on; selector locks
End Sub

Sub HotColdTimeUp()
    Dim diff : diff = Abs(gHCTemp - gHCGoal)
    HCLog "time's up at " & gHCTemp & " (" & diff & " away)"
    HCSound HCSoundPrefix(gHCMode) & "loss"
    ScoreEventTimes "HeatCoolCloseDegree", HC_CLOSE_RANGE - diff   ' nothing if 10+ away
    HotColdStop
End Sub


' Mode over (win or time up): targets dark, loops start again from 0
Sub HotColdStop()
    MervShowList gHCLights, "Off", ""
    HotColdEnterIdle
    HeatBlastHeatCoolEnded         ' a waiting Heat Blast starts now
End Sub

' ---- display -------------------------------------------------------------------
' idle: loops made = Lit, next loop = Blinking, rest = Off.  Otherwise all Lit.
Sub HotColdShowLoops()
    Dim i
    For i = 0 To HC_LOOPS_NEEDED - 1
        If gHCPhase <> "idle" Or i < gHCLoops Then
            MervShow gHCLoopLights(i), "Lit", HC_LOOP_COLOR
        ElseIf i = gHCLoops Then
            MervShow gHCLoopLights(i), "Blinking", HC_LOOP_COLOR
        Else
            MervShow gHCLoopLights(i), "Off", HC_LOOP_COLOR
        End If
    Next
End Sub

' ---- timer: pulsing, flashing, countdown, celebration ---------------------------
Sub HotColdTick()
    Dim i, k, pct, onPhase
    Select Case gHCPhase
        Case "running"
            gHCTimeLeft = gHCTimeLeft - HC_TICK_MS
            gHCPulseT = (gHCPulseT + HC_TICK_MS) Mod HC_PULSE_MS
            k = (1 + Cos(2 * 3.14159265 * gHCPulseT / HC_PULSE_MS)) / 2   ' 1 -> 0 -> 1
            pct = HC_PULSE_MIN + (HC_PULSE_MAX - HC_PULSE_MIN) * k
            For i = 0 To 5
                If Not gHCLights(i) Is Nothing Then
                    If gHCFlash(i) > 0 Then
                        gHCFlash(i) = gHCFlash(i) - HC_TICK_MS
                        onPhase = ((gHCFlash(i) \ HC_FLASH_TOGGLE) Mod 2) = 0
                        If onPhase Then gHCLights(i).State = 1 Else gHCLights(i).State = 0
                        SetLightBrightness gHCLights(i), 100
                    Else
                        gHCLights(i).State = 1
                        SetLightBrightness gHCLights(i), pct
                    End If
                End If
            Next
            If gHCTimeLeft <= gHCNextLog And gHCTimeLeft > 0 Then
                HCLog Round(gHCTimeLeft / 1000) & " s left - temp " & gHCTemp & " (goal " & gHCGoal & ")"
                gHCNextLog = gHCNextLog - HC_LOG_EVERY_MS
            End If
            If gHCTimeLeft <= 0 Then HotColdTimeUp

        Case "celebrate"
            gHCCelebT = gHCCelebT + HC_TICK_MS
            onPhase = ((gHCCelebT \ HC_CHASE_MS) Mod 2) = 0
            For i = 0 To 5
                If ((i Mod 2) = 0) = onPhase Then
                    MervShow gHCLights(i), "Lit", gHCColor(i)
                Else
                    MervShow gHCLights(i), "Off", ""
                End If
            Next
            If gHCCelebT >= HC_CELEBRATE_MS Then HotColdStop

        Case Else
            trgLoop.TimerEnabled = False          ' nothing to animate
    End Select
End Sub

' ---- helpers -----------------------------------------------------------------
Function HotColdLayout()
    Dim i, s
    For i = 0 To 5
        If gHCDelta(i) > 0 Then s = s & (i + 1) & ":+" Else s = s & (i + 1) & ":-"
        s = s & HC_STEP(i) & " "
    Next
    HotColdLayout = Trim(s)
End Function

Function HotColdSigned(n)
    If n > 0 Then HotColdSigned = "+" & n Else HotColdSigned = CStr(n)
End Function

' ---- cheat keys (TEST_MODE) -------------------------------------------------
'   J = ball through trgLoop (one ramp loop)
'   W E R Y U I = hit dtHotCold1 .. dtHotCold6
Function HotColdCheatKey(keycode)
    HotColdCheatKey = True
    Select Case keycode
        Case KEY_J : TestLog "HEATCOOL ball through trgLoop" : HotColdLoopHit
        Case KEY_W : HotColdCheatTarget 0
        Case KEY_E : HotColdCheatTarget 1
        Case KEY_R : HotColdCheatTarget 2
        Case KEY_Y : HotColdCheatTarget 3
        Case KEY_U : HotColdCheatTarget 4
        Case KEY_I : HotColdCheatTarget 5
        Case Else  : HotColdCheatKey = False
    End Select
End Function

Sub HotColdCheatTarget(i)
    TestLog "target " & HC_TARGET_PREFIX & (i + 1) & " hit (Heat/Cool " & gHCPhase & ", Heat Blast " & gHBPhase & ")"
    HotColdTargetSwitch i
End Sub

Sub HotColdStatus()
    If gHCPhase = "running" Then
        TestLog "HEATCOOL status: running, temp " & gHCTemp & " (goal " & gHCGoal & "), " & Round(gHCTimeLeft / 1000) & " s left [" & HotColdLayout() & "]"
    Else
        TestLog "HEATCOOL status: " & gHCPhase & ", loops " & gHCLoops & " of " & HC_LOOPS_NEEDED
    End If
End Sub

Function HotColdActive()           ' True while the mode is waiting, running or celebrating
    HotColdActive = (gHCPhase <> "idle")
End Function

Sub HCLog(msg)
    If MERV_DEBUG Then Debug.Print "HEATCOOL: " & msg
End Sub

'##############################################################################
'#  END HEAT / COOL MODE
'##############################################################################



'##############################################################################
'#  HEAT BLAST MODE  (ltHeatBlast001-004 + the six Heat/Cool targets)
'##############################################################################
'
'  A collect-then-chase mode, run as an explicit state machine:
'
'    "collecting"  LeftOutLane lights ltHeatBlast001, LeftInlane 002,
'                  RightInlane 003, RightOutLane 004 (if already lit, nothing
'                  happens). An outlane can never light the LAST of the four
'                  (it would start the mode just as the ball drains), so the
'                  set is always completed by an inlane. The
'                  flippers shift the lit pattern left / right (wrapping, like
'                  the skill shot) so the inlanes can light new positions.
'                  All four lit -> "running"  (or "waiting" if Heat/Cool is on)
'    "waiting"     All four collected while Heat/Cool is running. Starts the
'                  moment Heat/Cool ends.
'    "running"     HB_TIME_MS countdown. One Heat/Cool target is active at a
'                  time: its ltHotCold light flashes red, the rest are off.
'                  Every HB_STEP_MS the active target moves to the next one
'                  (1 -> 2 -> ... -> 6 -> 1). The four Heat Blast lights blink,
'                  faster for the last HB_HURRY_MS.
'                    hit the active target -> "celebrate"  (WIN)
'                    time runs out         -> "collecting" (lights reset)
'                    ball lost (drain)     -> "collecting" (lights reset)
'    "celebrate"   Hit light and Heat Blast lights flash fast for HB_WIN_MS,
'                  then everything resets -> "collecting".
'
'  Collected lights are kept between balls. If the third ramp loop is made
'  while Heat Blast is running or celebrating, Heat/Cool waits until it ends.
'  Shares the Heat/Cool targets (HC_TARGET_PREFIX) and lights (gHCLights).
'  Runs on LeftInlane's own timer - no extra timer object.
'##############################################################################

' ---- configuration -----------------------------------------------------------
Const HB_LIGHTS          = 4
Const HB_LEFT_OUT_LIGHT  = 0           ' LeftOutLane  lights ltHeatBlast001 (0-based index)
Const HB_LEFT_LIGHT      = 1           ' LeftInlane   lights ltHeatBlast002
Const HB_RIGHT_LIGHT     = 2           ' RightInlane  lights ltHeatBlast003
Const HB_RIGHT_OUT_LIGHT = 3           ' RightOutLane lights ltHeatBlast004
Const HB_COLOR           = "HeatRed"   ' Heat Blast lights (palette colour)
Const HB_TARGET_COLOR    = "HeatRed"   ' the travelling ltHotCold light
Const HB_TIME_MS         = 30000       ' countdown to hit the travelling target
Const HB_STEP_MS         = 1500        ' how long each target stays active  <-- difficulty
Const HB_HURRY_MS        = 5000        ' last N ms: Heat Blast lights blink fast
Const HB_BLINK_MS        = 250         ' Heat Blast lights on/off every N ms during the countdown
Const HB_HURRY_BLINK_MS  = 80          ' ... and during the last HB_HURRY_MS
Const HB_TARGET_FLASH_MS = 100         ' active ltHotCold light on/off every N ms
Const HB_WIN_MS          = 2000        ' win celebration length
Const HB_WIN_FLASH_MS    = 50          ' celebration flash speed
Const HB_TICK_MS         = 20          ' timer interval
Const HB_LOG_EVERY_MS    = 5000        ' "time left" debugger message interval

' ---- switch hooks ------------------------------------------------------------
Sub LeftInlane_Hit()
    ScoreEvent "Inlane"
    HeatBlastLaneHit HB_LEFT_LIGHT, "LeftInlane", False
End Sub
Sub RightInlane_Hit()
    ScoreEvent "Inlane"
    HeatBlastLaneHit HB_RIGHT_LIGHT, "RightInlane", False
End Sub
Sub LeftOutLane_Hit()
    ScoreEvent "Outlane"
    GameOutlaneSound
    HeatBlastLaneHit HB_LEFT_OUT_LIGHT, "LeftOutLane", True
End Sub
Sub RightOutLane_Hit()
    ScoreEvent "Outlane"
    GameOutlaneSound
    HeatBlastLaneHit HB_RIGHT_OUT_LIGHT, "RightOutLane", True
End Sub
Sub LeftInlane_Timer()
    HeatBlastTick
End Sub
' Target hits arrive through HotColdTargetSwitch -> HeatBlastTargetHit.
' Flipper taps arrive from Table1_KeyDown -> HeatBlastRotate.
' Ball loss arrives from the game flow -> HB_EndOfBall (GAME FLOW section).

' ---- state -------------------------------------------------------------------
Dim gHBPhase          ' "collecting", "waiting", "running", "celebrate"  (Empty = not started)
Dim gHBLit(3)         ' True = Heat Blast light collected
Dim gHBLights         ' ltHeatBlast001-004 (Nothing if missing)
Dim gHBTarget         ' 0-5: the active Heat/Cool target while running
Dim gHBStepLeft       ' ms until the target moves
Dim gHBTimeLeft       ' ms left on the countdown
Dim gHBT              ' ms since the phase started (drives the flashing)
Dim gHBNextLog

Sub HeatBlastStartFeature()
    Dim w(3), i, nm, missing
    For i = 0 To HB_LIGHTS - 1
        nm = "ltHeatBlast" & Right("00" & (i + 1), 3)
        Set w(i) = MervFindLight(nm)
        If w(i) Is Nothing Then missing = missing & MissingLine(nm)
    Next
    gHBLights = w
    If AqFind("LeftInlane", False) Is Nothing Then missing = missing & MissingLine("LeftInlane")
    If AqFind("RightInlane", False) Is Nothing Then missing = missing & MissingLine("RightInlane")
    If AqFind("LeftOutLane", False) Is Nothing Then missing = missing & MissingLine("LeftOutLane")
    If AqFind("RightOutLane", False) Is Nothing Then missing = missing & MissingLine("RightOutLane")
    If missing <> "" Then MsgBox "Heat Blast objects not found on the table:" & vbCrLf & missing, vbExclamation, "Heat Blast setup"
    LeftInlane.TimerInterval = HB_TICK_MS
    LeftInlane.TimerEnabled = False
    HeatBlastNewGame
End Sub

Sub HeatBlastNewGame()
    HeatBlastClear
    HeatBlastEnter "collecting"
End Sub

' ---- phase changes -------------------------------------------------------------
Sub HeatBlastEnter(phase)
    gHBPhase = phase : MusicUpdate
    gHBT = 0
    Select Case phase
        Case "collecting"
            LeftInlane.TimerEnabled = False
        Case "waiting"
            HBLog "all four collected - Heat Blast waits for Heat/Cool to finish"
        Case "running"
            gHBTimeLeft = HB_TIME_MS
            gHBTarget = 0
            gHBStepLeft = HB_STEP_MS
            gHBNextLog = HB_TIME_MS - HB_LOG_EVERY_MS
            ScoreEvent "HeatBlastStart"
            HBSound HB_SND_START
            HBLog "HEAT BLAST! hit the flashing target - " & (HB_TIME_MS \ 1000) & " s, target moves every " & HB_STEP_MS & " ms"
            LeftInlane.TimerEnabled = True
        Case "celebrate"
            LeftInlane.TimerEnabled = True
    End Select
    HeatBlastShow
End Sub

' All four collected: start now, or wait for Heat/Cool
Sub HeatBlastTryStart()
    If HotColdActive() Then
        HeatBlastEnter "waiting"
    Else
        HeatBlastEnter "running"
    End If
End Sub

' Win, time up or ball lost: lights reset, back to collecting
Sub HeatBlastReset()
    HeatBlastClear
    If Not HotColdActive() Then MervShowList gHCLights, "Off", ""
    HeatBlastEnter "collecting"
    HotColdHeatBlastEnded          ' a waiting Heat/Cool starts now
End Sub

' ---- events --------------------------------------------------------------------
' isOutlane = True for LeftOutLane / RightOutLane: they may not light the last light
Sub HeatBlastLaneHit(i, laneName, isOutlane)
    If gHBPhase <> "collecting" Then Exit Sub
    If gHBLit(i) Then
        HBLog laneName & ": ltHeatBlast00" & (i + 1) & " already lit"
        If Not isOutlane Then HBSound HB_SND_ALREADY_LIT     ' a small pilot-flame flicker
        Exit Sub
    End If
    If isOutlane And HeatBlastLitCount() = HB_LIGHTS - 1 Then
        HBLog laneName & ": can't light the last light - finish with an inlane"
        Exit Sub
    End If
    gHBLit(i) = True
    ScoreEvent "HeatBlastLight"
    HBLog laneName & ": ltHeatBlast00" & (i + 1) & " lit  [" & HeatBlastPattern() & "]"
    HeatBlastShow
    If HeatBlastAllLit() Then
        HeatBlastTryStart                    ' "running" plays the HEAT BLAST start sound
        If gHBPhase = "waiting" Then HBSound HB_SND_LIGHT & "3"     ' waiting for Heat/Cool: biggest burner
    ElseIf Not isOutlane Then                ' outlanes play their sad phrase instead
        HBSound HB_SND_LIGHT & MinOf(HeatBlastLitCount(), 3)
    End If
End Sub

' ---- sounds (fire / furnace / jet) --------------------------------------------------
'   aqm_hb_light_1..3   a dark light lit on an inlane: igniter ticks + a burner 'whoomp',
'                       bigger with each light (1st, 2nd, 3rd)
'   aqm_hb_light_lit    inlane, light already on: small pilot-flame flicker (quiet)
'   aqm_hb_start        the chase starts: the furnace ignites, roars up, a turbine spools, BLAST
Const HB_SND_LIGHT       = "aqm_hb_light_"
Const HB_SND_ALREADY_LIT = "aqm_hb_light_lit"
Const HB_SND_START       = "aqm_hb_start"
Const HB_SND_MOVE        = "aqm_hb_move_"       ' + target 1..6: a tone per target (C D E G A C), a climbing scale
Const HB_SND_MOVE_HURRY  = "aqm_hb_hurry_"      ' + 1..6: same an octave up, brighter, in the last HB_HURRY_MS
Const HB_SND_FAIL        = "aqm_hb_fail"        ' time's up: sputters, winds down, fizzles out
Const HB_SND_WIN         = "aqm_hb_win"         ' moving target hit: three blasts + a huge final blast
Const HB_SOUND_VOL       = 0.85

Sub HBSound(snd)
    If Not GameInPlay() And TEST_MODE = False Then Exit Sub
    PlaySound snd, 0, HB_SOUND_VOL, 0, 0, 0, 1, 1
End Sub

' Panned to the light of the target it just moved to
Sub HeatBlastMoveSound()
    Dim snd, pn : pn = 0
    If gHBTimeLeft <= HB_HURRY_MS Then snd = HB_SND_MOVE_HURRY Else snd = HB_SND_MOVE
    snd = snd & (gHBTarget + 1)                    ' the note of the target it moved to
    If IsArray(gHCLights) Then
        If Not gHCLights(gHBTarget) Is Nothing Then pn = AqPan(gHCLights(gHBTarget).X)
    End If
    PlaySound snd, 0, HB_SOUND_VOL, pn, 0, 0, 1, 1
End Sub

Function MinOf(a, b)
    If a < b Then MinOf = a Else MinOf = b
End Function

' Flipper tap: dir = -1 (left) or +1 (right). Only while collecting.
Sub HeatBlastRotate(dir)
    If gHBPhase <> "collecting" Then Exit Sub
    Dim old(3), i
    For i = 0 To HB_LIGHTS - 1 : old(i) = gHBLit(i) : Next
    For i = 0 To HB_LIGHTS - 1
        gHBLit((i + dir + HB_LIGHTS) Mod HB_LIGHTS) = old(i)
    Next
    HeatBlastShow
End Sub

' A Heat/Cool target was hit (i = 0-5)
Sub HeatBlastTargetHit(i)
    If gHBPhase <> "running" Then Exit Sub
    If i = gHBTarget Then
        HBLog "TARGET " & (i + 1) & " HIT - Heat Blast won with " & Round(gHBTimeLeft / 1000, 1) & " s left"
        ScoreEvent "HeatBlastWin"
        ScoreEventTimes "HeatBlastSecondLeft", Int(gHBTimeLeft / 1000)
        HBSound HB_SND_WIN                         ' blasts!
        HeatBlastAward
        HeatBlastEnter "celebrate"
    Else
        HBLog "target " & (i + 1) & " hit - the active target is " & (gHBTarget + 1)
    End If
End Sub

' Called from Drain_Hit when the last ball in play drains
Sub HeatBlastBallLost()
    If gHBPhase = "running" Then
        HBLog "ball lost - Heat Blast over"
        HeatBlastReset
    End If
End Sub

' Called from HotColdStop: a waiting Heat Blast starts now
Sub HeatBlastHeatCoolEnded()
    If gHBPhase = "waiting" Then HeatBlastEnter "running"
End Sub

' Placeholder for scoring
Sub HeatBlastAward()
End Sub

' ---- timer: countdown, travelling target, flashing ------------------------------
Sub HeatBlastTick()
    gHBT = gHBT + HB_TICK_MS
    Select Case gHBPhase
        Case "running"
            gHBTimeLeft = gHBTimeLeft - HB_TICK_MS
            gHBStepLeft = gHBStepLeft - HB_TICK_MS
            If gHBStepLeft <= 0 Then
                gHBTarget = (gHBTarget + 1) Mod 6
                gHBStepLeft = HB_STEP_MS
                HeatBlastMoveSound                 ' a blip each time the target moves
            End If
            If gHBTimeLeft <= gHBNextLog And gHBTimeLeft > 0 Then
                HBLog Round(gHBTimeLeft / 1000) & " s left"
                gHBNextLog = gHBNextLog - HB_LOG_EVERY_MS
            End If
            If gHBTimeLeft <= 0 Then
                HBLog "time's up - Heat Blast missed"
                HBSound HB_SND_FAIL                ' the fire sputters out
                HeatBlastReset
            Else
                HeatBlastShow
            End If
        Case "celebrate"
            If gHBT >= HB_WIN_MS Then
                HeatBlastReset
            Else
                HeatBlastShow
            End If
        Case Else
            LeftInlane.TimerEnabled = False
    End Select
End Sub

' ---- display: draw every light from the phase ----------------------------------
Sub HeatBlastShow()
    Dim i, onB, onT
    Select Case gHBPhase
        Case "running", "celebrate"
            If gHBPhase = "celebrate" Then
                onB = HBOn(HB_WIN_FLASH_MS) : onT = onB
            ElseIf gHBTimeLeft <= HB_HURRY_MS Then
                onB = HBOn(HB_HURRY_BLINK_MS) : onT = HBOn(HB_TARGET_FLASH_MS)
            Else
                onB = HBOn(HB_BLINK_MS) : onT = HBOn(HB_TARGET_FLASH_MS)
            End If
            For i = 0 To HB_LIGHTS - 1
                HBShowOne gHBLights(i), onB, HB_COLOR
            Next
            For i = 0 To 5
                HBShowOne gHCLights(i), (i = gHBTarget And onT), HB_TARGET_COLOR
            Next
        Case Else                      ' collecting / waiting: collected = Lit, others Off
            For i = 0 To HB_LIGHTS - 1
                HBShowOne gHBLights(i), gHBLit(i), HB_COLOR
            Next
    End Select
End Sub

Function HBOn(periodMs)
    HBOn = ((gHBT \ periodMs) Mod 2) = 0
End Function

Sub HBShowOne(lt, isOn, colorName)
    If isOn Then MervShow lt, "Lit", colorName Else MervShow lt, "Off", colorName
End Sub

' ---- helpers -----------------------------------------------------------------
Sub HeatBlastClear()
    Dim i
    For i = 0 To HB_LIGHTS - 1 : gHBLit(i) = False : Next
End Sub

Function HeatBlastLitCount()
    Dim i, n : n = 0
    For i = 0 To HB_LIGHTS - 1
        If gHBLit(i) Then n = n + 1
    Next
    HeatBlastLitCount = n
End Function

Function HeatBlastAllLit()
    Dim i
    HeatBlastAllLit = True
    For i = 0 To HB_LIGHTS - 1
        If Not gHBLit(i) Then HeatBlastAllLit = False
    Next
End Function

Function HeatBlastBusy()           ' True while Heat Blast owns the Heat/Cool targets
    HeatBlastBusy = (gHBPhase = "running" Or gHBPhase = "celebrate")
End Function

Function HeatBlastPattern()
    Dim i, s
    For i = 0 To HB_LIGHTS - 1
        If gHBLit(i) Then s = s & "O" Else s = s & "."
    Next
    HeatBlastPattern = s
End Function

' ---- cheat keys (TEST_MODE) -------------------------------------------------
'   [ = LeftOutLane  2 = LeftInlane  3 = RightInlane  ] = RightOutLane
'   4 = collect all four (starts the mode)
'   6 = hit the active target (win)    8 = run the clock out now
'   (W E R Y U I also hit the six targets; flippers shift the lights)
Function HeatBlastCheatKey(keycode)
    Dim i
    HeatBlastCheatKey = True
    Select Case keycode
        Case KEY_LBRACKET : TestLog "HEATBLAST LeftOutLane"  : HeatBlastLaneHit HB_LEFT_OUT_LIGHT, "LeftOutLane", True
        Case KEY_2        : TestLog "HEATBLAST LeftInlane"   : HeatBlastLaneHit HB_LEFT_LIGHT, "LeftInlane", False
        Case KEY_3        : TestLog "HEATBLAST RightInlane"  : HeatBlastLaneHit HB_RIGHT_LIGHT, "RightInlane", False
        Case KEY_RBRACKET : TestLog "HEATBLAST RightOutLane" : HeatBlastLaneHit HB_RIGHT_OUT_LIGHT, "RightOutLane", True
        Case KEY_4
            TestLog "HEATBLAST collect all four"
            If gHBPhase = "collecting" Then
                For i = 0 To HB_LIGHTS - 1 : gHBLit(i) = True : Next
                HeatBlastShow
                HeatBlastTryStart
            Else
                TestLog "HEATBLAST ignored - phase is " & gHBPhase
            End If
        Case KEY_6
            If gHBPhase = "running" Then
                TestLog "HEATBLAST hit the active target " & (gHBTarget + 1)
                HotColdTargetSwitch gHBTarget
            Else
                TestLog "HEATBLAST ignored - phase is " & gHBPhase
            End If
        Case KEY_8
            If gHBPhase = "running" Then
                TestLog "HEATBLAST clock run out"
                gHBTimeLeft = HB_TICK_MS        ' the next tick times out
            Else
                TestLog "HEATBLAST ignored - phase is " & gHBPhase
            End If
        Case Else : HeatBlastCheatKey = False
    End Select
End Function

Sub HeatBlastStatus()
    If gHBPhase = "running" Then
        TestLog "HEATBLAST status: running, active target " & (gHBTarget + 1) & ", " & Round(gHBTimeLeft / 1000, 1) & " s left"
    Else
        TestLog "HEATBLAST status: " & gHBPhase & ", lights [" & HeatBlastPattern() & "]  (O lit, . dark)"
    End If
End Sub

Sub HBLog(msg)
    If MERV_DEBUG Then Debug.Print "HEATBLAST: " & msg
End Sub

'##############################################################################
'#  END HEAT BLAST MODE
'##############################################################################



'##############################################################################
'#  HEAT/COOL SELECTOR SPINNER  (spHeatCool + ltThermostat / ltHumidifier)
'##############################################################################
'
'  Every revolution of spHeatCool flips the selection between Thermostat and
'  Humidifier. A hard shot spins it many times, so where it stops feels like
'  a roulette wheel. Exactly one of the two lights is on at any time.
'
'    "Thermostat"  ltThermostat Lit (white), ltHumidifier Off
'    "Humidifier"  ltHumidifier Lit (white), ltThermostat Off
'
'  Uses the shared display modes: Lit = SEL_COLOR at 100 %, Off = black at
'  0 % like every other dark light on the table. A new game starts on Thermostat;
'  the selection is kept between balls. HeatCoolSelection() returns the
'  current choice for features or awards that need it later.
'##############################################################################

' ---- configuration -----------------------------------------------------------
Const SEL_COLOR = "White"     ' colour of the selected light (palette colour)

' ---- switch hooks ------------------------------------------------------------
Sub spHeatCool_Spin()
    HeatCoolSelectorSpin
End Sub

' ---- state -------------------------------------------------------------------
Dim gSelChoice        ' "Thermostat" or "Humidifier"  (Empty = not started)
Dim gSelThermostat, gSelHumidifier
Dim gSelSpins         ' revolutions counted (debugger info only)

Sub HeatCoolSelectorStartFeature()
    Dim missing
    Set gSelThermostat = MervFindLight("ltThermostat")
    Set gSelHumidifier = MervFindLight("ltHumidifier")
    If gSelThermostat Is Nothing Then missing = missing & MissingLine("ltThermostat")
    If gSelHumidifier Is Nothing Then missing = missing & MissingLine("ltHumidifier")
    If AqFind("spHeatCool", False) Is Nothing Then missing = missing & MissingLine("spHeatCool")
    If missing <> "" Then MsgBox "Heat/Cool selector objects not found on the table:" & vbCrLf & missing, vbExclamation, "Heat/Cool selector setup"
    HeatCoolSelectorNewGame
End Sub

Sub HeatCoolSelectorNewGame()
    gSelSpins = 0
    HeatCoolSelectorSet "Thermostat"
End Sub

' ---- events --------------------------------------------------------------------
Sub HeatCoolSelectorSpin()
    gSelSpins = gSelSpins + 1
    ScoreEvent "SelectorSpin"
    If gSelChoice = "Thermostat" Then
        HeatCoolSelectorSet "Humidifier"
    Else
        HeatCoolSelectorSet "Thermostat"
    End If
    SelSpinSound                     ' ding-dong: the note of the choice it just landed on
End Sub

' ---- spin sound: 'ding-dong' - one note per choice, so a spin goes ding-dong-ding...
'      and the last note tells the player where it landed
Const SEL_SND_THERMO = "aqm_spin_thermo"     ' G6
Const SEL_SND_HUMID  = "aqm_spin_humid"      ' E6
Const SEL_SOUND_VOL  = 0.8
Sub SelSpinSound()
    Dim snd, pn, sp : pn = 0
    If gSelChoice = "Thermostat" Then snd = SEL_SND_THERMO Else snd = SEL_SND_HUMID
    Set sp = AqFind("spHeatCool", False)
    If Not sp Is Nothing Then pn = AqPan(sp.X)
    PlaySound snd, 0, SEL_SOUND_VOL, pn, 0, 0, 1, 1
End Sub

' "" = free choice, otherwise the only mode left to play
Function SelLockedChoice()
    Dim hc, hum : hc = FeatureWon("HotCold") : hum = FeatureWon("Humidification")
    SelLockedChoice = ""
    If hc And Not hum Then SelLockedChoice = "Humidifier"
    If hum And Not hc Then SelLockedChoice = "Thermostat"
End Function

Sub HeatCoolSelectorRefresh()
    If Not IsEmpty(gSelChoice) Then HeatCoolSelectorSet gSelChoice
End Sub

Function HeatCoolSelection()
    HeatCoolSelection = gSelChoice
End Function

' ---- display -------------------------------------------------------------------
' Once ONE mode is won, the choice is locked to the other one and the won mode's light
' stays on; with both (or neither) won the spinner chooses freely.
Sub HeatCoolSelectorSet(choice)
    Dim lockTo, thermoOn, humidOn
    lockTo = SelLockedChoice()
    If lockTo <> "" Then choice = lockTo
    gSelChoice = choice
    thermoOn = (choice = "Thermostat") Or (lockTo <> "" And FeatureWon("HotCold"))
    humidOn = (choice = "Humidifier") Or (lockTo <> "" And FeatureWon("Humidification"))
    If thermoOn Then MervShow gSelThermostat, "Lit", SEL_COLOR Else MervShow gSelThermostat, "Off", SEL_COLOR
    If humidOn Then MervShow gSelHumidifier, "Lit", SEL_COLOR Else MervShow gSelHumidifier, "Off", SEL_COLOR
    SelLog "spin " & gSelSpins & " -> " & choice
End Sub

' ---- cheat keys (TEST_MODE) -------------------------------------------------
'   H = one revolution of spHeatCool
Function HeatCoolSelectorCheatKey(keycode)
    HeatCoolSelectorCheatKey = True
    Select Case keycode
        Case KEY_H : TestLog "SELECTOR one spin of spHeatCool" : HeatCoolSelectorSpin
        Case Else  : HeatCoolSelectorCheatKey = False
    End Select
End Function

Sub HeatCoolSelectorStatus()
    TestLog "SELECTOR status: " & gSelChoice & " (" & gSelSpins & " spins this game)"
End Sub

Sub SelLog(msg)
    If MERV_DEBUG Then Debug.Print "SELECTOR: " & msg
End Sub

'##############################################################################
'#  END HEAT/COOL SELECTOR SPINNER
'##############################################################################



'##############################################################################
'#  UV FEATURE  (kickUV + dtUV + ltUV + ltUV1-3)
'##############################################################################
'
'  Two paths lead to kickUV: a clear path, and a protected path blocked by the
'  drop target dtUV. UV is WON only by a kicker shot while Stage 3's target is
'  down. Three small state machines work together:
'
'  1. LADDER  (gUVStage 1..UV_STAGES, gUVLadder "up" / "down")
'
'     Stage  hits to keep dtUV down   kicker shot while "down"
'     1      1                        -> Stage 2 "up"
'     2      2 (pops up until 2nd)    -> Stage 3 "up"
'     3      3 (pops up until 3rd)    -> UV WON -> Stage 1 "up"
'
'     "up"    dtUV standing, counting hits (gUVHits). A hit short of the
'             count pops it back up after UV_POPUP_MS. Enough hits -> "down".
'     "down"  dtUV stays down; the next kicker shot advances (or wins).
'     NEW BALL: stage kept, target back up, hit count restarts.
'
'  2. KICKER  (gUVKicker "empty" -> "suspense" -> "holding" -> "empty"), on every kickUV entry:
'
'     ladder "down", Stage 3   -> WIN      (hold UV_SUSPENSE_MS + UV_WIN_HOLD_MS)
'     ladder "down", Stage 1-2 -> ADVANCE  (hold UV_SUSPENSE_MS + UV_EJECT_MS)
'     ladder "up"              -> MYSTERY DRAW takes a slot (hold UV_SUSPENSE_MS + UV_EJECT_MS)
'     SUSPENSE (gUVKicker "suspense"): for the first UV_SUSPENSE_MS the ball just sits and
'     ltUV blinks. Then the outcome above is decided, shown and heard (-> "holding").
'
'  3. MYSTERY DRAW  (a bag of UV_DRAW_BLOCK shots, exactly one winner)
'
'     Only kicker shots with the target UP take a slot. The winning slot picks
'     one outcome at random (weights UV_W_*), applied immediately:
'       "advance"  ladder up one stage, new target standing  (not on Stage 3)
'       "open"     dtUV drops by itself -> ladder "down"
'       "points"   ScoreEvent "UVMysteryPoints" (value in the score table)
'     ltUV1-3 flash fast for UV_FLASH_MS to show a mystery award.
'
'  LIGHTS  ltUV    blinks while the ladder is "down" (kicker ready), else off.
'          ltUV1-3 work like the MERV icons (see UV_CountLightMode): off when
'          not part of the stage, solid = hit made, blinking = next hit, dim = waiting.
'
'  Timers: kickUV's timer is the feature's tick (kicker hold + flash);
'          dtUV's timer pops the target back up.
'  Cheat keys (TEST_MODE):  ;  hit dtUV   '  ball into kickUV
'                           /  the next target-up kicker shot wins the draw
'##############################################################################

' ---- configuration -----------------------------------------------------------
Const UV_STAGES          = 3
Dim   UV_HITS : UV_HITS = Array(1, 2, 3)   ' hits to keep dtUV down, stage 1..3
Const UV_DRAW_BLOCK      = 5        ' one mystery winner in every block of N target-up shots
Const UV_W_ADVANCE       = 1        ' mystery outcome weights (relative odds)
Const UV_W_OPEN          = 1
Const UV_W_POINTS        = 1
Const UV_COLOR           = "UVViolet"
Const UV_POPUP_MS        = 150      ' a not-yet-counted hit pops dtUV back up after this
Const UV_EJECT_MS        = 300      ' kicker hold on an ordinary entry
Const UV_WIN_HOLD_MS     = 1000     ' kicker hold on a win
Const UV_SUSPENSE_MS     = 1500     ' EXTRA hold on every kickUV entry, to build suspense: the ball
                                    ' sits and ltUV blinks; only THEN is the outcome decided and shown
                                    ' (win / advance / mystery, with its sound) - so the sound's big
                                    ' moment still lands on the kick
Const UV_FLASH_MS        = 1200     ' ltUV1-3 fast flash after a mystery award
Const UV_FLASH_TOGGLE_MS = 60
Const UV_TICK_MS         = 20

' ---- UV TUBE GLOW (priUVGlow = the inner glowing core of the UV tube toy) ----------
'   Explicit phases:  "off" --kickUV fires a ball--> "striking" --> "on" --UV_GLOW_ON_MS--> "off"
'     "off"       priUVGlow invisible (a clear, empty glass tube)
'     "striking"  flickers like a real lamp striking: visible during the UV_GLOW_STRIKE windows
'     "on"        visible, steady, for UV_GLOW_ON_MS
'   A new kick while it's lit starts it again. The surface light ltUVGlass (the bulb's glow on
'   the glass / playfield) is coloured UV violet at startup and follows priUVGlow exactly,
'   flicker included. Runs on kickUV's timer.
Const UV_GLOW_ON_MS      = 2000     ' steady glow after the strike
Const UV_GLOW_STRIKE_MS  = 240      ' length of the strike flicker
' ltUVGlass colours (R, G, B): Color = the outer glow, ColorFull = the bright centre
Const UV_GLASS_R = 140, UV_GLASS_G = 50, UV_GLASS_B = 255          ' deep UV violet
Const UV_GLASS_FULL_R = 205, UV_GLASS_FULL_G = 160, UV_GLASS_FULL_B = 255   ' lavender-white core
Function UV_GlowStrikeVisible(t)    ' the flicker pattern: on 0-50, off 50-110, on 110-150, off 150-240
    UV_GlowStrikeVisible = (t < 50) Or (t >= 110 And t < 150)
End Function
' kickUV kicks STRAIGHT UP (KickZ) into the VUK wire elbow, which turns the ball
' onto the 2-wire ramp. Tune UV_KICK_SPEED on the table:
'   ball falls back down the tube -> raise it. Never below 45 (needed for the height); if the
'   ball arrives too hot, calm it on the track (friction / a gate) instead of lowering the speed.
Const UV_KICK_ANGLE       = 0       ' KickZ direction (irrelevant when straight up)
Const UV_KICK_SPEED       = 45      ' KickZ speed: 45 MINIMUM for the height we use (tune upward only)
Const UV_KICK_INCLINATION = 1.56    ' radians from horizontal: 1.56 ~ straight up (pi/2 = 1.5708)
Const UV_KICK_HEIGHTZ     = 0       ' KickZ start height offset

' kicker suspense
Dim gUVSuspenseMs     ' ms of suspense left (ball held, outcome not decided yet)
' UV tube glow
Dim gUVGlowPhase      ' "off", "striking", "on"
Dim gUVGlowT          ' ms into the current phase
Dim gUVGlow           ' priUVGlow primitive (Nothing if missing)
Dim gUVGlowLight      ' ltUVGlass surface light (Nothing if missing)

Sub UV_DefineColors()
    MervColor_Add "UVViolet", 140, 60, 255
End Sub

' ---- switch hooks ------------------------------------------------------------
Sub dtUV_Hit()
    UV_TargetHit
End Sub
Sub dtUV_Timer()
    UV_PopUpDone
End Sub
Sub kickUV_Hit()
    gUVHasBall = True
    MechSound MECH_SND_ENTER, kickUV
    UV_KickerHit
End Sub
Sub kickUV_Timer()
    UV_Tick
End Sub
' New ball: game flow -> UV_NewBall.   Player change: UV_Save / UV_Load.

' ---- state -------------------------------------------------------------------
' ladder
Dim gUVStage          ' 1..UV_STAGES
Dim gUVLadder         ' "up" (counting hits) or "down" (kicker ready)
Dim gUVHits           ' hits counted at this stage while "up"
' kicker
Dim gUVKicker         ' "empty", "suspense" or "holding"
Dim gUVKickMs         ' ms until the held ball is kicked out
Dim gUVHasBall        ' a real ball sits in kickUV
' mystery draw (table-wide, not per player)
Dim gUVBagPos         ' 0..UV_DRAW_BLOCK-1: slot the next target-up shot takes
Dim gUVBagWinner      ' winning slot in the current block
Dim gUVForceDraw      ' test: the next target-up shot is the winner
' display
Dim gUVFlashMs        ' ms of mystery flash left on ltUV1-3
' objects
Dim gUVLight, gUVCountLights, gUVTarget

Sub UV_StartFeature()
    Dim missing, cl(2), i
    UV_DefineColors
    Set gUVLight = MervFindLight("ltUV")
    If gUVLight Is Nothing Then missing = missing & MissingLine("ltUV")
    For i = 0 To 2
        Set cl(i) = MervFindLight("ltUV" & (i + 1))
        If cl(i) Is Nothing Then missing = missing & MissingLine("ltUV" & (i + 1))
    Next
    gUVCountLights = cl
    Set gUVTarget = AqFind("dtUV", False)
    If gUVTarget Is Nothing Then missing = missing & MissingLine("dtUV")
    If AqFind("kickUV", False) Is Nothing Then missing = missing & MissingLine("kickUV")
    Set gUVGlow = AqFind("priUVGlow", False)
    If gUVGlow Is Nothing Then missing = missing & MissingLine("priUVGlow")
    Set gUVGlowLight = AqFind("ltUVGlass", False)
    If gUVGlowLight Is Nothing Then
        missing = missing & MissingLine("ltUVGlass")
    Else
        gUVGlowLight.Color = RGB(UV_GLASS_R, UV_GLASS_G, UV_GLASS_B)
        gUVGlowLight.ColorFull = RGB(UV_GLASS_FULL_R, UV_GLASS_FULL_G, UV_GLASS_FULL_B)
    End If
    UV_GlowEnter "off"
    If missing <> "" Then MsgBox "UV objects not found on the table:" & vbCrLf & missing, vbExclamation, "UV setup"
    MatchBlinkToMervIcons Array(gUVLight)
    MatchBlinkToMervIcons gUVCountLights          ' count lights blink in step with the rest
    kickUV.TimerInterval = UV_TICK_MS
    kickUV.TimerEnabled = False
    dtUV.TimerEnabled = False
    gUVKicker = "empty" : gUVKickMs = 0 : gUVSuspenseMs = 0 : gUVHasBall = False
    gUVForceDraw = False : gUVFlashMs = 0
    UV_NewBag
    UV_NewGame
End Sub

Sub UV_NewGame()
    UV_EnterStage 1
    UVLog "new game"
End Sub

' ==============================================================================
'  1. LADDER - every ladder change goes through UV_EnterStage / UV_EnterDown
' ==============================================================================
Sub UV_EnterStage(stage)
    gUVStage = stage
    gUVLadder = "up"
    gUVHits = 0
    UV_RaiseTarget
    UVLog "ladder -> " & UV_StateName() & " (" & UV_HITS(gUVStage - 1) & " hit(s) to open)"
    UV_Show
End Sub

Sub UV_EnterDown()
    gUVLadder = "down"
    UVLog "ladder -> " & UV_StateName() & " (kicker ready)"
    UV_Show
End Sub

Sub UV_TargetHit()
    If gUVLadder <> "up" Then Exit Sub
    gUVHits = gUVHits + 1
    ScoreEvent "UVTargetHit"
    If gUVHits >= UV_HITS(gUVStage - 1) Then
        UVLog "dtUV hit " & gUVHits & " of " & UV_HITS(gUVStage - 1) & " - stays down"
        UVSound UV_SND_OPEN                      ' the lamp strikes on: kicker ready
        ScoreEvent "UVTargetOpen"
        UV_EnterDown
    Else
        UVLog "dtUV hit " & gUVHits & " of " & UV_HITS(gUVStage - 1) & " - pops back up"
        UVSound UV_SND_HIT & MinOf(gUVHits, 2)   ' climbing glass note per hit made
        If Not gUVTarget Is Nothing Then
            dtUV.TimerInterval = UV_POPUP_MS
            dtUV.TimerEnabled = True
        End If
        UV_Show
    End If
End Sub

Sub UV_PopUpDone()
    dtUV.TimerEnabled = False
    If gUVLadder = "up" Then UV_RaiseTarget
End Sub

' New ball: keep the stage, target back up, hit count restarts
Sub UV_NewBall()
    If IsEmpty(gUVStage) Then Exit Sub
    If gUVLadder = "down" Or gUVHits > 0 Then
        UVLog "new ball - target reset, stage " & gUVStage & " needs " & UV_HITS(gUVStage - 1) & " hit(s) again"
    End If
    UV_EnterStage gUVStage
End Sub

' ==============================================================================
'  2. KICKER - one decision per entry
' ==============================================================================
Sub UV_KickerHit()
    If gUVKicker = "holding" Then Exit Sub
    If gUVKicker = "suspense" Then Exit Sub
    gUVKicker = "suspense"               ' ball held, ltUV blinks, nothing decided yet
    gUVSuspenseMs = UV_SUSPENSE_MS
    UVLog "KICKER: ball held for suspense (" & UV_SUSPENSE_MS & " ms)"
    UV_Show
    UV_TimerCheck
End Sub

' Suspense over: decide what this kicker entry does, then hold for the outcome
Sub UV_KickerDecide()
    gUVKicker = "holding"
    Select Case UV_KickerOutcome()
        Case "win"
            UVLog "KICKER: UV WON (stage " & gUVStage & ")"
            UVSound UV_SND_WIN                   ' big hit lands at UV_WIN_HOLD_MS (the kick)
            ScoreEvent "UVWin"
            FeatureWin "UV"
            UV_Award
            UV_EnterStage 1
            UV_HoldBall UV_WIN_HOLD_MS
        Case "advance"
            UVLog "KICKER: ladder advances from stage " & gUVStage
            ScoreEventTimes "UVAdvance", gUVStage
            UV_EnterStage gUVStage + 1
            UVSound UV_SND_ADVANCE & gUVStage    ' power-up surge into stage 2 / 3
            UV_HoldBall UV_EJECT_MS
        Case "draw"
            UV_RunMysteryDraw
            UV_HoldBall UV_EJECT_MS
    End Select
    UV_Show
End Sub

' What this kicker entry does: "win", "advance" or "draw"
Function UV_KickerOutcome()
    If gUVLadder = "down" And gUVStage = UV_STAGES Then
        UV_KickerOutcome = "win"
    ElseIf gUVLadder = "down" Then
        UV_KickerOutcome = "advance"
    Else
        UV_KickerOutcome = "draw"
    End If
End Function

Sub UV_HoldBall(ms)
    gUVKickMs = ms
    UV_TimerCheck
End Sub

Sub UV_KickOut()
    If gUVHasBall Then
        kickUV.KickZ UV_KICK_ANGLE, UV_KICK_SPEED, UV_KICK_INCLINATION, UV_KICK_HEIGHTZ
        MechSound MECH_SND_EJECT, kickUV              ' the recorded popper ...
        MechSound MECH_SND_VUK, kickUV                ' ... plus the ball flying up the tube
        gUVHasBall = False
    End If
    UV_GlowEnter "striking"                           ' the kicker fired: the UV tube lights up (also on the ' cheat)
    gUVKicker = "empty"
End Sub

' Placeholder for the win award (scoring)
Sub UV_Award()
End Sub

' ---- sounds: a germicidal UV lamp (ballast hum, flicker, strike-on, sizzle) + struck glass ----
'   aqm_uv_hit_1 / _2      dtUV hit that pops back up: flicker-tink + climbing glass note
'   aqm_uv_open            dtUV stays down: the lamp strikes on (kicker ready)
'   aqm_uv_advance_2 / _3  ladder advanced to stage 2 / 3: power-up surge + rising bells
'   aqm_uv_mystery         mystery award revealed (plays with the award's own sound)
'   aqm_uv_win             UV won: a bank of tubes strikes on, huge hit at UV_WIN_HOLD_MS
Const UV_SND_HIT     = "aqm_uv_hit_"
Const UV_SND_OPEN    = "aqm_uv_open"
Const UV_SND_ADVANCE = "aqm_uv_advance_"
Const UV_SND_MYSTERY = "aqm_uv_mystery"
Const UV_SND_WIN     = "aqm_uv_win"
Const UV_SOUND_VOL   = 0.9

Sub UVSound(snd)
    PlaySound snd, 0, UV_SOUND_VOL, 0, 0, 0, 1, 1
End Sub

' ==============================================================================
'  3. MYSTERY DRAW - bag of UV_DRAW_BLOCK target-up shots, one winner
' ==============================================================================
Sub UV_RunMysteryDraw()
    Dim slot : slot = gUVBagPos + 1
    If Not UV_TakeDrawSlot() Then
        UVLog "KICKER: mystery draw - no award (shot " & slot & " of " & UV_DRAW_BLOCK & ")"
        Exit Sub
    End If
    UVSound UV_SND_MYSTERY                       ' the reveal; the award's own sound plays with it
    Select Case UV_PickMystery()
        Case "advance"
            UVLog "KICKER: MYSTERY - ADVANCE a stage"
            ScoreEventTimes "UVAdvance", gUVStage
            UV_EnterStage gUVStage + 1
            UVSound UV_SND_ADVANCE & gUVStage
        Case "open"
            UVLog "KICKER: MYSTERY - OPEN the target"
            If Not gUVTarget Is Nothing Then dtUV.TimerEnabled = False : gUVTarget.IsDropped = True
            UV_EnterDown
            UVSound UV_SND_OPEN
        Case "points"
            UVLog "KICKER: MYSTERY - POINTS"
            ScoreEvent "UVMysteryPoints"
    End Select
    gUVFlashMs = UV_FLASH_MS
    UV_TimerCheck
End Sub

' Take the next slot of the bag; True if it is the winner
Function UV_TakeDrawSlot()
    UV_TakeDrawSlot = (gUVBagPos = gUVBagWinner) Or gUVForceDraw
    gUVForceDraw = False
    gUVBagPos = gUVBagPos + 1
    If gUVBagPos >= UV_DRAW_BLOCK Then UV_NewBag
End Function

Sub UV_NewBag()
    gUVBagPos = 0
    gUVBagWinner = Int(Rnd * UV_DRAW_BLOCK)
End Sub

' Weighted random outcome; "advance" only below the top stage
Function UV_PickMystery()
    Dim wA, total, r
    wA = UV_W_ADVANCE
    If gUVStage >= UV_STAGES Then wA = 0
    total = wA + UV_W_OPEN + UV_W_POINTS
    r = Rnd * total
    If r < wA Then
        UV_PickMystery = "advance"
    ElseIf r < wA + UV_W_OPEN Then
        UV_PickMystery = "open"
    Else
        UV_PickMystery = "points"
    End If
End Function

' ==============================================================================
'  TIMER (kickUV) - kicker hold + mystery flash
' ==============================================================================
Sub UV_Tick()
    If gUVSuspenseMs > 0 Then
        gUVSuspenseMs = gUVSuspenseMs - UV_TICK_MS
        If gUVSuspenseMs <= 0 Then gUVSuspenseMs = 0 : UV_KickerDecide
    End If
    If gUVKickMs > 0 Then
        gUVKickMs = gUVKickMs - UV_TICK_MS
        If gUVKickMs <= 0 Then gUVKickMs = 0 : UV_KickOut
    End If
    If gUVFlashMs > 0 Then
        gUVFlashMs = gUVFlashMs - UV_TICK_MS
        If gUVFlashMs < 0 Then gUVFlashMs = 0
        UV_Show
    End If
    UV_GlowTick
    UV_TimerCheck
End Sub

Sub UV_TimerCheck()
    kickUV.TimerEnabled = (gUVKickMs > 0) Or (gUVFlashMs > 0) Or (gUVSuspenseMs > 0) Or (gUVGlowPhase <> "off")
End Sub

' ---- UV tube glow --------------------------------------------------------------
Sub UV_GlowEnter(phase)
    gUVGlowPhase = phase : gUVGlowT = 0
    If phase <> "off" Then UVLog "UV TUBE " & phase
    UV_GlowShow
    UV_TimerCheck
End Sub

Sub UV_GlowTick()
    If gUVGlowPhase = "off" Then Exit Sub
    gUVGlowT = gUVGlowT + UV_TICK_MS
    If gUVGlowPhase = "striking" And gUVGlowT >= UV_GLOW_STRIKE_MS Then UV_GlowEnter "on" : Exit Sub
    If gUVGlowPhase = "on" And gUVGlowT >= UV_GLOW_ON_MS Then UV_GlowEnter "off" : Exit Sub
    UV_GlowShow
End Sub

Sub UV_GlowShow()
    Dim lit
    Select Case gUVGlowPhase
        Case "striking" : lit = UV_GlowStrikeVisible(gUVGlowT)
        Case "on"       : lit = True
        Case Else       : lit = False
    End Select
    If Not gUVGlow Is Nothing Then gUVGlow.Visible = lit
    If Not gUVGlowLight Is Nothing Then
        If lit Then gUVGlowLight.State = 1 Else gUVGlowLight.State = 0
    End If
End Sub

' ==============================================================================
'  DISPLAY - every UV light drawn from the state
' ==============================================================================
Sub UV_Show()
    Dim i, flashOn
    If gUVSuspenseMs > 0 Or gUVLadder = "down" Then          ' blinking = kicker ready, or holding in suspense
        MervShow gUVLight, "Blinking", UV_COLOR
    Else
        MervShow gUVLight, "Off", UV_COLOR
    End If
    flashOn = ((gUVFlashMs \ UV_FLASH_TOGGLE_MS) Mod 2) = 0
    If Not IsArray(gUVCountLights) Then Exit Sub
    For i = 0 To UBound(gUVCountLights)
        If gUVFlashMs > 0 Then
            If flashOn Then
                MervShow gUVCountLights(i), "Lit", UV_COLOR
            Else
                MervShow gUVCountLights(i), "Off", UV_COLOR
            End If
        Else
            MervShow gUVCountLights(i), UV_CountLightMode(i), UV_COLOR
        End If
    Next
End Sub

' ltUV1-3 work like the MERV icons. The stage uses as many lights as it needs
' hits (Stage 1 = ltUV1, Stage 2 = ltUV1-2, Stage 3 = all three), filled from
' the TOP down so the last hit is always ltUV1:
'   Stage 3: ltUV3 blinks first, then ltUV2, then ltUV1.
'   "Off"      not part of this stage
'   "Lit"      a hit already made this stage (all of them once dtUV stays down)
'   "Blinking" the next hit to make
'   "Idle"     a hit still waiting after that (dim)
Function UV_CountLightMode(i)
    Dim needed, hitOrder
    needed = UV_HITS(gUVStage - 1)
    hitOrder = needed - 1 - i                    ' which hit (0 = first) this light stands for
    If i >= needed Then
        UV_CountLightMode = "Off"
    ElseIf gUVLadder = "down" Or hitOrder < gUVHits Then
        UV_CountLightMode = "Lit"
    ElseIf hitOrder = gUVHits Then
        UV_CountLightMode = "Blinking"
    Else
        UV_CountLightMode = "Idle"
    End If
End Function

Sub UV_RaiseTarget()
    If gUVTarget Is Nothing Then Exit Sub
    dtUV.TimerEnabled = False
    gUVTarget.IsDropped = False
End Sub

' ---- read-only -----------------------------------------------------------------
Function UV_HitsStillNeeded()      ' 0 when the target is already down
    If gUVLadder = "down" Then
        UV_HitsStillNeeded = 0
    Else
        UV_HitsStillNeeded = UV_HITS(gUVStage - 1) - gUVHits
    End If
End Function

Function UV_StateName()            ' e.g. "Stage2.Up"
    UV_StateName = "Stage" & gUVStage & "." & UCase(Left(gUVLadder, 1)) & Mid(gUVLadder, 2)
End Function

' ---- cheat keys (TEST_MODE) -------------------------------------------------
'   ;  hit dtUV     '  ball into kickUV     /  next target-up kicker shot wins the draw
Function UV_CheatKey(keycode)
    UV_CheatKey = True
    Select Case keycode
        Case KEY_SEMICOLON
            TestLog "UV hit dtUV"
            If gUVLadder = "up" And Not gUVTarget Is Nothing Then gUVTarget.IsDropped = True
            UV_TargetHit
        Case KEY_APOSTROPHE
            TestLog "UV ball into kickUV"
            UV_KickerHit
        Case KEY_SLASH
            TestLog "UV next target-up kicker shot wins the mystery draw"
            gUVForceDraw = True
        Case Else : UV_CheatKey = False
    End Select
End Function

Sub UV_Status()
    TestLog "UV status: " & UV_StateName() & ", hits " & gUVHits & " of " & UV_HITS(gUVStage - 1) & _
            ", kicker " & gUVKicker & ", draw shot " & (gUVBagPos + 1) & " of " & UV_DRAW_BLOCK & _
            " (winner " & (gUVBagWinner + 1) & ")"
End Sub

Sub UVLog(msg)
    If MERV_DEBUG Then Debug.Print "UV: " & msg
End Sub

'##############################################################################
'#  END UV FEATURE
'##############################################################################



'##############################################################################
'#  ZONING LOCK + MULTIBALL  (kickZoning + ltZoning001-003)
'##############################################################################
'
'  A virtual 3-ball lock. Completing all the top lanes lights the next lock;
'  shooting kickZoning locks the ball (it is removed and a new ball is served
'  to the plunger, with a fresh skill shot). The third lock starts multiball.
'
'    Phase        Zoning lights                          Ends when
'    "idle"       locked zones solid, the rest dark      all top lanes lit -> "lit"
'    "lit"        next zone blinking                     ball enters kickZoning -> "holding"
'    "holding"    next zone blinking                     after ZN_HOLD_MS the ball is locked:
'                                                           lock 1/2 -> zone solid, new ball, "idle"
'                                                           lock 3   -> "multiball"
'    "multiball"  all three blinking                     only one ball left -> all dark, "idle"
'
'  Lane completion while a lock is already lit gives nothing extra.
'  A ball in kickZoning when no lock is lit is kicked back out.
'  Runs on kickZoning's own timer. Lock count becomes per-player later.
'
'  Cheat keys (TEST_MODE):  O = all four lanes complete   9 = ball into kickZoning
'                           7 = end multiball now
'##############################################################################

' ---- configuration -----------------------------------------------------------
Const ZN_LOCKS        = 3
Const ZN_COLOR        = "White"
Const ZN_HOLD_MS      = 800       ' kicker holds the ball before locking it (locks 1-2)
Const ZN_MB_HOLD_MS   = 4150      ' 3rd lock: held through the build-up; the eruption (4.0 s) BLASTS it out at 4.15 s
Const ZN_EJECT_MS     = 300       ' kicker delay when no lock is lit
Const ZN_SUSPENSE_MS  = 1500      ' EXTRA hold on every entry, before anything happens (suspense,
                                  ' same as the UV and IAQ Monitor kickers)
Const ZN_KICK_ANGLE   = 180       ' kickZoning eject direction - tune on the table
Const ZN_KICK_FORCE   = 10        ' kickZoning eject strength  - tune on the table
Const ZN_SOUND_VOL    = 0.9       ' zone lock / multiball / denied sounds
Const ZN_TICK_MS      = 20

' ---- switch hooks ------------------------------------------------------------
Sub kickZoning_Hit()
    gZNHasBall = True
    MechSound MECH_SND_ENTER, kickZoning
    ZoningKickerEnter
End Sub

Sub kickZoning_Timer()
    ZoningTick
End Sub

' ---- state -------------------------------------------------------------------
Dim gZNLights          ' ltZoning001-003 (Nothing if missing)
Dim gZNPhase           ' "idle", "lit", "holding", "multiball"
Dim gZNLocks           ' balls locked so far (0..3)
Dim gZNKickMs          ' ms until the kicker acts (hold / eject)
Dim gZNHasBall         ' True while a real ball sits in kickZoning
Dim gZNSuspenseMs      ' ms of suspense left (ball held, entry not handled yet)

Sub ZoningStartFeature()
    Dim w(2), i, nm, missing
    For i = 0 To ZN_LOCKS - 1
        nm = "ltZoning" & Right("00" & (i + 1), 3)
        Set w(i) = AqFind(nm, False)
        If w(i) Is Nothing Then missing = missing & MissingLine(nm)
    Next
    If AqFind("kickZoning", False) Is Nothing Then missing = missing & MissingLine("kickZoning")
    gZNLights = w
    MatchBlinkToMervIcons gZNLights
    If missing <> "" Then MsgBox "Zoning objects not found on the table:" & vbCrLf & missing, vbExclamation, "Zoning setup"
    gZNKickMs = 0 : gZNSuspenseMs = 0 : gZNHasBall = False
    kickZoning.TimerInterval = ZN_TICK_MS
    kickZoning.TimerEnabled = False
    ZoningNewGame
End Sub

Sub ZoningNewGame()
    gZNLocks = 0
    ZoningEnter "idle"
End Sub

Sub ZoningEnter(phase)
    gZNPhase = phase : MusicUpdate
    ZoningShow
    ZNLog "phase " & UCase(phase) & " (locks " & gZNLocks & " of " & ZN_LOCKS & ")"
End Sub

' ---- events --------------------------------------------------------------------
' Called by the skill shot feature when all top lanes are lit
Sub ZoningLanesComplete()
    If gZNPhase = "idle" And gZNLocks < ZN_LOCKS Then
        ScoreEvent "ZoningLockLit"
        ZoningEnter "lit"
    Else
        ZNLog "lanes complete - nothing to light (phase " & gZNPhase & ")"
    End If
End Sub

' Ball arrives: hold it in suspense first (ZoningKickerHit runs when the suspense ends)
Sub ZoningKickerEnter()
    If gZNSuspenseMs > 0 Or gZNKickMs > 0 Then Exit Sub          ' already holding a ball
    gZNSuspenseMs = ZN_SUSPENSE_MS
    ZNLog "ball held for suspense (" & ZN_SUSPENSE_MS & " ms)"
    kickZoning.TimerEnabled = True
End Sub

Sub ZoningKickerHit()
    If gZNPhase = "lit" Then
        ZoningEnter "holding"
        If gZNLocks + 1 >= ZN_LOCKS Then
            ZoningKickIn ZN_MB_HOLD_MS                   ' long hold: the build-up plays
            ZoningSound "aqm_multiball_start"            ' motor spin-up -> eruption at ZN_MB_HOLD_MS
        Else
            ZoningKickIn ZN_HOLD_MS
            ZoningSound "aqm_zone_lock_" & (gZNLocks + 1) ' mechanical lock lands at ZN_HOLD_MS
        End If
    Else
        ZoningKickIn ZN_EJECT_MS                 ' no lock lit: give it back
        ZoningSound "aqm_zone_denied"            ' kick-out thump lands at ZN_EJECT_MS
    End If
End Sub

' Sounds start when the suspense ends (ZN_SUSPENSE_MS after the ball enters); their key moments are timed to
' ZN_HOLD_MS (0.8 s, locks 1-2), ZN_MB_HOLD_MS (4.15 s: the eruption at 4.0 s fires the ball out) and
' ZN_EJECT_MS (0.3 s) - change those and the sounds drift.
Sub ZoningSound(snd)
    Dim pn, k : pn = 0
    Set k = AqFind("kickZoning", False)
    If Not k Is Nothing Then pn = AqPan(k.X)
    PlaySound snd, 0, ZN_SOUND_VOL, pn, 0, 0, 1, 1
End Sub

' Called from Drain_Hit after a ball has drained
Sub ZoningOnDrain()
    If gZNPhase = "multiball" And BIP <= 1 Then ZoningEndMultiball
End Sub

' ---- phase changes -------------------------------------------------------------
Sub ZoningLockBall()
    gZNLocks = gZNLocks + 1
    If gZNLocks < ZN_LOCKS Then
        ZNLog "ZONE " & gZNLocks & " LOCKED"
        ScoreEvent "ZoningLock"
        If gZNHasBall Then
            kickZoning.DestroyBall
            gZNHasBall = False
            BIP = BIP - 1
            ZoningServeBall
            SkillShotNewBall                         ' fresh plunge = fresh skill shot
        Else
            ZNLog "(test: no real ball in the kicker, none served)"
        End If
        ZoningEnter "idle"
    Else
        ZNLog "ZONE " & gZNLocks & " LOCKED - MULTIBALL!"
        ZoningEnter "multiball"
        ScoreEvent "MultiballStart"
        FeatureWin "Zoning"                          ' multiball started
        If gZNHasBall Then
            kickZoning.Kick ZN_KICK_ANGLE, ZN_KICK_FORCE
            MechSound MECH_SND_EJECT, kickZoning
            gZNHasBall = False
        End If
        AutoPlungeServe ZN_LOCKS - 1                 ' two more balls, auto-launched one at a time
    End If
End Sub

Sub ZoningEndMultiball()
    gZNLocks = 0
    ZNLog "multiball over"
    ZoningEnter "idle"
End Sub

' Serve one ball to the plunger lane
Sub ZoningServeBall()
    BallRelease.CreateBall
    BallRelease.Kick 90, 7
    PlaySound "ballrelease", 0, 1, 0, 0.25
    BIP = BIP + 1
End Sub

Sub ZoningKickIn(ms)
    gZNKickMs = ms
    kickZoning.TimerEnabled = True
End Sub

' ---- timer: kicker hold/eject + staggered multiball serving ------------------
Sub ZoningTick()
    If gZNSuspenseMs > 0 Then
        gZNSuspenseMs = gZNSuspenseMs - ZN_TICK_MS
        If gZNSuspenseMs <= 0 Then gZNSuspenseMs = 0 : ZoningKickerHit
    End If
    If gZNKickMs > 0 Then
        gZNKickMs = gZNKickMs - ZN_TICK_MS
        If gZNKickMs <= 0 Then
            gZNKickMs = 0
            If gZNPhase = "holding" Then
                ZoningLockBall
            ElseIf gZNHasBall Then
                kickZoning.Kick ZN_KICK_ANGLE, ZN_KICK_FORCE
                MechSound MECH_SND_EJECT, kickZoning
                gZNHasBall = False
            End If
        End If
    End If
    If gZNKickMs = 0 And gZNSuspenseMs = 0 Then kickZoning.TimerEnabled = False
End Sub

' ---- display: drawn from phase + lock count ------------------------------------
Sub ZoningShow()
    Dim i
    For i = 1 To ZN_LOCKS
        If gZNPhase = "multiball" Then
            MervShow gZNLights(i - 1), "Blinking", ZN_COLOR
        ElseIf i <= gZNLocks Then
            MervShow gZNLights(i - 1), "Lit", ZN_COLOR
        ElseIf i = gZNLocks + 1 And (gZNPhase = "lit" Or gZNPhase = "holding") Then
            MervShow gZNLights(i - 1), "Blinking", ZN_COLOR
        Else
            MervShow gZNLights(i - 1), "Off", ""
        End If
    Next
End Sub

Function ZoningPhase()
    ZoningPhase = gZNPhase
End Function

Sub ZNLog(msg)
    If MERV_DEBUG Then Debug.Print "ZONING: " & msg
End Sub

' ---- cheat keys (TEST_MODE) -------------------------------------------------
'   O = all top lanes complete   9 = ball into kickZoning   7 = end multiball
Function ZoningCheatKey(keycode)
    ZoningCheatKey = True
    Select Case keycode
        Case KEY_O : TestLog "ZONING all top lanes complete" : ZoningLanesComplete
        Case KEY_9 : TestLog "ZONING ball into kickZoning"    : ZoningKickerEnter
        Case KEY_7
            If gZNPhase = "multiball" Then
                TestLog "ZONING end multiball" : ZoningEndMultiball
            Else
                TestLog "ZONING no multiball running"
            End If
        Case Else  : ZoningCheatKey = False
    End Select
End Function

Sub ZoningStatus()
    TestLog "ZONING status: phase " & gZNPhase & ", locks " & gZNLocks & " of " & ZN_LOCKS & ", balls in play " & BIP
End Sub

'##############################################################################
'#  END ZONING LOCK + MULTIBALL
'##############################################################################



'##############################################################################
'#  MECHANICAL SOUNDS  (the 'real hardware' layer under the feature sounds)
'##############################################################################
'  kicker_enter_center  a ball drops into ANY kicker (the sample table's recorded sound)
'  popper_ball        a ball leaves ANY kicker (the sample table's recorded kicker/popper)
'  aqm_vuk_thrum      layered on top for kickUV's straight-up kick: the ball flying up the tube
'  aqm_target_doink   a dtHotCold target is hit (every hit, any mode)
'  Feature sounds play ON TOP of these, like the bumpers' recorded slam + tone.
Const MECH_SND_ENTER = "kicker_enter_center"      ' recorded kicker-enter sound (from the sample table)
Const MECH_SND_EJECT = "popper_ball"              ' recorded kicker sound (from the sample table)
Const MECH_SND_VUK   = "aqm_vuk_thrum"            ' extra layer for kickUV's straight-up kick
Const MECH_SND_DOINK = "aqm_target_doink"
Const MECH_SOUND_VOL = 0.8

' Play a mechanical sound panned to the object that made it (Nothing = centre)
Sub MechSound(snd, obj)
    Dim pn : pn = 0
    If IsObject(obj) Then
        If Not obj Is Nothing Then
            On Error Resume Next
            pn = AqPan(obj.X)
            On Error GoTo 0
        End If
    End If
    PlaySound snd, 0, MECH_SOUND_VOL, pn, 0, 0, 1, 1
End Sub

'##############################################################################
'#  END MECHANICAL SOUNDS
'##############################################################################



'##############################################################################
'#  SCORING  (the score table: every scoring event is ONE line in ScoreDefine)
'##############################################################################
'
'  Features never use raw numbers. They call:
'      ScoreEvent "SkillShot"              -> table value x multiplier
'      ScoreEventTimes "IAQMLevel", 3      -> table value x 3 x multiplier
'  To change a score, change its line below. An unknown event name is logged
'  ("!! unknown score event") so a typo is easy to find.
'
'  gScoreMultiplier (1 for now) is the playfield multiplier every event goes
'  through. Scores only count while a ball is in play (GameInPlay).
'  Display: optional VPX text boxes txtScore1-txtScore4 (current player marked
'  with ">"); missing boxes are skipped.
'##############################################################################

Sub ScoreDefine()
    '        event name              points     when
    ' ---- basics ----
    ScoreSet "Slingshot",               10      ' either slingshot fires
    ScoreSet "Spinner",                100      ' per revolution of spMAC (and the old spinner "Spinner")
    ScoreSet "Inlane",                1000      ' LeftInlane / RightInlane
    ScoreSet "Outlane",               2500      ' LeftOutLane / RightOutLane (consolation)
    ScoreSet "LegacySwitch",           500      ' old table switches: sw1-3, sw11-13, Bumper1-5
    ' ---- top lanes / skill shot ----
    ScoreSet "TopLane",                500      ' any top lane rollover
    ScoreSet "SkillShot",            25000      ' plunge into the blinking top lane
    ScoreSet "TopLanesComplete",     10000      ' all top lanes lit
    ' ---- MERV ----
    ScoreSet "MACTarget",             1000      ' htMAC / htMAC1 hit
    ScoreSet "MervIcon",              5000      ' pollutant icon captured
    ScoreSet "MervEarn_MERV10",      25000      ' MERV 10 earned (top-left re-entry)
    ScoreSet "MervEarn_MERV13",      50000      ' MERV 13 earned
    ScoreSet "MervEarn_MERV13C",     75000      ' MERV 13C earned
    ScoreSet "MervEarn_MERV16",     100000      ' MERV 16 earned
    ScoreSet "MervComplete",        250000      ' all MERV levels done (Clean Air)
    ' ---- Healthy Air Monitor bumpers / IAQ Monitor ----
    ScoreSet "BumperHit",              100      ' any AQ bumper hit
    ScoreSet "BumperWorse",           2500      ' a bumper's reading gets worse
    ScoreSet "AllUnhealthy",         10000      ' every bumper Unhealthy (monitor ready)
    ScoreSet "IAQMLevel",            50000      ' x level number when a level completes
    ScoreSet "IAQMComplete",        250000      ' level 5 complete (Fresh Air)
    ' ---- Heat/Cool ----
    ScoreSet "RampLoop",              5000      ' ball through trgLoop
    ScoreSet "HeatCoolStart",        10000      ' mode starts
    ScoreSet "HeatCoolTarget",        2500      ' target hit during the mode
    ScoreSet "HeatCoolWin",         100000      ' exactly 72
    ScoreSet "HeatCoolSecondLeft",    2000      ' x whole seconds left on a win
    ScoreSet "HeatCoolCloseDegree",   2500      ' time up: x (10 - degrees away), if inside 10
    ' ---- Heat Blast ----
    ScoreSet "HeatBlastLight",        2500      ' a Heat Blast light collected
    ScoreSet "HeatBlastStart",       10000      ' chase starts
    ScoreSet "HeatBlastWin",        150000      ' travelling target hit
    ScoreSet "HeatBlastSecondLeft",   2000      ' x whole seconds left on a win
    ' ---- UV ----
    ScoreSet "UVTargetHit",           1000      ' dtUV hit
    ScoreSet "UVTargetOpen",          5000      ' dtUV stays down (hits complete)
    ScoreSet "UVAdvance",            15000      ' x stage left behind (kicker or mystery advance)
    ScoreSet "UVMysteryPoints",      25000      ' mystery award: points
    ScoreSet "UVWin",               150000      ' UV won
    ' ---- Zoning ----
    ScoreSet "ZoningLockLit",         5000      ' a lock lights
    ScoreSet "ZoningLock",           25000      ' ball locked (locks 1-2)
    ScoreSet "MultiballStart",       50000      ' third lock: multiball
    ' ---- misc ----
    ScoreSet "SelectorSpin",            50      ' per revolution of spHeatCool
    ScoreSet "FeatureWinLight",      50000      ' a feature win light is earned (on top of the win)
    ScoreSet "WizardReady",        1000000      ' all six feature win lights
End Sub

' ---- engine --------------------------------------------------------------------
Dim gScoreTable        ' event name -> points
Dim gScoreMultiplier   ' playfield multiplier (1 = normal)
Dim gScoreBoxes(4)     ' txtScore1-4 (Nothing if missing)

Sub ScoreStartFeature()
    Dim p
    Set gScoreTable = CreateObject("Scripting.Dictionary")
    gScoreTable.CompareMode = vbTextCompare
    ScoreDefine
    gScoreMultiplier = 1
    For p = 1 To 4
        Set gScoreBoxes(p) = AqFind("txtScore" & p, False)
    Next
End Sub

Sub ScoreSet(eventName, points)
    gScoreTable(eventName) = points
End Sub

Function ScoreValue(eventName)
    If IsObject(gScoreTable) Then
        If gScoreTable.Exists(eventName) Then ScoreValue = gScoreTable(eventName) : Exit Function
    End If
    Debug.Print "SCORE: !! unknown score event '" & eventName & "'"
    ScoreValue = 0
End Function

Sub ScoreEvent(eventName)
    ScoreEventTimes eventName, 1
End Sub

Sub ScoreEventTimes(eventName, times)
    Dim pts
    If times <= 0 Then Exit Sub
    pts = ScoreValue(eventName) * times * gScoreMultiplier
    If pts = 0 Then Exit Sub
    If Not GameInPlay() Then Exit Sub
    gScore(gCurPlayer) = gScore(gCurPlayer) + pts
    If MERV_DEBUG Then Debug.Print "SCORE: " & eventName & IIfStr(times <> 1, " x" & times, "") & _
        IIfStr(gScoreMultiplier <> 1, " x" & gScoreMultiplier & " mult", "") & "  +" & pts & _
        "  P" & gCurPlayer & " = " & gScore(gCurPlayer)
    ScoreShow
End Sub

Function IIfStr(cond, a, b)
    If cond Then IIfStr = a Else IIfStr = b
End Function

' Every score box redrawn: players in the game show their score, current one marked
Sub ScoreShow()
    Dim p, s
    For p = 1 To 4
        If Not gScoreBoxes(p) Is Nothing Then
            s = ""
            If Not IsEmpty(gPlayers) Then
                If p <= gPlayers Then
                    s = FormatNumber(gScore(p), 0)
                    If GameInPlay() Or gGamePhase = "ballended" Then
                        If p = gCurPlayer Then s = "> " & s
                    End If
                End If
            End If
            gScoreBoxes(p).Text = s
        End If
    Next
End Sub

'##############################################################################
'#  END SCORING
'##############################################################################



'##############################################################################
'#  GAME FLOW  (1-4 players, 3 balls each)
'##############################################################################
'
'  The game is an explicit state machine:
'
'    Phase        What is happening                     Ends when
'    "attract"    no game: no ball, feature lights off,  Start pressed -> new game,
'                 bumpers colour-cycle, flippers live      player 1 ball 1 -> "ballinplay"
'    "ballinplay" a player's ball is on the table        last ball drains -> "ballended"
'    "ballended"  timed modes ended, player saved,        GM_NEXT_BALL_MS later:
'                 (end-of-ball bonus goes here later)      next ball -> "ballinplay"
'                                                         or last ball done -> "attract"
'
'  Players: pressing Start while player 1 is on ball 1 adds a player (max 4).
'  Turn order: P1 B1, P2 B1, ... P1 B2, ... until every player has played
'  GM_BALLS balls. An extra ball (gExtraBalls) makes the same player shoot again.
'
'  PER-PLAYER STATE: every feature has three routines in this section:
'    <Feature>_Save d      copy the feature's progress into dictionary d
'    <Feature>_Load d      restore it from d and redraw the feature's lights
'    <Feature>_EndOfBall   end anything timed (a running mode = lost)
'  Progress is kept (MERV, bumpers, IAQ Monitor level, lanes, loops, Heat Blast
'  lights, spinner choice, UV ladder + pending draw, Zoning locks, win lights,
'  score). A mode that was WAITING for the other thermostat mode starts at the
'  beginning of that player's next ball. The UV draw counter is table-wide.
'
'  Runs on the Drain kicker's own timer. Display: Debug log, plus an optional
'  VPX text box named txtGameStatus.
'  Cheat keys (TEST_MODE):  ,  end the current ball   .  add a player
'
'  Ball save: see the BALL SAVE section (Drain_Hit asks it first).
'  Hooks for later:  GameEndOfBallBonus, GameAwardExtraBall, tilt, high score, match.
'##############################################################################

' ---- configuration -----------------------------------------------------------
Const GM_MAX_PLAYERS  = 4
Const GM_BALLS        = 3
Const GM_NEXT_BALL_MS = 1500      ' pause between a drain and the next ball

' ---- state -------------------------------------------------------------------
Dim gGamePhase        ' "attract", "ballinplay", "ballended"
Dim gPlayers          ' players in this game (1-4)
Dim gCurPlayer        ' 1-4: whose turn it is
Dim gBall             ' 1..GM_BALLS: current player's ball number
Dim gPlayerState(4)   ' 1-4: Scripting.Dictionary of that player's saved progress
Dim gScore(4)         ' 1-4: score (no scoring yet)
Dim gExtraBalls(4)    ' 1-4: extra balls earned and not yet played
Dim gGameStatusBox    ' optional text box txtGameStatus (Nothing if missing)

Sub GameStartFeature()
    Set gGameStatusBox = AqFind("txtGameStatus", False)
    Drain.TimerEnabled = False
    GameEnterAttract
End Sub

' ---- phase changes -------------------------------------------------------------
Sub GameEnterAttract()
    gGamePhase = "attract" : MusicUpdate
    Drain.TimerEnabled = False
    GameEndOfBallAll
    GameAllLightsOff
    AQ_AttractAll True
    GameShow
    GameLog "ATTRACT - press Start"
End Sub

Sub GameNewGame()
    Dim p
    GameLog "NEW GAME"
    GameEndOfBallAll
    AQ_AttractAll False
    ' every feature back to its new-game state ...
    GameCall "MervNewGame"
    GameCall "FeatureWinsNewGame"
    GameCall "IAQM_NewGame"         ' also resets the bumpers to Good
    GameCall "SkillShotStartGame"
    GameCall "HotColdNewGame"
    GameCall "HeatBlastNewGame"
    GameCall "HeatCoolSelectorNewGame"
    GameCall "UV_NewGame"
    GameCall "ZoningNewGame"
    ' ... and that fresh state becomes every player's starting point
    For p = 1 To GM_MAX_PLAYERS
        Set gPlayerState(p) = CreateObject("Scripting.Dictionary")
        GameSaveAll p
        gScore(p) = 0 : gExtraBalls(p) = 0
    Next
    gPlayers = 1 : gCurPlayer = 1 : gBall = 1
    GamePlayerSound 1
    GameStartBall
End Sub

' A ball for gCurPlayer begins (their state is already loaded)
Sub GameStartBall()
    gGamePhase = "ballinplay"
    GameShow
    GameLog "PLAYER " & gCurPlayer & "  BALL " & gBall & " of " & GM_BALLS & "  (" & gPlayers & " player game)"
    If BIP <= 0 Then
        GameServeBall
    Else
        GameLog "(a ball is already on the table - it plays on)"
    End If
    GameCall "SkillShotNewBall"     ' fresh skill shot, lit lanes kept
    GameCall "BallSaveNewBall"      ' ball save waits for the first top lane
    GameCall "UV_NewBall"           ' dtUV back up, stage kept
    GameCall "GameStartWaitingModes"
    MusicUpdate                     ' plunger music for the new ball
End Sub

' Last ball in play drained (from Drain_Hit)
Sub GameBallDrained()
    If gGamePhase <> "ballinplay" Then Exit Sub
    ' (ball save is handled before this, in Drain_Hit -> BallSaveTry)
    GameLog "player " & gCurPlayer & " ball " & gBall & " over"
    PlaySound GM_DRAIN_SOUND, 0, GM_SAD_VOL, 0, 0, 0, 1, 1          ' phrase 2: the ball is gone
    gGamePhase = "ballended" : MusicUpdate
    GameEndOfBallAll
    GameEndOfBallBonus
    GameSaveAll gCurPlayer
    Drain.TimerInterval = GM_NEXT_BALL_MS
    Drain.TimerEnabled = True
End Sub

' After the pause: same player again (extra ball), next player, or game over
Sub GameNextBall()
    Drain.TimerEnabled = False
    If gExtraBalls(gCurPlayer) > 0 Then
        gExtraBalls(gCurPlayer) = gExtraBalls(gCurPlayer) - 1
        GameLog "SHOOT AGAIN - player " & gCurPlayer
    Else
        gCurPlayer = gCurPlayer + 1
        If gCurPlayer > gPlayers Then
            gCurPlayer = 1
            gBall = gBall + 1
        End If
        If gBall > GM_BALLS Then
            GameOver
            Exit Sub
        End If
    End If
    GameLoadAll gCurPlayer
    GameStartBall
End Sub

Sub GameOver()
    Dim p, s
    For p = 1 To gPlayers
        s = s & "  P" & p & "=" & gScore(p)
    Next
    GameLog "GAME OVER |" & s
    PlaySound GM_GAMEOVER_SOUND, 0, GM_FANFARE_VOL, 0, 0, 0, 1, 1
    GameEnterAttract
End Sub

' ---- events --------------------------------------------------------------------
' Start button: new game in attract, or add a player during player 1's ball 1
Sub GameStartButton()
    Select Case gGamePhase
        Case "attract"
            GameNewGame
        Case Else
            If gCurPlayer = 1 And gBall = 1 And gPlayers < GM_MAX_PLAYERS Then
                gPlayers = gPlayers + 1
                GameLog "PLAYER " & gPlayers & " ADDED"
                GamePlayerSound gPlayers
                GameShow
            Else
                GameLog "Start ignored - players can only be added during player 1's first ball"
            End If
    End Select
End Sub

Function GameInPlay()
    GameInPlay = (gGamePhase = "ballinplay")
End Function

' ---- sad sounds (C minor, soft mallets) ----------------------------------------
' aqm_outlane = phrase 1 ('uh-oh', left hanging), aqm_drain = phrase 2 (the answer, also
' complete on its own). The outlane phrase is skipped while a ball save will catch the ball,
' and only the drain that ENDS a ball plays aqm_drain (not a ball lost during multiball).
Const GM_OUTLANE_SOUND = "aqm_outlane"
Const GM_DRAIN_SOUND   = "aqm_drain"
Const GM_SAD_VOL       = 0.8

' ---- start button and game over ------------------------------------------------
' Each press of Start plays the sound for the player who just joined (P1 = new game):
'   aqm_start_p1..p4  "kick-on" - a relay clicks, the blower spins up (longer and higher for
'                     each extra player) and a warm pad blooms on top.
' Game over (still auditioning): "aqm_gameoverA" anthem / "aqm_gameoverB" chill / "aqm_gameoverC" power-down
Const GM_START_SOUND    = "aqm_start_p"
Const GM_START_VOL      = 0.9
Const GM_GAMEOVER_SOUND = "aqm_gameoverA"
Const GM_FANFARE_VOL    = 0.9
Sub GamePlayerSound(n)
    PlaySound GM_START_SOUND & n, 0, GM_START_VOL, 0, 0, 0, 1, 1
End Sub

Sub GameOutlaneSound()
    If Not GameInPlay() Then Exit Sub
    If BallSaveActive() Or gBSPhase = "waiting" Then Exit Sub        ' it will be saved: no 'uh-oh'
    If BIP > 1 Then Exit Sub                                         ' multiball: other balls still in play
    PlaySound GM_OUTLANE_SOUND, 0, GM_SAD_VOL, 0, 0, 0, 1, 1
End Sub

' ---- hooks for later -----------------------------------------------------------
Sub GameEndOfBallBonus()          ' end-of-ball bonus count goes here
End Sub

Function GameBallSaveActive()     ' see the BALL SAVE section
    GameBallSaveActive = BallSaveActive()
End Function

Sub GameAwardExtraBall()          ' call when an extra ball is earned
    If GameInPlay() Then
        gExtraBalls(gCurPlayer) = gExtraBalls(gCurPlayer) + 1
        GameLog "EXTRA BALL for player " & gCurPlayer
    End If
End Sub

' ---- scoring (first hook: features call AddScore) -----------------------------
' Raw points (prefer ScoreEvent + a line in ScoreDefine)
Sub AddScore(points)
    If Not GameInPlay() Then Exit Sub
    gScore(gCurPlayer) = gScore(gCurPlayer) + points
    GameLog "player " & gCurPlayer & " +" & points & " = " & gScore(gCurPlayer)
    ScoreShow
End Sub

' ---- ball serving --------------------------------------------------------------
Sub GameServeBall()
    BallRelease.CreateBall
    BallRelease.Kick 90, 7
    PlaySound "ballrelease", 0, 1, 0, 0.25
    BIP = BIP + 1
End Sub

' ---- all features at once ------------------------------------------------------
' The features that keep per-player state, in save/load order
Function GameFeatures()
    GameFeatures = Array("Merv", "FW", "AQ", "IAQM", "SS", "HC", "HB", "Sel", "UV", "ZN")
End Function

Sub GameSaveAll(p)
    Dim d, f : Set d = gPlayerState(p)
    d.RemoveAll
    For Each f In GameFeatures()
        GameCallD f & "_Save", d
    Next
End Sub

Sub GameLoadAll(p)
    Dim d, f : Set d = gPlayerState(p)
    For Each f In GameFeatures()
        GameCallD f & "_Load", d
    Next
End Sub

' End every timed thing. Modes end WITHOUT starting a waiting partner mode.
Sub GameEndOfBallAll()
    Dim f
    For Each f In Array("BS", "AP", "HB", "HC", "IAQM", "SS", "ZN", "UV", "FW")
        GameCall f & "_EndOfBall"
    Next
End Sub

' Run one feature routine; a feature that fails (e.g. a missing table object)
' is logged and skipped so the game itself keeps running.
Sub GameCall(subName)
    Dim f
    On Error Resume Next
    Set f = GetRef(subName)
    Call f()
    If Err.Number <> 0 Then GameLog "!! " & subName & " failed: " & Err.Description
    Err.Clear
    On Error GoTo 0
End Sub

Sub GameCallD(subName, d)
    Dim f
    On Error Resume Next
    Set f = GetRef(subName)
    Call f(d)
    If Err.Number <> 0 Then GameLog "!! " & subName & " failed: " & Err.Description
    Err.Clear
    On Error GoTo 0
End Sub

' A thermostat mode that was waiting when the last ball ended starts now
Sub GameStartWaitingModes()
    If gHCPhase = "waiting" And Not HeatBlastBusy() Then
        GameLog "Heat/Cool was waiting - starting it now"
        HotColdStart
    ElseIf gHBPhase = "waiting" And Not HotColdActive() Then
        GameLog "Heat Blast was waiting - starting it now"
        HeatBlastEnter "running"
    End If
End Sub

Sub GameAllLightsOff()
    Dim i
    If IsObject(gMervGroups) Then
        MervShowList gMervGroups("ALL"), "Off", ""
        MervShowList gMervGroups("LEVELS"), "Off", ""
    End If
    If gFWCount > 0 Then
        For i = 0 To gFWCount - 1 : MervShow gFWLights(i), "Off", "" : Next
    End If
    GameListOff gIAQMLights : GameListOff gSSLights : GameListOff gHCLights
    GameListOff gHCLoopLights : GameListOff gHBLights : GameListOff gZNLights
    MervShow gSelThermostat, "Off", "" : MervShow gSelHumidifier, "Off", ""
    MervShow gUVLight, "Off", ""
    GameListOff gUVCountLights
End Sub

Sub GameListOff(lights)
    If IsArray(lights) Then MervShowList lights, "Off", ""
End Sub

Sub AQ_AttractAll(onOff)
    Dim i
    For i = 0 To gAqCount - 1
        gAQ(i).Attract onOff
    Next
End Sub

' ---- display -------------------------------------------------------------------
Sub GameShow()
    Dim s
    If gGamePhase = "attract" Then
        s = "PRESS START"
    Else
        s = "PLAYER " & gCurPlayer & "   BALL " & gBall
        If gPlayers > 1 Then s = s & "   (" & gPlayers & " PLAYERS)"
    End If
    If Not gGameStatusBox Is Nothing Then gGameStatusBox.Text = s
    ScoreShow
End Sub

' ==============================================================================
'  PER-PLAYER STATE: Save / Load / EndOfBall for each feature
' ==============================================================================

' ---- MERV ----
Sub Merv_Save(d)
    d("Merv.Level") = gMervLevel : d("Merv.Step") = gMervStep : d("Merv.Phase") = gMervPhase
End Sub
Sub Merv_Load(d)
    gMervLevel = d("Merv.Level") : gMervStep = d("Merv.Step") : gMervPhase = d("Merv.Phase")
    MervRedraw
End Sub

' Draw every MERV light from level / step / phase
Sub MervRedraw()
    Dim i, L
    MervShowList gMervGroups("ALL"), "Off", ""
    For i = 0 To gMervLevelCount - 1
        Set L = gMervLevels(i)
        If i < gMervLevel - 1 Or (i = gMervLevel - 1 And gMervPhase = "done") Then
            MervShow L.LevelLight, "Lit", L.ColorName
        ElseIf i = gMervLevel - 1 And gMervPhase = "ready" Then
            MervShow L.LevelLight, "Blinking", L.ColorName
        ElseIf i = gMervLevel - 1 Then
            MervShow L.LevelLight, "Idle", L.ColorName
        Else
            MervShow L.LevelLight, "Off", ""
        End If
    Next
    Set L = MervCurrentLevel
    For i = 0 To UBound(L.Icons)
        If gMervPhase <> "icons" Or i < gMervStep Then
            MervShow L.Icons(i), "Lit", L.ColorName
        ElseIf i = gMervStep Then
            MervShow L.Icons(i), "Blinking", L.ColorName
        Else
            MervShow L.Icons(i), "Idle", L.ColorName
        End If
    Next
End Sub

' ---- Feature win lights ----
Sub FW_Save(d)
    d("FW.Won") = gFWWon : d("FW.Wizard") = gFWWizardCalled      ' arrays are copied
End Sub
Sub FW_Load(d)
    Dim i
    gFWWon = d("FW.Won") : gFWWizardCalled = d("FW.Wizard")
    For i = 0 To gFWCount - 1
        If gFWWon(i) Then MervShow gFWLights(i), "Lit", gFWColors(i) Else MervShow gFWLights(i), "Idle", gFWColors(i)
    Next
End Sub
Sub FW_EndOfBall()                 ' a just-won blink finishes now
    Dim i
    For i = 0 To gFWCount - 1
        If Not gFWLights(i) Is Nothing Then
            If gFWLights(i).TimerEnabled Then FW_JustWonDone i
        End If
    Next
End Sub

' ---- AQI bumpers ----
Sub AQ_Save(d)
    Dim i
    For i = 0 To gAqCount - 1
        d("AQ." & i & ".Level") = gAQ(i).Level
        d("AQ." & i & ".Hits") = gAQ(i).Hits
    Next
End Sub
Sub AQ_Load(d)
    Dim i
    For i = 0 To gAqCount - 1
        gAQ(i).EnterLevel d("AQ." & i & ".Level")
        gAQ(i).Hits = d("AQ." & i & ".Hits")
    Next
End Sub

' ---- IAQ Monitor ----
Sub IAQM_Save(d)
    d("IAQM.Level") = gIAQMLevel
    If gIAQMPhase = "holding" Then d("IAQM.Phase") = "ready" Else d("IAQM.Phase") = gIAQMPhase
End Sub
Sub IAQM_Load(d)
    gIAQMLevel = d("IAQM.Level") : gIAQMPhase = d("IAQM.Phase")
    gIAQMKickMs = 0 : gIAQMSuspenseMs = 0 : kckrIAQMonitor.TimerEnabled = False
    IAQM_Show
End Sub
Sub IAQM_EndOfBall()
    If gIAQMPhase = "celebrate" Then IAQM_NewGame     ' finish the celebration: level 1 again
End Sub

' ---- Skill shot / top lanes ----
Sub SS_Save(d)
    d("SS.Lit") = gSSLit
End Sub
Sub SS_Load(d)
    Dim i, lit : lit = d("SS.Lit")
    For i = 0 To SS_LANES - 1 : gSSLit(i) = lit(i) : Next
    gSSPhase = "lanes" : MusicUpdate
    SkillShotShow                   ' GameStartBall then starts the skill shot
End Sub
Sub SS_EndOfBall()
    swSkillShot1.TimerEnabled = False
    If gSSPhase = "award" Then SkillShotClearLanes : gSSPhase = "lanes" : MusicUpdate
End Sub

' ---- Heat/Cool ----
Sub HC_Save(d)
    d("HC.Loops") = gHCLoops : d("HC.Phase") = gHCPhase          ' "idle" or "waiting"
End Sub
Sub HC_Load(d)
    gHCLoops = d("HC.Loops") : gHCPhase = d("HC.Phase") : MusicUpdate
    trgLoop.TimerEnabled = False
    MervShowList gHCLights, "Off", ""
    HotColdShowLoops
End Sub
Sub HC_EndOfBall()
    If gHCPhase = "running" Or gHCPhase = "celebrate" Then
        If gHCPhase = "running" Then HCLog "ball over - Heat/Cool lost"
        MervShowList gHCLights, "Off", ""
        HotColdEnterIdle                                          ' loops start again
    End If
End Sub
Sub HotColdNewGame()
    MervShowList gHCLights, "Off", ""
    HotColdEnterIdle
End Sub

' ---- Heat Blast ----
Sub HB_Save(d)
    d("HB.Lit") = gHBLit : d("HB.Phase") = gHBPhase              ' "collecting" or "waiting"
End Sub
Sub HB_Load(d)
    Dim i, lit : lit = d("HB.Lit")
    For i = 0 To HB_LIGHTS - 1 : gHBLit(i) = lit(i) : Next
    gHBPhase = d("HB.Phase") : MusicUpdate
    LeftInlane.TimerEnabled = False
    HeatBlastShow
End Sub
Sub HB_EndOfBall()
    If gHBPhase = "running" Or gHBPhase = "celebrate" Then
        If gHBPhase = "running" Then HBLog "ball over - Heat Blast lost"
        HeatBlastClear
        MervShowList gHCLights, "Off", ""
        HeatBlastEnter "collecting"                               ' no partner-mode start here
    End If
End Sub

' ---- Spinner selector ----
Sub Sel_Save(d)
    d("Sel.Choice") = gSelChoice : d("Sel.Spins") = gSelSpins
End Sub
Sub Sel_Load(d)
    gSelSpins = d("Sel.Spins")
    HeatCoolSelectorSet d("Sel.Choice")
End Sub

' ---- UV ----
Sub UV_Save(d)
    d("UV.Stage") = gUVStage : d("UV.Ladder") = gUVLadder : d("UV.Hits") = gUVHits
End Sub
Sub UV_Load(d)
    gUVStage = d("UV.Stage") : gUVLadder = d("UV.Ladder") : gUVHits = d("UV.Hits")
    UV_Show                         ' GameStartBall's UV_NewBall raises the target
End Sub
Sub UV_EndOfBall()
    gUVKickMs = 0 : gUVFlashMs = 0 : gUVSuspenseMs = 0 : gUVKicker = "empty" : gUVHasBall = False
    UV_GlowEnter "off"                                ' UV tube dark again
    kickUV.TimerEnabled = False : dtUV.TimerEnabled = False
End Sub

' ---- Zoning ----
Sub ZN_Save(d)
    d("ZN.Locks") = gZNLocks
    If gZNPhase = "holding" Then d("ZN.Phase") = "lit" Else d("ZN.Phase") = gZNPhase
End Sub
Sub ZN_Load(d)
    gZNLocks = d("ZN.Locks")
    gZNKickMs = 0 : gZNSuspenseMs = 0 : kickZoning.TimerEnabled = False
    ZoningEnter d("ZN.Phase")
End Sub
Sub ZN_EndOfBall()
    If gZNPhase = "multiball" Then ZoningEndMultiball
End Sub

' ---- cheat keys (TEST_MODE) -------------------------------------------------
'   ,  end the current ball (as if it drained; a ball still on the table plays on)
'   .  add a player (same rule as the Start button)
Function GameCheatKey(keycode)
    GameCheatKey = True
    Select Case keycode
        Case KEY_COMMA
            TestLog "GAME end the current ball"
            If GameInPlay() Then
                GameBallDrained
            Else
                TestLog "GAME no ball in play (phase " & gGamePhase & ")"
            End If
        Case KEY_PERIOD
            TestLog "GAME add a player"
            If gGamePhase = "attract" Then
                TestLog "GAME no game running - press Start"
            Else
                GameStartButton
            End If
        Case Else : GameCheatKey = False
    End Select
End Function

Sub GameStatus()
    If gGamePhase = "attract" Then
        TestLog "GAME status: attract (no game)"
    Else
        TestLog "GAME status: " & gGamePhase & ", player " & gCurPlayer & " of " & gPlayers & _
                ", ball " & gBall & " of " & GM_BALLS & ", extra balls " & gExtraBalls(gCurPlayer) & ", balls on table " & BIP
    End If
End Sub

Sub GameLog(msg)
    Debug.Print "GAME: " & msg
End Sub

'##############################################################################
'#  END GAME FLOW
'##############################################################################



'##############################################################################
'#  BALL SAVE  (ltShootAgain + timer object tmrBallSave)
'##############################################################################
'
'  Each new ball gets one ball save. The light comes on as soon as the new
'  ball is served; the countdown starts at the first top-lane switch.
'  An explicit state machine:
'
'    Phase      ltShootAgain                Ends when
'    "waiting"  solid red (ball in the      first swSkillShot switch -> "active"
'               plunger lane, clock not     a drain here is saved too (the light
'               running yet)                  promises it)
'    "active"   solid red; flickers faster  a ball drains -> SAVED: a new ball is
'               and faster in the last         served and auto-plunged, -> "done"
'               BS_FLICKER_MS               BS_TIME_MS runs out -> "done"
'    "done"     off                         next new ball -> "waiting"
'
'  One save per ball: after a save the light goes out and the replacement ball
'  has no save. A saved ball is not a lost ball: same player, same ball number,
'  timed modes keep running, lit lanes stay (no new skill shot). Works for any
'  drain while active, including multiball.
'
'  AUTO-PLUNGE: a saved ball is handed to the AUTO-PLUNGER section, which
'  serves it and fires the Plunger automatically.
'
'  Runs on the Timer object tmrBallSave (a Timer uses .Enabled / .Interval;
'  other objects' built-in timers use .TimerEnabled / .TimerInterval). Cheat key (TEST_MODE):  -  start the save now
'  (then , ends the ball and shows the save).
'##############################################################################

' ---- configuration -----------------------------------------------------------
Const BS_TIME_MS        = 10000     ' ball save length
Const BS_FLICKER_MS     = 3000      ' last part of it: the light flickers out
Const BS_FLICKER_SLOW   = 250       ' flicker on/off time at the start of the flicker ...
Const BS_FLICKER_FAST   = 40        ' ... speeding up to this at the very end
Const BS_COLOR          = "ShootAgainRed"
Const BS_LIT_PCT        = 40        ' ltShootAgain brightness when lit (other lights use MERV_FULL_PCT = 100)
Const BS_TICK_MS        = 20
Const BS_FADE_SOUND     = "aqm_ballsave_fade"   ' subtle 'evaporating' fizz over the flicker; it is
Const BS_SOUND_VOL      = 0.6                   ' BS_FLICKER_MS long and pulses with the light's flicker
Const BS_SAVED_SOUND    = "aqm_ballsave_saved"  ' relief / second chance when a save catches the drain;
Const BS_SAVED_VOL      = 0.8                   ' its lift is timed to the auto-plunge (~1.6 s later)

Sub BallSaveDefineColors()
    MervColor_Add "ShootAgainRed", 255, 0, 0
End Sub

' ---- switch hooks ------------------------------------------------------------
Sub tmrBallSave_Timer()
    BallSaveTick
End Sub
' First lane:  SkillShotLaneHit -> BallSaveLaneHit
' Drains:      Drain_Hit -> BallSaveTry
' New ball:    GameStartBall -> BallSaveNewBall

' ---- state -------------------------------------------------------------------
Dim gBSPhase          ' "waiting", "active", "done"
Dim gBSLeft           ' ms of ball save left while "active"
Dim gBSFlickT, gBSFlickOn
Dim gBSFadePlaying    ' True while the evaporating fizz is playing
Dim gBSLight          ' ltShootAgain (Nothing if missing)

Sub BallSaveStartFeature()
    Dim missing
    BallSaveDefineColors
    Set gBSLight = MervFindLight("ltShootAgain")
    If gBSLight Is Nothing Then missing = missing & MissingLine("ltShootAgain")
    If AqFind("tmrBallSave", False) Is Nothing Then missing = missing & MissingLine("tmrBallSave")
    If missing <> "" Then MsgBox "Ball save objects not found on the table:" & vbCrLf & missing, vbExclamation, "Ball save setup"
    tmrBallSave.Interval = BS_TICK_MS
    tmrBallSave.Enabled = False
    AutoPlungeInit
    BallSaveEnter "done"
End Sub

' ---- phase changes -------------------------------------------------------------
Sub BallSaveEnter(phase)
    gBSPhase = phase
    Select Case phase
        Case "active"
            gBSLeft = BS_TIME_MS : gBSFlickT = 0 : gBSFlickOn = True
            gBSFadePlaying = False
            BSLog "ACTIVE - " & (BS_TIME_MS \ 1000) & " s"
        Case "waiting"
            BSLog "new ball - light on, countdown starts at the first top lane"
        Case "done"
    End Select
    BallSaveShow
    BallSaveTimerCheck
    If gBSLight Is Nothing Then
        BSLog "phase " & phase & " - ltShootAgain NOT FOUND, nothing to show"
    ElseIf phase = "active" Or phase = "waiting" Then
        BSLog "ltShootAgain -> solid " & BS_COLOR & " (state " & gBSLight.State & ", " & GetLightBrightness(gBSLight) & " %)"
    Else
        BSLog "ltShootAgain -> off, black (state " & gBSLight.State & ", " & GetLightBrightness(gBSLight) & " %)"
    End If
End Sub

' ---- events --------------------------------------------------------------------
Sub BallSaveNewBall()
    BallSaveEnter "waiting"
End Sub

Sub BallSaveLaneHit()
    If gBSPhase = "waiting" And GameInPlay() Then BallSaveEnter "active"
End Sub

' A ball drained (BIP already reduced). Returns True if it was saved.
Function BallSaveTry()
    BallSaveTry = False
    If Not GameInPlay() Then Exit Function
    If gBSPhase <> "active" And gBSPhase <> "waiting" Then Exit Function
    BSLog "BALL SAVED - shoot again"
    BallSaveFadeStop                 ' saved before it evaporated: cut the fizz
    PlaySound BS_SAVED_SOUND, 0, BS_SAVED_VOL, 0, 0, 0, 1, 1      ' phew - second chance
    BallSaveEnter "done"
    AutoPlungeServe 1                ' new ball, launched automatically
    BallSaveTry = True
End Function

' End of ball, new game, attract: no save, no auto-plunge
Sub BS_EndOfBall()
    BallSaveFadeStop
    BallSaveEnter "done"
End Sub

Sub BallSaveFadeStop()
    If gBSFadePlaying Then StopSound BS_FADE_SOUND
    gBSFadePlaying = False
End Sub

Function BallSaveActive()
    BallSaveActive = (gBSPhase = "active")
End Function

' ---- timer: countdown, flicker, auto-plunge -----------------------------------------
Sub BallSaveTick()
    Dim period
    If gBSPhase = "active" Then
        gBSLeft = gBSLeft - BS_TICK_MS
        If gBSLeft <= 0 Then
            BSLog "ball save over"
            BallSaveEnter "done"
        ElseIf gBSLeft <= BS_FLICKER_MS Then
            If Not gBSFadePlaying Then                 ' flicker starts: the fizz starts with it
                gBSFadePlaying = True
                PlaySound BS_FADE_SOUND, 0, BS_SOUND_VOL, 0, 0, 0, 1, 1
            End If
            period = BS_FLICKER_FAST + (BS_FLICKER_SLOW - BS_FLICKER_FAST) * gBSLeft / BS_FLICKER_MS
            gBSFlickT = gBSFlickT + BS_TICK_MS
            If gBSFlickT >= period Then gBSFlickT = 0 : gBSFlickOn = Not gBSFlickOn : BallSaveShow
        End If
    End If
    AutoPlungeTick                   ' the auto-plunger shares this timer
    BallSaveTimerCheck
End Sub

' The timer runs only while there is something to count
Sub BallSaveTimerCheck()
    tmrBallSave.Enabled = (gBSPhase = "active") Or AutoPlungeBusy()
End Sub

' ---- display -------------------------------------------------------------------------
Sub BallSaveShow()
    If gBSPhase = "waiting" Or (gBSPhase = "active" And (gBSFlickOn Or gBSLeft > BS_FLICKER_MS)) Then
        If Not gBSLight Is Nothing Then SetLightLook gBSLight, BS_COLOR, "On", BS_LIT_PCT
    Else
        MervShow gBSLight, "Off", BS_COLOR
    End If
End Sub

' ---- cheat keys (TEST_MODE) -------------------------------------------------
'   -  start the ball save now (as if the first top lane was hit)
Function BallSaveCheatKey(keycode)
    BallSaveCheatKey = True
    Select Case keycode
        Case KEY_MINUS
            TestLog "BALLSAVE start now"
            If GameInPlay() Then
                BallSaveEnter "active"
            Else
                TestLog "BALLSAVE no ball in play"
            End If
        Case Else : BallSaveCheatKey = False
    End Select
End Function

Sub BallSaveStatus()
    TestLog "BALLSAVE status: " & gBSPhase & ", " & Round(gBSLeft / 1000, 1) & " s left, auto-plunger " & gAPPhase & " (" & gAPQueue & " queued)"
End Sub

Sub BSLog(msg)
    If MERV_DEBUG Then Debug.Print "BALLSAVE: " & msg
End Sub

'##############################################################################
'#  END BALL SAVE
'##############################################################################



'##############################################################################
'#  AUTO-PLUNGER  (serve a ball to the plunger lane and fire it automatically)
'##############################################################################
'
'  Used by the ball save (1 ball) and by multiball (the extra balls). Balls are
'  queued and launched ONE AT A TIME, so a new ball never rolls into the lane
'  while the plunger is pulled back. An explicit state machine:
'
'    Phase        What happens                              Next
'    "idle"       nothing queued                            AutoPlungeServe n -> "toPlunger"
'    "toPlunger"  a ball was just served, rolling to the     AP_TO_PLUNGER_MS -> "pulling"
'                 plunger
'    "pulling"    Plunger.PullBack                          AP_PULL_MS -> FIRE -> "gap"
'    "gap"        lane clears                               AP_GAP_MS -> next queued ball, or "idle"
'
'  On each fire AutoPlungeFired runs (multiball plays its launch accent there).
'  Ticks on the ball save's timer object tmrBallSave (no extra timer needed).
'##############################################################################

Const AP_TO_PLUNGER_MS = 1200     ' served ball reaches the plunger (was BS_AUTO_DELAY_MS)
Const AP_PULL_MS       = 400      ' pull-back time: longer = stronger launch
Const AP_GAP_MS        = 400      ' after a launch, before the next queued ball is served
Const AP_TICK_MS       = 20       ' = BS_TICK_MS (same timer)

Dim gAPPhase          ' "idle", "toPlunger", "pulling", "gap"
Dim gAPMs             ' ms left in the current phase
Dim gAPQueue          ' balls still to serve + launch

Sub AutoPlungeInit()
    gAPPhase = "idle" : gAPMs = 0 : gAPQueue = 0
End Sub

' Queue n balls to serve and auto-launch
Sub AutoPlungeServe(n)
    If IsEmpty(gAPPhase) Then AutoPlungeInit
    gAPQueue = gAPQueue + n
    APLog n & " ball(s) queued (" & gAPQueue & " waiting)"
    If gAPPhase = "idle" Then AutoPlungeNext
    BallSaveTimerCheck
End Sub

Sub AutoPlungeNext()
    If gAPQueue <= 0 Then gAPPhase = "idle" : Exit Sub
    gAPQueue = gAPQueue - 1
    GameServeBall
    gAPPhase = "toPlunger" : gAPMs = AP_TO_PLUNGER_MS
End Sub

Sub AutoPlungeTick()
    If gAPPhase = "idle" Or IsEmpty(gAPPhase) Then Exit Sub
    gAPMs = gAPMs - AP_TICK_MS
    If gAPMs > 0 Then Exit Sub
    Select Case gAPPhase
        Case "toPlunger"
            Plunger.PullBack
            PlaySound "plungerpull", 0, 1, 0.25, 0.25
            gAPPhase = "pulling" : gAPMs = AP_PULL_MS
        Case "pulling"
            Plunger.Fire
            PlaySound "plunger", 0, 1, 0.25, 0.25
            APLog "launch"
            AutoPlungeFired
            gAPPhase = "gap" : gAPMs = AP_GAP_MS
        Case "gap"
            AutoPlungeNext
    End Select
End Sub

' Something to react to a launch (sounds etc.)
Sub AutoPlungeFired()
    If ZoningPhase() = "multiball" Then PlaySound "aqm_mb_launch", 0, ZN_SOUND_VOL, 0.25, 0, 0, 1, 1
End Sub

Function AutoPlungeBusy()
    AutoPlungeBusy = Not (IsEmpty(gAPPhase) Or gAPPhase = "idle")
End Function

' End of ball / new game / attract: drop anything queued
Sub AP_EndOfBall()
    gAPQueue = 0 : gAPPhase = "idle" : gAPMs = 0
End Sub

Sub APLog(msg)
    If MERV_DEBUG Then Debug.Print "AUTOPLUNGE: " & msg
End Sub

'##############################################################################
'#  END AUTO-PLUNGER
'##############################################################################



'##############################################################################
'#  HIT TARGET FLASH  (dtHotCold1-6 -> ltHotCold1-6, regular play only)
'##############################################################################
'
'  In REGULAR PLAY (Heat/Cool, Humidity and Heat Blast are not using the six target
'  lights), each hit on a dtHotCold target flashes its ltHotCold light RED at full
'  brightness, which then fades down over HTF_MS and goes back to whatever the light
'  was showing before. A second hit during the fade restarts the flash.
'  If a mode takes the lights over mid-fade, the fade simply stops - the mode draws them.
'
'  The light's own timer runs the fade (its _Timer sub is generated at startup), so
'  nothing extra is needed on the table. Called from HotColdTargetSwitch.
'
'  Per light, a tiny state machine:  "idle" --hit--> "fading" --HTF_MS--> "idle" (restored)
'##############################################################################
Const HTF_MS      = 1500                 ' flash -> fully faded
Const HTF_TICK_MS = 20
Const HTF_RED     = 255                  ' flash colour  (R, G, B)
Const HTF_GREEN   = 0
Const HTF_BLUE    = 0

Function HTF_Pairs()                     ' target, its light (index 0..5 = HotColdTargetSwitch's i)
    Dim a(5), i
    For i = 0 To 5 : a(i) = Array("dtHotCold" & (i + 1), "ltHotCold" & (i + 1)) : Next
    HTF_Pairs = a
End Function

' True when no mode owns the Heat/Cool target lights
Function HTF_Regular()
    HTF_Regular = Not (gHCPhase = "running" Or gHCPhase = "celebrate") And Not HeatBlastBusy()
End Function

Dim gHTFLight()      ' light objects (Nothing if missing)
Dim gHTFMs()         ' ms left of the fade, 0 = idle
Dim gHTFSaved()      ' Array(State, Color, IntensityScale) to restore after the fade

Sub HTF_StartFeature()
    Dim pairs, i, n, missing, lt
    pairs = HTF_Pairs() : n = UBound(pairs)
    ReDim gHTFLight(n) : ReDim gHTFMs(n) : ReDim gHTFSaved(n)
    For i = 0 To n
        Set lt = AqFind(pairs(i)(1), False)
        Set gHTFLight(i) = lt
        gHTFMs(i) = 0
        If lt Is Nothing Then
            missing = missing & MissingLine(pairs(i)(1))
        Else
            lt.TimerInterval = HTF_TICK_MS : lt.TimerEnabled = False
            ExecuteGlobal "Sub " & pairs(i)(1) & "_Timer() : HTF_Tick " & i & " : End Sub"
        End If
    Next
    If missing <> "" Then MsgBox "Hit target flash lights not found on the table:" & vbCrLf & missing & vbCrLf & _
        "(set the names in HTF_Pairs)", vbExclamation, "Hit target flash setup"
End Sub

' Called from the target's _Hit (index into HTF_Pairs)
Sub HTF_Flash(i)
    Dim lt
    If Not HTF_Regular() Then Exit Sub
    If Not IsArray(gHTFLight) Then Exit Sub
    If i > UBound(gHTFLight) Then Exit Sub
    Set lt = gHTFLight(i)
    If lt Is Nothing Then Exit Sub
    If gHTFMs(i) = 0 Then gHTFSaved(i) = Array(lt.State, lt.Color, lt.IntensityScale)   ' "idle" -> remember
    lt.Color = RGB(HTF_RED, HTF_GREEN, HTF_BLUE)
    lt.State = 1
    lt.IntensityScale = 1
    gHTFMs(i) = HTF_MS                                            ' -> "fading"
    lt.TimerEnabled = True
End Sub

Sub HTF_Tick(i)
    Dim lt, k
    Set lt = gHTFLight(i)
    If Not HTF_Regular() Then gHTFMs(i) = 0 : lt.TimerEnabled = False : Exit Sub   ' a mode owns the light now
    gHTFMs(i) = gHTFMs(i) - HTF_TICK_MS
    If gHTFMs(i) <= 0 Then                                        ' -> "idle": put the light back
        gHTFMs(i) = 0
        lt.TimerEnabled = False
        lt.Color = gHTFSaved(i)(1)
        lt.IntensityScale = gHTFSaved(i)(2)
        lt.State = gHTFSaved(i)(0)
        Exit Sub
    End If
    k = gHTFMs(i) / HTF_MS                                        ' 1 -> 0
    lt.IntensityScale = k * k                                     ' fast drop, long soft tail
End Sub

'##############################################################################
'#  END HIT TARGET FLASH
'##############################################################################



'##############################################################################
'#  MUSIC  (background loops - one scene at a time)
'##############################################################################
'
'  The scene is worked out from the game and feature phases, highest priority first:
'
'    Scene        plays while                                   track
'    "off"        not in play (attract, ball ended, game over)   - silence -
'    "multiball"  Zoning multiball                               MUS_MULTIBALL
'    "quiet"      a Heat/Cool, Humidity or Heat Blast win is      - silence - (the win sound
'                 celebrating                                     plays on its own)
'    "heatcool"   Heat/Cool mode running                          MUS_HEATCOOL
'    "humidity"   Humidity mode running                           MUS_HUMIDITY
'    "heatblast"  Heat Blast countdown running                    MUS_HEATBLAST
'    "plunger"    a new ball waits in the plunger lane (skill     MUS_PLUNGER
'                 shot not taken yet - ends at the first top lane)
'    "regular"    everything else during play                    one of MusRegularPool(),
'                                                                 picked at random each time
'                                                                 regular play comes back
'                                                                 (never the same one twice
'                                                                 in a row)
'
'  The scene is re-checked (MusicUpdate) whenever the game or a feature changes
'  phase, so no timer is needed. A change stops the old loop and starts the new one
'  from its beginning. Every track is 120 BPM in C, so a hard cut stays in time.
'
'  SETUP: import the aqm_mus_*.wav files in the Sound Manager. They are seamless loops
'  played with PlaySound (loop count -1) - no gap at the loop point, unlike PlayMusic.
'  A track name of "" means silence for that scene (e.g. while it isn't made yet).
'
'  CHEAT KEY (TEST_MODE): F cycles a forced scene - auto -> plunger -> regular ->
'  heatcool -> humidity -> heatblast -> multiball -> off -> auto - to audition tracks.
'##############################################################################

' ---- configuration ---------------------------------------------------------------
Const MUS_PLUNGER   = "aqm_mus_plunger"
Const MUS_HEATCOOL  = "aqm_mus_heatcool"
Const MUS_HUMIDITY  = "aqm_mus_heatcool"    ' stand-in until the Humidity track is made
Const MUS_HEATBLAST = "aqm_mus_heatblast"
Const MUS_MULTIBALL = "aqm_mus_multiball"
Const MUS_VOL       = 0.45                  ' music sits under the sound effects

' Regular-play pool: add or remove tracks here (64 s loops, A + B sections)
Function MusRegularPool()
    MusRegularPool = Array("aqm_mus_regular_1", "aqm_mus_regular_2", "aqm_mus_regular_3", "aqm_mus_regular_4")
End Function

' ---- state -------------------------------------------------------------------------
Dim gMusScene       ' the scene playing now (Empty before the first update)
Dim gMusTrack       ' its track ("" = silence)
Dim gMusForce       ' "" = automatic, otherwise a scene forced by the F cheat key
Dim gMusLastRegular ' the regular track picked last time (not picked again next time)

Function MusicPickRegular()
    Dim pool, i, n
    pool = MusRegularPool() : n = UBound(pool) + 1
    If n = 1 Then MusicPickRegular = pool(0) : Exit Function
    Do
        i = Int(Rnd * n)
    Loop While pool(i) = gMusLastRegular
    gMusLastRegular = pool(i)
    MusicPickRegular = pool(i)
End Function

Function MusicScene()
    If gMusForce <> "" Then MusicScene = gMusForce : Exit Function
    MusicScene = "regular"
    Select Case True
        Case gGamePhase <> "ballinplay"                         : MusicScene = "off"
        Case gZNPhase = "multiball"                             : MusicScene = "multiball"
        Case gHCPhase = "celebrate" Or gHBPhase = "celebrate"   : MusicScene = "quiet"
        Case gHCPhase = "running" And gHCMode = "Humidity"      : MusicScene = "humidity"
        Case gHCPhase = "running"                               : MusicScene = "heatcool"
        Case gHBPhase = "running"                               : MusicScene = "heatblast"
        Case gSSPhase = "skillshot"                             : MusicScene = "plunger"
    End Select
End Function

Function MusicTrack(scene)
    Select Case scene
        Case "plunger"   : MusicTrack = MUS_PLUNGER
        Case "regular"   : MusicTrack = MusicPickRegular()
        Case "heatcool"  : MusicTrack = MUS_HEATCOOL
        Case "humidity"  : MusicTrack = MUS_HUMIDITY
        Case "heatblast" : MusicTrack = MUS_HEATBLAST
        Case "multiball" : MusicTrack = MUS_MULTIBALL
        Case Else        : MusicTrack = ""
    End Select
End Function

' Re-check the scene; switch tracks only if it changed
Sub MusicUpdate()
    Dim scene, trk
    scene = MusicScene()
    If scene = gMusScene Then Exit Sub
    trk = MusicTrack(scene)
    MusLog "scene " & gMusScene & " -> " & scene & "  (" & IIf(trk = "", "silence", trk) & ")"
    gMusScene = scene
    If trk = gMusTrack Then Exit Sub                 ' e.g. Humidity's stand-in = Heat/Cool's track
    If gMusTrack <> "" Then StopSound gMusTrack
    gMusTrack = trk
    If trk <> "" Then PlaySound trk, -1, MUS_VOL, 0, 0, 0, 0, 1
End Sub

Sub MusicStop()
    If gMusTrack <> "" Then StopSound gMusTrack
    gMusTrack = "" : gMusScene = "off"
End Sub

Function IIf(c, a, b)
    If c Then IIf = a Else IIf = b
End Function

' ---- cheat key + status ----------------------------------------------------------
Function MusicCheatKey(keycode)
    Dim order, i
    MusicCheatKey = False
    If keycode <> KEY_F Then Exit Function
    MusicCheatKey = True
    order = Array("", "plunger", "regular", "heatcool", "humidity", "heatblast", "multiball", "off")
    For i = 0 To UBound(order)
        If order(i) = gMusForce Then Exit For
    Next
    gMusForce = order((i + 1) Mod (UBound(order) + 1))
    If gMusForce = "" Then TestLog "MUSIC: automatic" Else TestLog "MUSIC: forced " & gMusForce
    MusicUpdate
End Function

Sub MusicStatus()
    Dim f : If gMusForce = "" Then f = "automatic" Else f = "FORCED"
    TestLog "MUSIC status: scene " & gMusScene & ", track " & IIf(gMusTrack = "", "(silence)", gMusTrack) & " (" & f & ")"
End Sub

Sub MusLog(msg)
    Debug.Print "MUSIC: " & msg
End Sub

'##############################################################################
'#  END MUSIC
'##############################################################################



'##############################################################################
'#  TEST MODE: CHEAT KEY DISPATCH  (switch it on/off with TEST_MODE at the top)
'##############################################################################
' DirectInput key codes used by the cheat keys
Const KEY_2 = 3, KEY_3 = 4, KEY_4 = 5, KEY_6 = 7, KEY_8 = 9
Const KEY_LBRACKET = 26, KEY_RBRACKET = 27
Const KEY_SEMICOLON = 39, KEY_APOSTROPHE = 40, KEY_SLASH = 53
Const KEY_COMMA = 51, KEY_PERIOD = 52, KEY_MINUS = 12
Const KEY_0 = 11, KEY_7 = 8, KEY_9 = 10, KEY_O = 24
Const KEY_W = 17, KEY_E = 18, KEY_R = 19, KEY_Y = 21, KEY_U = 22, KEY_I = 23, KEY_P = 25
Const KEY_A = 30, KEY_S = 31, KEY_D = 32, KEY_F = 33, KEY_G = 34, KEY_H = 35, KEY_J = 36, KEY_K = 37, KEY_L = 38
Const KEY_X = 45, KEY_C = 46, KEY_V = 47, KEY_B = 48, KEY_N = 49, KEY_M = 50

' Called from Table1_KeyDown for every key press
Sub CheatKey(keycode)
    If Not TEST_MODE Then Exit Sub
    On Error Resume Next                ' a feature that failed to start must not break the keyboard
    CheatKeyDispatch keycode
    If Err.Number <> 0 Then TestLog "cheat key " & keycode & " failed: " & Err.Description
    Err.Clear
    On Error GoTo 0
End Sub

' Each feature handles its own keys and returns True if the key was one of them
Sub CheatKeyDispatch(keycode)
    If keycode = KEY_P Then CheatStatusAll : Exit Sub
    If GameCheatKey(keycode) Then Exit Sub
    If BallSaveCheatKey(keycode) Then Exit Sub
    If MervCheatKey(keycode) Then Exit Sub
    If SkillShotCheatKey(keycode) Then Exit Sub
    If HotColdCheatKey(keycode) Then Exit Sub
    If HeatBlastCheatKey(keycode) Then Exit Sub
    If HeatCoolSelectorCheatKey(keycode) Then Exit Sub
    If UV_CheatKey(keycode) Then Exit Sub
    If AQ_CheatKey(keycode) Then Exit Sub
    If ZoningCheatKey(keycode) Then Exit Sub
    If MusicCheatKey(keycode) Then Exit Sub
End Sub

Sub CheatStatusAll()
    GameStatus
    BallSaveStatus
    FeatureWinsStatus
    MervStatus
    SkillShotStatus
    HotColdStatus
    HeatBlastStatus
    HeatCoolSelectorStatus
    UV_Status
    AQ_Status
    ZoningStatus
    MusicStatus
End Sub

Sub TestLog(msg)
    Debug.Print "TEST: " & msg
End Sub

'##############################################################################
'#  END TEST MODE
'##############################################################################



' Each feature starts on its own: if one fails, the others still start and a
' pop-up names the feature and the error. MERV goes first - it creates the
' colour palette the other features use.
Sub Table1_Init
    StartFeature "ScoreStartFeature"       ' score table (first: every feature can score)
    StartFeature "MervStartFeature"        ' MERV progression
    StartFeature "FeatureWinsStartFeature" ' feature win lights (before any feature can win)
    StartFeature "AQ_StartFeature"         ' AQI jet bumpers
    StartFeature "IAQM_StartFeature"       ' IAQ Monitor levels (resets bumpers to Good)
    StartFeature "SkillShotStartFeature"   ' top lanes / skill shot
    StartFeature "HotColdInit"             ' Heat/Cool thermostat mode
    StartFeature "HeatBlastStartFeature"   ' Heat Blast (after Heat/Cool: shares its lights)
    StartFeature "HTF_StartFeature"        ' red flash on dtHotCold hits in regular play
    StartFeature "HeatCoolSelectorStartFeature"  ' spHeatCool: Thermostat / Humidifier
    StartFeature "UV_StartFeature"         ' UV: drop target ladder + mystery draw
    StartFeature "ZoningStartFeature"      ' Zoning lock + multiball
    StartFeature "BallSaveStartFeature"    ' ball save + auto-plunge (ltShootAgain, tmrBallSave)
    StartFeature "GameStartFeature"        ' game flow LAST: goes to attract mode
End Sub

Sub MervStartFeature()
    MervInit
    MervNewGame
End Sub

Sub AQ_StartFeature()
    AQ_Init
    AQ_SetLevelAll AQ_GOOD         ' every bumper starts green with "Good" lit
End Sub

Sub SkillShotStartFeature()
    SkillShotInit
    SkillShotStartGame             ' lanes dark + first skill shot
End Sub

Sub StartFeature(subName)
    Dim f
    On Error Resume Next
    Set f = GetRef(subName)
    Call f()
    If Err.Number <> 0 Then
        MsgBox subName & " failed to start:" & vbCrLf & Err.Description & "  (error " & Err.Number & ")", vbExclamation, "Table setup"
    End If
    Err.Clear
    On Error GoTo 0
End Sub








Sub Table1_KeyDown(ByVal keycode)

	If keycode = StartGameKey Then GameStartButton   ' new game / add a player

	If keycode = PlungerKey Then
		Plunger.PullBack
		PlaySound "plungerpull",0,1,0.25,0.25
	End If

	If keycode = LeftFlipperKey Then
		LeftFlipper.RotateToEnd
		PlaySound "fx_flipperup", 0, .67, -0.05, 0.05
		If GameInPlay() Then
			SkillShotRotate -1  ' skill shot lanes rotate left
			HeatBlastRotate -1  ' Heat Blast lights shift left
		End If
	End If
    
	If keycode = RightFlipperKey Then
		RightFlipper.RotateToEnd
		PlaySound "fx_flipperup", 0, .67, 0.05, 0.05
		If GameInPlay() Then
			SkillShotRotate 1   ' skill shot lanes rotate right
			HeatBlastRotate 1   ' Heat Blast lights shift right
		End If
	End If
    
	If keycode = LeftTiltKey Then
		Nudge 90, 2
	End If
    
	If keycode = RightTiltKey Then
		Nudge 270, 2
	End If
    
	If keycode = CenterTiltKey Then
		Nudge 0, 2
	End If

	CheatKey keycode            ' test-mode cheat keys (do nothing when TEST_MODE = False)
    
End Sub

Sub Table1_KeyUp(ByVal keycode)

	If keycode = PlungerKey Then
		Plunger.Fire
		PlaySound "plunger",0,1,0.25,0.25
	End If
    
	If keycode = LeftFlipperKey Then
		LeftFlipper.RotateToStart
		PlaySound "fx_flipperdown", 0, 1, -0.05, 0.05
	End If
    
	If keycode = RightFlipperKey Then
		RightFlipper.RotateToStart
		PlaySound "fx_flipperdown", 0, 1, 0.05, 0.05
	End If

End Sub

Sub Drain_Hit()
	PlaySound "drain",0,1,0,0.25
	Drain.DestroyBall
	BIP = BIP - 1
	If BallSaveTry() Then Exit Sub   ' ball save active: new ball served + auto-plunged
	ZoningOnDrain               ' ends multiball when one ball is left
	If BIP <= 0 Then
		BIP = 0
		GameBallDrained         ' last ball gone: end of this player's ball (game flow)
	End If
End Sub

Sub Drain_Timer()
	GameNextBall                ' the pause after a drain is over
End Sub

Dim BIP
BIP = 0

' No ball at table load any more: press Start (game flow serves the balls)

Sub Bumper1_Hit
	ScoreEvent "LegacySwitch"
	PlaySound "fx_bumper4"
	B1L1.State = 1:B1L2. State = 1
	Me.TimerEnabled = 1
End Sub

Sub Bumper1_Timer
	B1L1.State = 0:B1L2. State = 0
	Me.Timerenabled = 0
End Sub

Sub Bumper2_Hit
	ScoreEvent "LegacySwitch"
	PlaySound "fx_bumper4"
	B2L1.State = 1:B2L2. State = 1
	Me.TimerEnabled = 1
End Sub

Sub Bumper2_Timer
	B2L1.State = 0:B2L2. State = 0
	Me.Timerenabled = 0
End Sub	

Sub Bumper3_Hit
	ScoreEvent "LegacySwitch"
	PlaySound "fx_bumper4"
	B3L1.State = 1:B3L2. State = 1
	Me.TimerEnabled = 1
End Sub

Sub Bumper3_Timer
	B3L1.State = 0:B3L2. State = 0
	Me.Timerenabled = 0
End Sub

Sub Bumper4_Hit
	ScoreEvent "LegacySwitch"
	PlaySound "fx_bumper4"
	B4L1.State = 1:B4L2. State = 1
	Me.TimerEnabled = 1
End Sub

Sub Bumper4_Timer
	B4L1.State = 0:B4L2. State = 0
	Me.Timerenabled = 0
End Sub

Sub Bumper5_Hit
	ScoreEvent "LegacySwitch"
	PlaySound "fx_bumper4"
	B5L1.State = 1:B5L2. State = 1
	Me.TimerEnabled = 1
End Sub

Sub Bumper5_Timer
	B5L1.State = 0:B5L2. State = 0
	Me.Timerenabled = 0
End Sub








'****Targets
Sub sw1_Hit
	ScoreEvent "LegacySwitch"
	ToggleLightByName "L1"        ' safe if the light was removed from the table
	Me.TimerEnabled = 1
End Sub

Sub sw1_Timer
	sw1.isDropped=0
	Me.TimerEnabled = 0
End Sub

Sub sw2_Hit
	ScoreEvent "LegacySwitch"
	ToggleLightByName "L2"        ' safe if the light was removed from the table
	Me.TimerEnabled = 1
End Sub

Sub sw2_Timer
	sw2.isDropped=0
	Me.TimerEnabled = 0
End Sub

Sub sw3_Hit
	ScoreEvent "LegacySwitch"
	ToggleLightByName "L3"        ' safe if the light was removed from the table
	ME.TimerEnabled = 1
End Sub

Sub sw3_Timer
	sw3.isDropped = 0
	Me.TimerEnabled = 0
End Sub

Sub sw11_Hit
	ScoreEvent "LegacySwitch"
	ToggleLightByName "L11"        ' safe if the light was removed from the table
End Sub


Sub sw12_Hit
	ScoreEvent "LegacySwitch"
	ToggleLightByName "L12"        ' safe if the light was removed from the table
End Sub


Sub sw13_Hit
	ScoreEvent "LegacySwitch"
	ToggleLightByName "L13"        ' safe if the light was removed from the table
End Sub

'*****GI Lights On
dim xx

GIAllOn                         ' safe if the GI collection was removed

Sub GIAllOn()
    Dim c, x
    On Error Resume Next
    Set c = Eval("GI")
    If Err.Number = 0 And IsObject(c) Then
        For Each x In c
            x.State = 1
        Next
    End If
    Err.Clear
    On Error GoTo 0
End Sub

'**********Sling Shot Animations
' Rstep and Lstep  are the variables that increment the animation
'****************
Dim RStep, Lstep

Sub RightSlingShot_Slingshot
    ScoreEvent "Slingshot"
    PlaySound "left_slingshot", 0, 1, 0.05, 0.05
    RSling.Visible = 0
    RSling1.Visible = 1
    sling1.TransZ = -20
    RStep = 0
    RightSlingShot.TimerEnabled = 1
	SetLightsByName Array("gi1", "gi2"), 0
End Sub

Sub RightSlingShot_Timer
    Select Case RStep
        Case 3:RSLing1.Visible = 0:RSLing2.Visible = 1:sling1.TransZ = -10
        Case 4:RSLing2.Visible = 0:RSLing.Visible = 1:sling1.TransZ = 0:RightSlingShot.TimerEnabled = 0:SetLightsByName Array("gi1", "gi2"), 1
    End Select
    RStep = RStep + 1
End Sub

Sub LeftSlingShot_Slingshot
    ScoreEvent "Slingshot"
    PlaySound "right_slingshot",0,1,-0.05,0.05
    LSling.Visible = 0
    LSling1.Visible = 1
    sling2.TransZ = -20
    LStep = 0
    LeftSlingShot.TimerEnabled = 1
	SetLightsByName Array("gi3", "gi4"), 0
End Sub

Sub LeftSlingShot_Timer
    Select Case LStep
        Case 3:LSLing1.Visible = 0:LSLing2.Visible = 1:sling2.TransZ = -10
        Case 4:LSLing2.Visible = 0:LSLing.Visible = 1:sling2.TransZ = 0:LeftSlingShot.TimerEnabled = 0:SetLightsByName Array("gi3", "gi4"), 1
    End Select
    LStep = LStep + 1
End Sub



' *********************************************************************
'  Safe light helpers for the older table code: objects that no longer
'  exist on the table are simply skipped instead of raising errors.
' *********************************************************************
Sub ToggleLightByName(lightName)
    Dim lt : Set lt = AqFind(lightName, False)
    If lt Is Nothing Then Exit Sub
    If lt.State = 1 Then lt.State = 0 Else lt.State = 1
End Sub

Sub SetLightsByName(names, st)
    Dim n, lt
    For Each n In names
        Set lt = AqFind(n, False)
        If Not lt Is Nothing Then lt.State = st
    Next
End Sub

' *********************************************************************
'                      Supporting Ball & Sound Functions
' *********************************************************************

Function Vol(ball) ' Calculates the Volume of the sound based on the ball speed
    Vol = Csng(BallVel(ball) ^2 / 2000)
End Function

Function Pan(ball) ' Calculates the pan for a ball based on the X position on the table. "table1" is the name of the table
    Dim tmp
    tmp = ball.x * 2 / table1.width-1
    If tmp > 0 Then
        Pan = Csng(tmp ^10)
    Else
        Pan = Csng(-((- tmp) ^10) )
    End If
End Function

Function Pitch(ball) ' Calculates the pitch of the sound based on the ball speed
    Pitch = BallVel(ball) * 20
End Function

Function BallVel(ball) 'Calculates the ball speed
    BallVel = INT(SQR((ball.VelX ^2) + (ball.VelY ^2) ) )
End Function

'*****************************************
'      JP's VP10 Rolling Sounds
'*****************************************

Const tnob = 5 ' total number of balls
ReDim rolling(tnob)
InitRolling

Sub InitRolling
    Dim i
    For i = 0 to tnob
        rolling(i) = False
    Next
End Sub

Sub RollingTimer_Timer()
    Dim BOT, b
    BOT = GetBalls

	' stop the sound of deleted balls
    For b = UBound(BOT) + 1 to tnob
        rolling(b) = False
        StopSound("fx_ballrolling" & b)
    Next

	' exit the sub if no balls on the table
    If UBound(BOT) = -1 Then Exit Sub

	' play the rolling sound for each ball
    For b = 0 to UBound(BOT)
        If BallVel(BOT(b) ) > 1 AND BOT(b).z < 30 Then
            rolling(b) = True
            PlaySound("fx_ballrolling" & b), -1, Vol(BOT(b) ), Pan(BOT(b) ), 0, Pitch(BOT(b) ), 1, 0
        Else
            If rolling(b) = True Then
                StopSound("fx_ballrolling" & b)
                rolling(b) = False
            End If
        End If
    Next
End Sub

'**********************
' Ball Collision Sound
'**********************

Sub OnBallBallCollision(ball1, ball2, velocity)
	PlaySound("fx_collide"), 0, Csng(velocity) ^2 / 2000, Pan(ball1), 0, Pitch(ball1), 0, 0
End Sub



'************************************
' What you need to add to your table
'************************************

' a timer called RollingTimer. With a fast interval, like 10
' one collision sound, in this script is called fx_collide
' as many sound files as max number of balls, with names ending with 0, 1, 2, 3, etc
' for ex. as used in this script: fx_ballrolling0, fx_ballrolling1, fx_ballrolling2, fx_ballrolling3, etc


'******************************************
' Explanation of the rolling sound routine
'******************************************

' sounds are played based on the ball speed and position

' the routine checks first for deleted balls and stops the rolling sound.

' The For loop goes through all the balls on the table and checks for the ball speed and 
' if the ball is on the table (height lower than 30) then then it plays the sound
' otherwise the sound is stopped, like when the ball has stopped or is on a ramp or flying.

' The sound is played using the VOL, PAN and PITCH functions, so the volume and pitch of the sound
' will change according to the ball speed, and the PAN function will change the stereo position according
' to the position of the ball on the table.


'**************************************
' Explanation of the collision routine
'**************************************

' The collision is built in VP.
' You only need to add a Sub OnBallBallCollision(ball1, ball2, velocity) and when two balls collide they 
' will call this routine. What you add in the sub is up to you. As an example is a simple Playsound with volume and paning
' depending of the speed of the collision.


Sub Pins_Hit (idx)
	PlaySound "pinhit_low", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 0, 0
End Sub

Sub Targets_Hit (idx)
	PlaySound "target", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 0, 0
End Sub

Sub Metals_Thin_Hit (idx)
	PlaySound "metalhit_thin", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
End Sub

Sub Metals_Medium_Hit (idx)
	PlaySound "metalhit_medium", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
End Sub

Sub Metals2_Hit (idx)
	PlaySound "metalhit2", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
End Sub

Sub Gates_Hit (idx)
	PlaySound "gate4", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
End Sub

' spMAC: the MAC spinner - a sparkle-bell 'ting' every revolution
Const SPMAC_SOUND     = "aqm_spin_sparkle"
Const SPMAC_SOUND_VOL = 0.8
Sub spMAC_Spin()
    Dim pn : pn = 0
    ScoreEvent "Spinner"
    On Error Resume Next
    pn = AqPan(spMAC.X)
    On Error GoTo 0
    PlaySound SPMAC_SOUND, 0, SPMAC_SOUND_VOL, pn, 0, 0, 1, 1
End Sub

Sub Spinner_Spin
	ScoreEvent "Spinner"
	PlaySound "fx_spinner",0,.25,0,0.25
End Sub

Sub Rubbers_Hit(idx)
 	dim finalspeed
  	finalspeed=SQR(activeball.velx * activeball.velx + activeball.vely * activeball.vely)
 	If finalspeed > 20 then 
		PlaySound "fx_rubber2", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
	End if
	If finalspeed >= 6 AND finalspeed <= 20 then
 		RandomSoundRubber()
 	End If
End Sub

Sub Posts_Hit(idx)
 	dim finalspeed
  	finalspeed=SQR(activeball.velx * activeball.velx + activeball.vely * activeball.vely)
 	If finalspeed > 16 then 
		PlaySound "fx_rubber2", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
	End if
	If finalspeed >= 6 AND finalspeed <= 16 then
 		RandomSoundRubber()
 	End If
End Sub

Sub RandomSoundRubber()
	Select Case Int(Rnd*3)+1
		Case 1 : PlaySound "rubber_hit_1", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
		Case 2 : PlaySound "rubber_hit_2", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
		Case 3 : PlaySound "rubber_hit_3", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
	End Select
End Sub

Sub LeftFlipper_Collide(parm)
 	RandomSoundFlipper()
End Sub

Sub RightFlipper_Collide(parm)
 	RandomSoundFlipper()
End Sub

Sub RandomSoundFlipper()
	Select Case Int(Rnd*3)+1
		Case 1 : PlaySound "flip_hit_1", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
		Case 2 : PlaySound "flip_hit_2", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
		Case 3 : PlaySound "flip_hit_3", 0, Vol(ActiveBall), Pan(ActiveBall), 0, Pitch(ActiveBall), 1, 0
	End Select
End Sub
