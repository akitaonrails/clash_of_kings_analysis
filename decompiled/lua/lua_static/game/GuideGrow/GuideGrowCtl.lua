--新手引导变强功能 数据处理
local GuideGrowCtl = class("GuideGrowCtl")
local _GuideGrowInstance = nil

function GuideGrowCtl.getInstance()
    if  _GuideGrowInstance == nil then
        _GuideGrowInstance = GuideGrowCtl.new()
    end
    return _GuideGrowInstance
end
local LOCAL_HIDE_BTN = "GUIDE_GROW_HIDE_BTN" 
local LOCAL_CLOSE_TALK = "GUIDE_GROW_CLOSE_TALK"
local GUIDE_RED_P = "GUIDE_GROW_RED_P"
local CITY_MAX_LEVEL = 30
function GuideGrowCtl:ctor()
   
end

function GuideGrowCtl:setCellUI(param)
    local v = param.config
    if param.uiPic  then
        local icon = v.iconpara and  v.iconpara == "1" and v.icon.."_2" or v.icon
        local sf = CCLoadSprite:call("getSF", icon..".png") 
        if sf then
            param.uiPic:setSpriteFrame(sf) 
        end
    end 
    if param.uiName then
        param.uiName:setString(getLang(v.name))
    end
    if param.uiDesc and v.des then
        param.uiDesc:setString(getLang(v.des))
    end
end

--priority 从大到小排序
--priority相等 按照id从小到大排序
function GuideGrowCtl:sortCompare(a,b)
    local priorityA = tonumber(a.priority or 0)
    local priorityB = tonumber(b.priority or 0)
    local idA = tonumber(a.id or 0)
    local idB = tonumber(b.id or 0)
    if priorityA ~= priorityB then
        return priorityA > priorityB
    else
        return idA < idB
    end
end
--一级按钮索引数据
function GuideGrowCtl:getGuideGrowMainConfig( ... )
    if self.guideGrowMainConfig then
        return self.guideGrowMainConfig
    end
    self.guideGrowMainConfig = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('guide_grow_main')
    for k,v in pairs(xmlData) do
        table.insert(self.guideGrowMainConfig,v)
    end
    table.sort(self.guideGrowMainConfig,function(a,b)
        return self:sortCompare(a,b)
    end)
    
    return self.guideGrowMainConfig 
end
--二级按钮索引数据通过id获取
function GuideGrowCtl:getGuideGrowTabConfigById(id)
    if not self.guideGrowTabConfig then
        self.guideGrowTabConfig = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey('guide_grow_tab')
        for k,v in pairs(xmlData) do
            self.guideGrowTabConfig[v.id] = v
        end
    end
    if self.guideGrowTabConfig[id] then
        return self.guideGrowTabConfig[id]
    end
end
--三级按钮索引数据通过id获取
function GuideGrowCtl:getGuideGrowActionConfigById(id)
    if not self.guideGrowActionConfig then
        self.guideGrowActionConfig = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey('guide_grow_acttion')
        for k,v in pairs(xmlData) do
            self.guideGrowActionConfig[v.id] = v
        end
    end
    if self.guideGrowActionConfig[id] then
        return self.guideGrowActionConfig[id]
    end
end

--获得二级索引展示列表数据 每页最多10个
function GuideGrowCtl:getGuideGrowTabList(mainConfig)
    local ids = string.split(mainConfig.include,",")
    --排序
    table.sort(ids,function(ida,idb)
        local a = self:getGuideGrowTabConfigById(ida)
        local b = self:getGuideGrowTabConfigById(idb)
        return self:sortCompare(a,b)
    end)
    
    local list = {}
    local showIndex = 0
    for i,tapId in ipairs(ids) do
        local tapConfig= self:getGuideGrowTabConfigById(tapId)
        local isShow = self:getIsUnlock(tapConfig.showtype,tapConfig.para)
        if isShow then
            showIndex = showIndex + 1
            local index = math.floor((showIndex-1)/10) + 1
            if not list[index] then
                list[index] = {}
            end
            table.insert(list[index],tapId)
        end
    end
    return list
