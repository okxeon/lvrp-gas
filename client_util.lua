
function ShowFullscreenBonusNotify(captionText, mainText, descriptionText, color)
    local function TryToLoadScaleformMovie(scaleform)
        local handle = RequestScaleformMovie(scaleform)
        while not HasScaleformMovieLoaded(handle) do
            Wait(1)
        end
        return handle
    end
    local function CallScaleformFunction(scaleform, returndata, the_function, ...)
        BeginScaleformMovieMethod(scaleform, the_function)
        local args = {...}
        if args ~= nil then
            for i = 1, #args do
                local arg_type = type(args[i])

                if arg_type == "boolean" then
                    ScaleformMovieMethodAddParamBool(args[i])
                elseif arg_type == "number" then
                    if not string.find(args[i], '%.') then
                        ScaleformMovieMethodAddParamInt(args[i])
                    else
                        ScaleformMovieMethodAddParamFloat(args[i])
                    end
                elseif arg_type == "string" then
                    ScaleformMovieMethodAddParamTextureNameString(args[i])
                end
            end
            if not returndata then
                EndScaleformMovieMethod()
            else
                return EndScaleformMovieMethodReturnValue()
            end
        end
    end
    CreateThread(function()
        local scaleform = TryToLoadScaleformMovie('HEIST_CELEBRATION')
        local scaleform_bg = TryToLoadScaleformMovie('HEIST_CELEBRATION_BG')
        local scaleform_fg = TryToLoadScaleformMovie('HEIST_CELEBRATION_FG')
        local scaleform_list = {scaleform, scaleform_bg, scaleform_fg}
        if not color then
            color = "HUD_COLOUR_PAUSE_BG"
        end
        for key, scaleform_handle in pairs(scaleform_list) do
            CallScaleformFunction(scaleform_handle, false, "SET_PAUSE_DURATION", 5000.0)
            CallScaleformFunction(scaleform_handle, false, "CREATE_STAT_WALL", 1, color, 1)
            CallScaleformFunction(scaleform_handle, false, "ADD_BACKGROUND_TO_WALL", 1, 50, 1)
            CallScaleformFunction(scaleform_handle, false, "ADD_MISSION_RESULT_TO_WALL", 1, captionText, mainText, descriptionText, true, true, true)
            CallScaleformFunction(scaleform_handle, false, "SHOW_STAT_WALL", 1)
            CallScaleformFunction(scaleform_handle, false, "createSequence", 1, 1, 1)
            CallScaleformFunction(scaleform_handle, false, "PAUSE", 1)
        end
        local play = true
        CreateThread(function()
            Wait(500)
            PlaySoundFrontend(GetSoundId(), "MEDAL_UP", "HUD_MINI_GAME_SOUNDSET", true)
            StartScreenEffect("HeistCelebToast")
            Wait(3000)
            play = false
        end)
        while play do
            Wait(0)
            DrawScaleformMovieFullscreenMasked(scaleform_bg, scaleform_fg, 255, 255, 255, 50)
            DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255)
        end
    end)
end

function DrawTextBottomCenter(text, x, y)
    SetTextFont(0)
    SetTextProportional(1)
    SetTextScale(0.5, 0.5)
    SetTextColour(255, 255, 255, 255)
    SetTextCentre(1)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 255)
    SetTextOutline()
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x or 0.5, y or 0.90)
end

function DrawText3D(x, y, z, text)
	local onScreen, _x, _y = World3dToScreen2d(x, y, z)
	local camCoords = GetGameplayCamCoords()
	local dist = #(camCoords - vector3(x, y, z))
	local scale = (1 / dist) * 2
	local fov = (1 / GetGameplayCamFov()) * 100
	scale = scale * fov
	if onScreen then
		SetTextDropshadow(0.1, 3, 27, 27, 255)
		SetTextScale(0.0 * scale, 0.5 * scale)
		SetTextFont(4)
		SetTextProportional(1)
		SetTextColour(255, 255, 255, 215)
		SetTextEntry("STRING")
		SetTextCentre(1)
		AddTextComponentString(text)
		DrawText(_x, _y)
	end
end

local lockText = ""

function DrawText3DForXTime(x, y, z, text, time, lock)
    if lock and lockText == text then return end
    if lock then
        lockText = ""
    end
    local show = true
    CreateThread(function()
        Wait(time)
        show = false
    end)
    CreateThread(function()
        while show do
            DrawText3D(x, y, z, text)
            Wait(0)
        end
        if lock then
            lockText = ""
        end
    end)
end

function displayHelpNoti(text, beep)
    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, beep or false, -1)
end