UIComponentLuaLayerController = {}

local specialConditionOpenFunTbl = {
    ["game.activity.NCPetRank.NCPetRankIcon"] = UIComponentLuaLayerController.isOpenNpcPetRank,
}

local specialConditionOpenFunNoParaTbl = {}

local iconLevelConfig 
function UIComponentLuaLayerController.checkNeedLevelCtr(iconName)
    if iconLevelConfig == nil then
        iconLevelConfig = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey("main_interface_config")
        for k,v in pairs(xmlData or {}) do
            if v.iconType == 1 or v.iconType == 6 then
                if string.isNilOrEmpty(v.level) == false then
                    local levelList = string.splitNSep(v.level, "-")
                    local minLevel = atoi(levelList[1])
                    local maxLevel = -1
                    if #levelList >=2 then
                        maxLevel = atoi(levelList[2])
                    end
                    iconLevelConfig[v.iconName] = {
                        minLevel = minLevel,
                        maxLevel = maxLevel,
                    }
                end
            end
        end
    end
    if iconLevelConfig[iconName] == nil then
        return false
    end
    return true
end

function UIComponentLuaLayerController.initMainInterfaceConfig(xmlData)
    UIComponentLuaLayerController.mainInterfaceConfig = {}
    for k,v in pairs(xmlData or {}) do
        UIComponentLuaLayerController.mainInterfaceConfig[v.iconName] = v
    end
end

function UIComponentLuaLayerController.isOpenInSpecialCondition(iconName)
    -- cclog("UIComponentLuaLayerController.isOpenInSpecialCondition iconName="..iconName)

    local open = true
    if not table.isNilOrEmpty(UIComponentLuaLayerController.mainInterfaceConfig) 
    and not table.isNilOrEmpty(UIComponentLuaLayerController.mainInterfaceConfig[iconName]) then
        local close = atoi(UIComponentLuaLayerController.mainInterfaceConfig[iconName].close)
        if atoi(close) == 1 then
            open = false
        else
            local para1 = UIComponentLuaLayerController.mainInterfaceConfig[iconName].para1
            if not string.isNilOrEmpty(para1) then
                if specialConditionOpenFunTbl[iconName] ~= nil then
                    open = specialConditionOpenFunTbl[iconName](para1)
                end
            else
                if specialConditionOpenFunNoParaTbl[iconName] ~= nil then
                    open = specialConditionOpenFunNoParaTbl[iconName]()
                end
            end
        end
    end
    return open
end

function UIComponentLuaLayerController.isOpenNpcPetRank(para1)
    local isOpen = false
    local now = NCFunBuildController:getInstance():getBuildLevel(FUN_NC_BUILD_MAIN_ID)
    isOpen = now >= atoi(para1)
    return isOpen
end

-- function UIComponentLuaLayerController.isOpenNewYearDay2020(para1)
    -- cclog("UIComponentLuaLayerController.isOpenNewYearDay2020")
    
    -- return not CCCommonUtilsForLua:isFunOpenByKey("KPICenter")
-- end

-- specialConditionOpenFunNoParaTbl["game.KpiFestival2020.NewYearDay2020.NewYearDay2020Icon"] = UIComponentLuaLayerController.isOpenNewYearDay2020