end
--获得三级行为展示列表数据
function GuideGrowCtl:getGuideGrowActionList(tapConfig)
    local ids = string.split(tapConfig.include,",")
    local type = tapConfig.type
    --排序
    table.sort(ids,function(ida,idb)
        local a = self:getGuideGrowActionConfigById(ida)
        local b = self:getGuideGrowActionConfigById(idb)
        return self:sortCompare(a,b)
    end)

    local list = {}
    local index = 0
    for i,actionId in ipairs(ids) do
        local config = self:getGuideGrowActionConfigById(actionId)
        if type == "1" then
           -- 文字类型 分成2个一组
           index = math.floor((i-1)/2) + 1
        elseif type == "2" then
            --图片类型 单个一组
           index =  index + 1
        end
        if not list[index] then
            list[index] = {}
        end

        if config.showversion == null or config.showversion == "" then 
            table.insert(list[index],actionId)
        else
            if utils.isAppVersionBigThan(config.showversion) then 
                table.insert(list[index],actionId)
            end
        end
    end
    return list
end
--获得一级索引小红点
function GuideGrowCtl:getMainRed(include)
    local ids = string.split(include,",")
    local count = 0
    for i,tapId in ipairs(ids) do
        count = count + self:getTapRed(tapId)
    end
    return count
end
--获得二级索引小红点
function GuideGrowCtl:getTapRed(tapId)
    local tapConfig= self:getGuideGrowTabConfigById(tapId)
    local tapInclude = tapConfig.include
    local ids = string.split(tapInclude,",")
    local count = 0
    for i,actionId in ipairs(ids) do
        count = count + self:getActionRed(actionId)
    end
    return count
end
--获得三级索引小红点
function GuideGrowCtl:getActionRed(actionId)
    --是否解锁
    local v = self:getGuideGrowActionConfigById(actionId)

    if v.showversion == null or v.showversion == "" then 

    else
        if not utils.isAppVersionBigThan(v.showversion) then 
            return 0
        end
    end

    local str = GUIDE_RED_P..actionId
    local isRecord = FunBuildController:call("IsHaveRecordeByKey", str)
    local isUnlock = true
    for i=1,2 do
        if v["unlocktype"..i] ~= nil then 
            local rel, desc = self:getIsUnlock(v["unlocktype"..i],v["para"..i])
            if  rel == false then
                isUnlock = false
                break
            end
        end
    end
    local result = isUnlock == true and isRecord == false
    -- return result == true and 1 or 0
   if result then 
    return 1
   end
   return 0
end

---------判断相应类型的条件是否达成
--type=1.玩家主堡等级到达指定等级
--type=2.领主等级到到达指定等级
--type=3.玩家拥有指定建筑
function GuideGrowCtl:getIsUnlock(type,para)
    local isUnlock= false
    local desc = ""
    if type == "1" then
        para = tonumber(para)
        local mainlv = self:getBuildLevel(FUN_BUILD_MAIN)
        isUnlock =  mainlv >= para
        local temp =  mainlv > CITY_MAX_LEVEL and "52381392" or "52381223"
        para = para > CITY_MAX_LEVEL and para - CITY_MAX_LEVEL or para
        desc = getLang(temp,para)
    elseif type == "2" then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local level = playerInfo and playerInfo:getProperty("level") or 0
        isUnlock = level >= tonumber(para)
        desc = getLang("52381224",para)
    elseif type == "3" then
        local buildkey = para
        local level=  self:getBuildLevel(buildkey)
        isUnlock = level > 0
        local buildName =  CCCommonUtilsForLua:call("getPropByIdGroup","building",buildkey,"name")
        desc = getLang("52381225")..getLang(buildName)
    end
    return isUnlock,desc
end
--保存小红点显示记录
function GuideGrowCtl:setRecordeByKey(actionId)
    local key = GUIDE_RED_P..actionId
    FunBuildController:call("SendRecordeToServer", key)
