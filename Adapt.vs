-- ADAPT optimized build (.adapt)
-- Performance changes:
--   * Removed injected unconditional console spam.
--   * Reduced anti-lag scan burst size to avoid frame-time spikes.
--   * Yielded large visual scans more frequently.
--   * Throttled idle auto-steal polling slightly.

-- Layout:
--   1. Bootstrap and shared runtime
--   2. Intro audio, font helpers, and the steal-bar HUD
--   3. Plot synchronization, stealing, carry, and movement controllers
--   4. Character physics, ragdoll recovery, anti-lag, and visual effects
--   5. Sky presets, avatar skins, and settings persistence
--   6. Targeting, bat controllers, counters, and ESP
--   7. Main interface, settings widgets, mobile controls, and Safe Mode
--   8. Save/reset UI and animation-pack hooks
--
-- The original build is kept as one entry-point script because its feature blocks
-- share local state and upvalues. Section labels below are comments only.

-- Adapt Volt (Luarmor auth removed)
local colors = nil
local Lighting = game:GetService("Lighting")
-- Main entry point; feature blocks share state through outer locals.
local function _AdaptMain()
  local Players, UserInputService, TweenService, RunService, Stats, localPlayer, playerGui, themePresets, introSongs
  local adaptIntroSongIndex, playIntroMusic, playChainSpearAudio, font, loadCustomFont, normalStealSettings, autoStealSettings, autoStealRuntime, movementSpeedSettings, adaptSafeModeEnabled
  local combatSettings, visualSettings, autoSaveSettings, saveAdaptSettings, dropControllerState, laggerState, featureConnections, autoTeleportState, tpMode, dropMode
  local color, adaptStealBarScale, updateStealBarScale, frame, stealController, refreshAnimalCache, syncStealMode, stopAllStealAutomation, autoPathState, flag14
  local setInfiniteJumpEnabled, ragdollRecoveryState, startRagdollRecovery, stopRagdollRecovery, Lighting_, connection, tbl33, tbl34, flag15, tbl35
  local n31, n32, adaptAntiLagHiddenObstacleVolume, startAntiLag, adaptSetHardHitRange, adaptSetPerfectHitRange
  local adaptStartTpBatV3, adaptStopTpBatV3, adaptStartTpBatV4, adaptStopTpBatV4
  local adaptStartPerfectHit, adaptStopPerfectHit

  do
    do
      local flag16, now2, connection2, n33, tbl36, tbl37, fn38, uiStroke, textLabel, tween
      local fn39, fn40, fn41, fn42

      do
        local tbl38, color2, v78, color3, uiScale, frame2

        do
          do
            do
              -- Bootstrap: duplicate-load guard, compatibility flags, and services.
              if _G._AdaptVoltRunning then
                warn("[Adapt Volt] Already loaded. Rejoin before running it again.")
                return
              end
              _G._AdaptVoltRunning = true
              _G._AdaptVoltCompatibility = true

              _G._AdaptVoltHiddenPropertyDisabled = function(arg, arg2, arg3)
                if type(sethiddenproperty) == "function" then
                  return sethiddenproperty(arg, arg2, arg3)
                end
              end

              _G._AdaptIntroEnabled = true
              _G._AdaptAntiDropEnabled = false
              print("[Adapt Volt] Compatibility profile enabled: Anti-Drop is disabled; supported hidden physics writes are enabled.")
              _G._AdaptBootSaveSession = {}
              _G._AdaptSaveSession = _G._AdaptBootSaveSession
              _G._AdaptMobileButtons = true
              _G._AdaptExecutionCount = (tonumber(_G._AdaptExecutionCount) or 0) + 1

              do
                local flag17 = _G._AdaptExecutionCount >= 2
                Players = game:GetService("Players")
                UserInputService = game:GetService("UserInputService")
                TweenService = game:GetService("TweenService")
                RunService = game:GetService("RunService")
                Stats = game:GetService("Stats")
                localPlayer = Players.LocalPlayer
                playerGui = localPlayer:WaitForChild("PlayerGui")

                if flag17 then
                  do
                    local adaptDoubleLoadWarning = playerGui:FindFirstChild("AdaptDoubleLoadWarning")

                    if adaptDoubleLoadWarning then
                      adaptDoubleLoadWarning:Destroy()
                    end
                  end

                  local instance = Instance.new("ScreenGui")
                  instance.Name = "AdaptDoubleLoadWarning"
                  instance.ResetOnSpawn = false
                  instance.IgnoreGuiInset = true
                  instance.DisplayOrder = 10000
                  instance.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                  instance.Parent = playerGui
                  local instance2 = Instance.new("TextLabel")
                  instance2.Name = "Message"
                  instance2.AnchorPoint = Vector2.new(0.5, 0.5)
                  instance2.Position = UDim2.fromScale(0.5, 0.5)
                  instance2.Size = UDim2.new(0.9, 0, 0, 50)
                  instance2.BackgroundTransparency = 1
                  instance2.Text = "you loaded the script 2 times, the script will be bugged"
                  instance2.TextColor3 = Color3.fromRGB(240, 45, 45)
                  instance2.TextStrokeColor3 = Color3.fromRGB(70, 0, 0)
                  instance2.TextStrokeTransparency = 0.15
                  instance2.Font = Enum.Font.GothamBlack
                  instance2.TextSize = UserInputService.TouchEnabled and 20 or 24
                  instance2.TextWrapped = true
                  instance2.TextXAlignment = Enum.TextXAlignment.Center
                  instance2.TextYAlignment = Enum.TextYAlignment.Center
                  instance2.ZIndex = 10001
                  instance2.Parent = instance
                end
              end
            end

            if _G._AdaptSpeedControllerConn then
              pcall(function()
                _G._AdaptSpeedControllerConn:Disconnect()
              end)
            end

            _G._AdaptSpeedControllerConn = nil
            themePresets = {}

            do
              local tbl39 = {
                name = "PURPLE",
                accent = Color3.fromRGB(150, 101, 255),
                accentDark = Color3.fromRGB(104, 55, 210),
              }

              local tbl40 = {
                name = "BLUE",
                accent = Color3.fromRGB(58, 128, 245),
                accentDark = Color3.fromRGB(30, 82, 170),
              }

              local tbl41 = {
                name = "RED",
                accent = Color3.fromRGB(230, 42, 57),
                accentDark = Color3.fromRGB(155, 24, 40),
              }

              local tbl42 = {
                name = "PINK",
                accent = Color3.fromRGB(255, 105, 180),
                accentDark = Color3.fromRGB(190, 65, 145),
              }

              local tbl43 = {
                name = "YELLOW",
                accent = Color3.fromRGB(255, 214, 0),
                accentDark = Color3.fromRGB(200, 160, 0),
              }

              local tbl44 = {
                name = "GREY",
                accent = Color3.fromRGB(42, 42, 46),
                accentDark = Color3.fromRGB(28, 28, 32),
              }

              local tbl45 = {
                name = "WHITE",
                accent = Color3.fromRGB(255, 255, 255),
                accentDark = Color3.fromRGB(200, 210, 210),
              }

              local tbl46 = {
                name = "FOREST",
                accent = Color3.fromRGB(46, 139, 87),
                accentDark = Color3.fromRGB(34, 70, 45),
              }

              themePresets[1] = tbl39
              themePresets[2] = tbl40
              themePresets[3] = tbl41
              themePresets[4] = tbl42
              themePresets[5] = tbl43
              themePresets[6] = tbl44
              themePresets[7] = tbl45
              themePresets[8] = tbl46
            end
          end

          do
            -- Intro song catalog and playback helpers.
            introSongs = {
              {
                name = "Song 1",
                url = "https://files.catbox.moe/gm9wuu.mp3",
                cover = "rbxthumb://type=Asset&id=86103485431123&w=420&h=420",
              },
              {
                name = "Song 2",
                url = "https://files.catbox.moe/4fjhdy.mp3",
                cover = "rbxthumb://type=Asset&id=115168375440446&w=420&h=420",
              },
              {
                name = "Song 3",
                url = "https://files.catbox.moe/s2epvz.mp3",
                cover = "rbxthumb://type=Asset&id=119640313536275&w=420&h=420",
              },
              {
                name = "Song 4",
                url = "https://files.catbox.moe/yd8wst.mp3",
                cover = "rbxthumb://type=Asset&id=128076226146682&w=420&h=420",
              },
              {
                name = "Song 5",
                url = "https://files.catbox.moe/y2npwy.mp3",
                cover = "rbxthumb://type=Asset&id=129638978079711&w=420&h=420",
              },
              {
                name = "Song 6",
                url = "https://files.catbox.moe/s7wuzb.mp3",
                cover = "rbxthumb://type=Asset&id=106003436039570&w=420&h=420",
              },
              {
                name = "Song 7",
                url = "https://files.catbox.moe/n52dvv.mp3",
                cover = "rbxthumb://type=Asset&id=101703838295262&w=420&h=420",
              },
              {
                name = "Song 8",
                url = "https://files.catbox.moe/p5mvim.mp3",
                cover = "rbxthumb://type=Asset&id=112003973514134&w=420&h=420",
              },
              {
                name = "Song 9",
                url = "https://files.catbox.moe/xfihnx.mp3",
                cover = "rbxthumb://type=Asset&id=123579863939760&w=420&h=420",
              },
              {
                name = "Song 10",
                url = "https://files.catbox.moe/byk07p.mp3",
                cover = "rbxthumb://type=Asset&id=121860015578133&w=420&h=420",
              },
            }

            adaptIntroSongIndex = #introSongs

            playIntroMusic = function(arg)
              if #introSongs ~= 0 then
                if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then
                  warn("[Adapt] Intro music is unavailable: this executor does not support custom assets.")
                  return
                end

                task.spawn(function()
                  local ok, result = pcall(function()
                    local clamp = math.clamp
                    local floor2 = math.floor
                    local num = tonumber(_G._AdaptIntroSongIndex) or 1
                    local n34 = #introSongs
                    local v79 = introSongs[clamp(floor2(num), 1, n34)]
                    local str9 = "AdaptIntroMusic_" .. (v79.cacheFile or v79.url:match("/([^/]+)$") or "song.mp3"):gsub("[^%w%._%-]", "_")

                    if type(isfile) ~= "function" or not isfile(str9) then
                      writefile(str9, game:HttpGet(v79.url))
                    end

                    local sound = Instance.new("Sound")
                    sound.Name = "AdaptIntroMusic"
                    sound.SoundId = getcustomasset(str9)
                    sound.Volume = 0.7
                    sound.Looped = false
                    sound.Parent = game:GetService("SoundService")
                    sound.TimePosition = tonumber(v79.startTime) or 0
                    sound:Play()
                    if arg and arg(sound) == false then
                      sound:Destroy()
                      return
                    end
                    task.wait(6)
                    if not sound.Parent then
                      return
                    end
                    local tween2 = TweenService:Create(sound, TweenInfo.new(0.5, Enum.EasingStyle.Linear), { Volume = 0 })
                    tween2:Play()
                    tween2.Completed:Wait()
                    sound:Destroy()
                  end)

                  if not ok then
                    warn("[Adapt] Could not play intro music:", result)
                  end
                end)

                return
              end

              do
                return
              end
            end

            playChainSpearAudio = function(arg)
              local flag17 = type(writefile) ~= "function"
              local flag18

              if flag17 then
                flag18 = flag17
              else
                flag18 = type(getcustomasset) ~= "function"
              end

              if flag18 then
                warn("[Adapt] Chain-spear audio is unavailable: this executor does not support custom assets.")
                return
              end

              task.spawn(function()
                local ok, result = pcall(function()
                  if type(isfile) ~= "function" or not isfile("AdaptChainSpear_k19260.mp3") then
                    writefile("AdaptChainSpear_k19260.mp3", game:HttpGet("https://files.catbox.moe/k19260.mp3"))
                  end

                  local SoundService = game:GetService("SoundService")

                  for _, child in ipairs(SoundService:GetChildren()) do
                    if child:IsA("Sound") and child.Name == "AdaptChainSpearSound" then
                      child:Destroy()
                    end
                  end

                  local instance = Instance.new("Sound")
                  instance.Name = "AdaptChainSpearSound"
                  instance.SoundId = getcustomasset("AdaptChainSpear_k19260.mp3")
                  instance.Volume = 0
                  instance.Looped = true
                  instance.Parent = SoundService
                  instance:Play()
                  if arg and arg(instance) == false then
                    instance:Destroy()
                    return
                  end
                  TweenService:Create(instance, TweenInfo.new(0.4, Enum.EasingStyle.Linear), { Volume = 1.25 }):Play()
                end)

                if not ok then
                  warn("[Adapt] Could not play chain-spear audio:", result)
                end
              end)
            end

            -- Font mode and text styling.
            font = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
            _G._AdaptFontMode = _G._AdaptFontMode == "PIXEL" and "PIXEL" or "DEFAULT"

            _G._AdaptApplyFontMode = function(arg)
              local function fn43(arg2)
                if not (arg2:IsA("TextLabel") or arg2:IsA("TextButton") or arg2:IsA("TextBox")) then
                  return
                end

                if arg2:GetAttribute("_AdaptForceGothamBlack") then
                  pcall(function()
                    arg2.Font = Enum.Font.GothamBlack
                  end)

                  return
                end

                if _G._AdaptFontMode == "PIXEL" then
                  if not _G._AdaptBoldPixelFont then
                    pcall(function()
                      local font2 = Font.fromEnum(Enum.Font.Arcade)
                      _G._AdaptBoldPixelFont = Font.new(font2.Family, Enum.FontWeight.Bold, font2.Style)
                    end)
                  end

                  if _G._AdaptBoldPixelFont then
                    pcall(function()
                      arg2.FontFace = _G._AdaptBoldPixelFont
                    end)
                  else
                    pcall(function()
                      arg2.Font = Enum.Font.Arcade
                    end)
                  end

                  if arg2:GetAttribute("_AdaptFontOriginalStrokeTransparency") == nil then
                    arg2:SetAttribute("_AdaptFontOriginalStrokeTransparency", arg2.TextStrokeTransparency)
                    arg2:SetAttribute("_AdaptFontOriginalStrokeColor", arg2.TextStrokeColor3)
                  end

                  pcall(function()
                    arg2.TextStrokeTransparency = 1
                  end)
                else
                  pcall(function()
                    arg2.FontFace = font
                  end)

                  local attribute = arg2:GetAttribute("_AdaptFontOriginalFont")
                  local attribute2 = arg2:GetAttribute("_AdaptFontOriginalStrokeColor")

                  if attribute ~= nil then
                    pcall(function()
                      arg2.TextStrokeTransparency = attribute
                      arg2.TextStrokeColor3 = attribute2
                    end)

                    arg2:SetAttribute("_AdaptFontOriginalStrokeTransparency", nil)
                    arg2:SetAttribute("_AdaptFontOriginalStrokeColor", nil)
                  end
                end
              end

              if arg then
                fn43(arg)

                for _, descendant in ipairs(arg:GetDescendants()) do
                  fn43(descendant)
                end

                return
              end

              local v79 = localPlayer:FindFirstChild("Backpack")

              if v79 then
                for _, descendant in ipairs(v79:GetDescendants()) do
                  fn43(descendant)
                end
              end

              local character = localPlayer.Character

              if character then
                for _, descendant in ipairs(character:GetDescendants()) do
                  fn43(descendant)
                end
              end
            end

            do
              local flag17 = false

              loadCustomFont = function()
                if _G._AdaptVoltCompatibility then
                  return
                end

                if flag17 then
                  return
                end
                flag17 = true

                task.spawn(function()
                  pcall(function()
                    if not (isfile and writefile and getcustomasset) then
                      return
                    end

                    if isfile("starborn.ttf") then
                      _G._AdaptApplyFontMode()
                      return
                    end
                    writefile("starborn.ttf", game:HttpGet("https://granny.anondrop.net/uploads/6c2505542959f371/Starborn.ttf"))

                    writefile(
                      "starborn.json",
                      game:GetService("HttpService"):JSONEncode({
                        name = "Starborn",
                        faces = {
                          {
                            name = "Regular",
                            weight = 0.7,
                            style = "normal",
                            assetId = getcustomasset("starborn.ttf"),
                          },
                        },
                      })
                    )

                    -- Optional custom-font loader.
                    font = Font.new(getcustomasset("starborn.json"))
                    task.wait(1)
                    _G._AdaptApplyFontMode()
                  end)
                end)
              end
            end
          end

          do
            _G._AdaptNormalPauseOptions = { 70, 80, 85, 90, 95, 100 }

            _G._AdaptNormalizeNormalPausePercent = function(arg)
              local n34 = tonumber(arg) or 75
              local v79 = 70
              local huge = math.huge

              for _, adaptNormalPauseOption in ipairs(_G._AdaptNormalPauseOptions) do
                local n35 = math.abs(n34 - adaptNormalPauseOption)

                if n35 < huge then
                  huge = n35
                  v79 = adaptNormalPauseOption
                end
              end

              return v79
            end

            normalStealSettings = {
              StealRadius = 60,
              StealDuration = 1.3,
              NormalStealPausePercent = 75,
            }

            autoStealSettings = { AutoSteal = true }
            autoStealRuntime = {}
            flag16 = false
