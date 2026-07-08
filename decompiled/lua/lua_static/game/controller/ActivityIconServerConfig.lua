--[[ 
    活动图标不同服配置
    @author: Awen
    @date: 2022-02-11
 ]]
local ActivityIconServerConfig = class("ActivityIconServerConfig")
local instance = instance or nil

function ActivityIconServerConfig.getInstance()
    if not instance then 
        instance = ActivityIconServerConfig.new() 
    end
    return instance
end

local night_arena = {
    ["game.NightArena.NA_ExitIcon"] = true,
    ["game.NightArena.NA_RankIcon"] = true,
    ["game.NightArena.NA_VSIcon"] = true,
    ["game.NightArena.NA_VSProcess"] = true,
    ["game.NightArena.NA_BuffIcon"] = true,
    ["game.UIComponent.QuickSwitchEquipmentNode"] = true,
    ["game.NightArena.NA_AdoreIcon"] = true,
}
local PVE2023 = {

}
local checkMap = {
    -- 决战暗影岛
    ["29"] = night_arena,
    ["30"] = night_arena,
    --PVE2023 uiicon
    ["35"] = PVE2023,
    ["36"] = PVE2023
}

function ActivityIconServerConfig:check(fileData)
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    serverType = tostring(serverType)
    if checkMap[serverType] and nil == checkMap[serverType][fileData.iconName] then
        return false
    end

    return true
end

return ActivityIconServerConfig