end

--获得建筑等级 
--没有建筑时，等级=0
--没有算荣耀等级
function GuideGrowCtl:getBuildLevel(buildkey)
    local level = 0
    local buildType = tonumber(buildkey)
    if buildType == FUN_BUILD_MAIN then
        level =  FunBuildController:call("getMainCityLv") 
        if level == 30 then
            level = level + FunBuildController:call("getMainCityHonorLv")  
        end
    else
        level = FunBuildController:call("getBuildLvByType", buildType)
    end
    return level 
end

--选项保存到本地
function GuideGrowCtl:setLocalRecord(key,is)
    local keyStr = key
    key = keyStr..PlayerInfoController:getUid()
    local value = cc.UserDefault:getInstance():getBoolForKey(key, false)  
    if value ~= is then
        cc.UserDefault:getInstance():setBoolForKey(key, is) 
        if keyStr == LOCAL_HIDE_BTN then
           self:refreshIconBtn()
        end
    end
end
function GuideGrowCtl:getLocalRecord(key)
    key = key..PlayerInfoController:getUid()  
    return cc.UserDefault:getInstance():getBoolForKey(key, false)
end
function GuideGrowCtl:getLocalKeyHideBtn()
    return LOCAL_HIDE_BTN
end
function GuideGrowCtl:getLocalKeyCloseTalk()
    return LOCAL_CLOSE_TALK
end

--功能是否开启
--1开关开启
--2配置建筑达到x等级
function GuideGrowCtl:isOpen()
    if isCrossServerNow() then return false end
    if CCCommonUtilsForLua:isFunOpenByKey("guide_grow") == false then return false end
    --配置的建筑 达到某等级
    local lv = CCCommonUtilsForLua:getPropByIdGroup("data_config","guide_grow","k2")
    local buildKey = CCCommonUtilsForLua:getPropByIdGroup("data_config","guide_grow","k1")
    if buildKey ~= "" and lv ~= "" then
        local buildLV = self:getBuildLevel(buildKey)
        local lv = tonumber(lv)
        return buildLV >= lv
    end
    return false
end
--新手我要变强开始引导
function GuideGrowCtl:startGuide()
    if not FunBuildController:call("IsHaveRecordeByKey", GUIDE_RED_P) 
    and self:getLocalRecord(LOCAL_HIDE_BTN) == false then
        --没播放过开始引导，并且没有隐藏按钮
        PopupViewController:call("removeAllPopupView")
        local guideId = CCCommonUtilsForLua:getPropByIdGroup("data_config","guide_grow","k3")
        FunBuildController:call("SendRecordeToServer", GUIDE_RED_P)
    end
end
function GuideGrowCtl:refreshIconBtn()
    -- local isHide =  self:getLocalRecord(LOCAL_HIDE_BTN)
    local createpos = 2 --isHide ==  true and 2 or 4
    local despos = 2 --isHide ==  false and 2 or 4
    self:tryDestroyIcon(despos)
    self:tryCreateIcon(createpos)
end

function GuideGrowCtl:checkIcon()
   if self:isOpen()  and  not self.isIconCreate then
        self.isIconCreate = true
        self:refreshIconBtn()
        self:startGuide()
        if CombatPowerVerificationMgr.getInstance():getQuery():checkOpen() then
            CombatPowerVerificationMgr.getInstance():getCommand():reqPowerVerifyPageData()
        end
    end
end

--创建按钮
function GuideGrowCtl:getIconConfig(iconType)
    return { iconName = "game.GuideGrow.GuideGrowIcon", iconType = iconType,guide = "LUA_btn_GuideGrowIcon", order = 22 ,scene = 'rightDown'}
end

function GuideGrowCtl:tryCreateIcon(iconType)
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(iconType), eventType = "create"})
end

function GuideGrowCtl:tryDestroyIcon(iconType)
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(iconType), eventType = "destroy"})
end

function GuideGrowCtl:purge()
   _GuideGrowInstance = nil
end
return GuideGrowCtl
