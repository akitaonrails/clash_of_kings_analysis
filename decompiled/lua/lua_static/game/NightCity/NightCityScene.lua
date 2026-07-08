local NightCityScene = class("NightCityScene", cc.Layer)

function NightCityScene.getInstance()
    return NightCityController.getInstance():getScene()
end

function NightCityScene:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "NightCity_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NightCityScene_face")

    self.isSave = false
    self.oldScale = 1
    self.oldPosX = 0
    self.oldPosY = 0

    self.sceneLayer = cc.Layer:create()
    self:addChild(self.sceneLayer)
    
    CCBLoadFile("NightCityScene.ccbi", self.sceneLayer)
    
    self:initScene()
    registerNodeEventHandler(self)
end

function NightCityScene:fireEventRef(newKey, data)
    if newKey == "moveToBuild" then
        local buildingKey = data:valueForKey("para"):getCString()
        self:moveToBuild(buildingKey)
    elseif newKey == "clickBuild" then
        PopupViewController:call("removeAllPopupView")
        local buildingKey = data:valueForKey("para"):getCString()
        self:clickBuild(buildingKey)
    end
end

function NightCityScene:initScene()
    self.m_cityController = NightCityController:getInstance()
    self.m_buildController = NCFunBuildController:getInstance()
    
    self.winSize = cc.Director:sharedDirector():getIFWinSize()
 
	self.bgSize = self.sceneLayer:getContentSize()
    local scalex = self.winSize.width / self.bgSize.width
	local scaley = self.winSize.height / self.bgSize.height
	local minScale = scalex > scaley and scalex or scaley
	local maxScale = minScale > 1 and minScale or 1

    self.viewPort = HFViewport:call("create")
	self.viewPort:call("setViewPortTarget", self.sceneLayer)
	self.viewPort:call("setZoomLimitationMin", minScale)
    self.viewPort:call("setZoomLimitationMax", maxScale)
	self.viewPort:call("setWorldBound", cc.rect(0, 0, self.bgSize.width, self.bgSize.height))
    self.viewPort:call("applyZoom", minScale)
    self:addChild(self.viewPort)

    local function onRegisterTouch(event, x, y)
        if event == "began" then
            self:onSingleTouchBegan(x, y)
        elseif event == "moved" then
            self:onSingleTouchMoved(x, y)
        else
            self:onSingleTouchEnded(x, y)
        end
    end

    local touchHandler = self:registerHandler(onRegisterTouch)
    self.viewPort:call("setLuaTouchDelegate", touchHandler)

    UIComponent:call("updateBuildState", true)

    --场景层级初始化
    self:initLayers()
    if CCCommonUtilsForLua:isFunOpenByKey("starry_sky") then
        self:initEntranceForStarrySky()
    end
    --场景spine初始化
    self:initSpines()

    self.m_touchedBuild = nil --选中的建筑
    self.m_buildNodes = {} --建筑节点
    self.m_speBuildNodes = {} --特殊建筑节点

    LogController:postEventLog("Enter_NightCity")
end

function NightCityScene:moveToBuild(buildingKey)
    local build = self.m_buildNodes[buildingKey]

    if build then
        local parent = build:getParent()
        local x, y = parent:getPosition()
        
        self:onMoveToPos(x, y, focusPoint, 1, nil, true)
    end    
end

function NightCityScene:clickBuild(buildingKey)
    local build = self.m_buildNodes[buildingKey]
    if not build then
        build = self.m_speBuildNodes[buildingKey]
    end
    if build then
        local parent = build:getParent()
        local x, y = parent:getPosition()
        
        build:onClickSelf()
    end       
end

function NightCityScene:moveToBuildAndOpen(buildingKey)
    local function move()
        local build = self.m_buildNodes[tostring(buildingKey)]
        if not build then
            build = self.m_speBuildNodes[buildingKey]
        end
        if build then
            local parent = build:getParent()
            local x, y = parent:getPosition()
            
            self:onMoveToPos(x, y, focusPoint, 1, nil, true)

            local function callback()
                self.m_touchedBuild = build
                build:onClickSelf()
            end
            performWithDelay(self, callback, 1)
        end
    end

    if self.isSave then
        self:onGoBackOldPos(_, move)
    else
        move()
    end
end

--建议使用onMoveToPos 此方法注释掉
-- function NightCityScene:lookAt(x, y, animate, time, focusPoint)
--     focusPoint = focusPoint or ccp(self.winSize.width / 2, self.winSize.height)

--     local worldPos = self.sceneLayer:convertToWorldSpace(ccp(x, y))
--     local x, y = self.sceneLayer:getPosition()
--     local offsetX = focusPoint.x - worldPos.x
--     local offsetY = focusPoint.y - worldPos.y
--     local target = ccp(x + offsetX, y + offsetY)

--     self.viewPort:call("updatePosition", target, animate, time, true)
-- end

function NightCityScene:initLayers()
    self.m_cnodeBuild = cc.Node:create() --建筑节点
    self.sceneLayer:addChild(self.m_cnodeBuild)
    self.m_cnodeBuildNameBg = cc.Node:create() -- 建筑名字背景
    self.sceneLayer:addChild(self.m_cnodeBuildNameBg)
    self.m_cnodeBuildName = cc.Node:create() -- 建筑名字
    self.sceneLayer:addChild(self.m_cnodeBuildName)
    self.m_cnodeBuildState = cc.Node:create() -- 建筑状态(气泡&进度条)
    self.sceneLayer:addChild(self.m_cnodeBuildState)
    self.m_cnodeBuildBtns = cc.Node:create() -- 建筑按钮
    self.sceneLayer:addChild(self.m_cnodeBuildBtns)
end

-- 星空入口
function NightCityScene:initEntranceForStarrySky()
    local layer = cc.LayerColor:create(cc.c4b(0x00, 0x00, 0x00, 0x00), 400, 450)
    layer:setPosition(150,1750)
    self.m_cnodeBuildBtns:addChild(layer)

    local startPos = nil
    local function touchHandle(eventType, x, y)
		if eventType == "began" then
			if isTouchInside(layer, x, y) then
                startPos = ccp(x, y)
                return true
            end
		elseif eventType == "ended" then
			if cc.pGetDistance(startPos, ccp(x, y)) < 6 then
                print("enter starry sky")
                local view = Drequire("game.NightCity.StarrySky.view.StarrySkyMainUI"):create()
                PopupViewController:addPopupView(view)
            end
		end
    end
    layer:registerScriptTouchHandler(touchHandle)
    layer:setTouchEnabled(true)
    layer:setSwallowsTouches(false)
end

local sceneAtlas = "sk_NightCityScene_Spine.atlas"
local sceneSpine = 
{
    {
        node = "m_spineBat",
        json = "sk_nightCity_bat.json",
        animation = "animation",
    },
    {
        node = "m_spineZero",
        json = "sk_nightCity_light.json",        -- 光
        animation = "animation",
    },
    {
        node = "m_spineWaterfall",
        json = "sk_nightCity_waterfall.json",
        animation = "animation",
    },
    {
        node = "m_spineZero",
        json = "sk_nightCity_cloud.json",
        animation = "animation",
    },
    {
        node = "m_spineZero",
        json = "sk_nightCity_ship.json",
        animation = "xiaochuan_ani",
    },
    {
        node = "m_spineZero",
        json = "sk_nightCity_star.json",         -- 星云
        animation = "animation",
    },
}

function NightCityScene:initSpines()
    local writablePath = CCFileUtils:sharedFileUtils():getWritablePath()
    local dynamicPath = string.join("", writablePath, "dresource/")
    local atlasFile = string.join("", dynamicPath, sceneAtlas)
    
    if cc.FileUtils:getInstance():isFileExist(atlasFile) == false then return end

    for _, data in ipairs(sceneSpine) do
        local jsonFile = string.join("", dynamicPath, data.json)
        if cc.FileUtils:getInstance():isFileExist(jsonFile) then
            local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
            if animationObj then
                animationObj:setToSetupPose()
                animationObj:setContentSize(cc.size(9999, 9999))
                animationObj:setAnimation(0, data.animation, true)
                self.sceneLayer[data.node]:addChild(animationObj)
            end
        end
    end
end

function NightCityScene:playDockAni(visible, name)
    -- 播放码头的动画
    if self.m_dockShipSpine then
        self.m_dockShipSpine:setVisible(visible)
    end
    if string.isNilOrEmpty(name) then
        return
    end
    if not self.m_dockShipSpine then
        local Utils = Drequire('game.formationTrain.utils.Utils')
        self.m_dockShipSpine = Utils.createSpine('sk_nightCity_ship', nil, 'sk_NightCityScene_Spine')
        if self.m_dockShipSpine then
            self.sceneLayer.m_spineZero:addChild(self.m_dockShipSpine)
        end
    end
    if self.m_dockShipSpine then
        self.m_dockShipSpine:setAnimation(0, name, false)
    end
end

function NightCityScene:getBuildLayer()
    return self.m_cnodeBuild
end

function NightCityScene:getBuildStateLayer()
    return self.m_cnodeBuildState
end

function NightCityScene:getBuildBtnsLayer()
    return self.m_cnodeBuildBtns
end

function NightCityScene:getBuildNameBgLayer()
    return self.m_cnodeBuildNameBg
end

function NightCityScene:getBuildNameLayer()
    return self.m_cnodeBuildName
end

function NightCityScene:checkWillOpenBuild()
    local buildingKey = self.m_cityController:getWillOpenBuildId()
    if string.isNilOrEmpty(buildingKey) then
        --焦点场景中心
        self:onMoveToPos(self.bgSize.width / 2, self.bgSize.height / 2, nil, 2, nil, true)
    else
        self:moveToBuildAndOpen(buildingKey)
        self.m_cityController:setWillOpenBuildId("")
    end
end

function NightCityScene:moveToBuild4Upgrade(pObj)
    local ccstr = tolua.cast(pObj, "CCString")
    if ccstr then
        local buildingKey = ccstr:getCString()
        local build = self.m_buildNodes[buildingKey]

        if build then
            local parent = build:getParent()
            local x, y = parent:getPosition() 
            local focusPoint = ccp(self.winSize.width / 2, self.winSize.height * 2 / 3)
            local function callback() self:showAllBuildName(false) end
            self:onMoveToPos(x, y, focusPoint, 0.15, 1, true, callback)

            self.m_cnodeBuildState:setVisible(false)
        end
    end
end

function NightCityScene:moveToBuild4Detail(pObj)
    local ccstr = tolua.cast(pObj, "CCString")
    if ccstr then
        local buildingKey = ccstr:getCString()
        local build = self.m_buildNodes[buildingKey]

        if build then
            local parent = build:getParent()
            local x, y = parent:getPosition() 
            local focusPoint = ccp(self.winSize.width / 4, self.winSize.height / 3 * 2)
            local function callback() self:showAllBuildName(false) end
            self:onMoveToPos(x, y, focusPoint, 0.15, 1, true, callback)

            self.m_cnodeBuildState:setVisible(false)
        end
    end
end

function NightCityScene:onMoveToPos(x, y, focusPoint, dt, scale, bound, callback)
    local s = self.sceneLayer:getScale()
    local f = scale or s
    self.sceneLayer:setScale(f)

    local anc = self.sceneLayer:getAnchorPoint()
    local anchor = ccp(self.bgSize.width * anc.x, self.bgSize.height * anc.y)
    anchor.x = anchor.x * (1 - f)
    anchor.y = anchor.y * (1 - f)

    focusPoint = focusPoint or ccp(self.winSize.width / 2, self.winSize.height / 2)
    local tmpX = focusPoint.x - x * f - anchor.x
    local tmpY = focusPoint.y - y * f - anchor.y
    self.viewPort:call("updatePosition", ccp(tmpX, tmpY), true, dt, bound)
    self.sceneLayer:setScale(s)

    local scaleTo = cc.ScaleTo:create(dt, f)
    if callback then
        local func = cc.CallFunc:create(callback)
        local seq = cc.Sequence:create(scaleTo, func)
        self.sceneLayer:runAction(seq)
    else
        self.sceneLayer:runAction(scaleTo) 
    end
end

function NightCityScene:onSaveCurPos(pObj)
    self.isSave = true
    self.oldScale = self.sceneLayer:getScale()
    self.oldPosX = self.sceneLayer:getPositionX()
    self.oldPosY = self.sceneLayer:getPositionY()
end

function NightCityScene:onGoBackOldPos(pObj, callback)
    if self.isSave then
        self.isSave = false
        
        local dt = 0.15

        local scale = self.sceneLayer:getScale()
        self.sceneLayer:setScale(self.oldScale)
        self.viewPort:call("updatePosition", ccp(self.oldPosX, self.oldPosY), true, dt, true)
        self.sceneLayer:setScale(scale)
        
        local scaleTo = cc.ScaleTo:create(dt, self.oldScale)
        if callback then
            local func = cc.CallFunc:create(callback)
            local delay = cc.DelayTime:create(0.15)
            local seq = cc.Sequence:create(scaleTo, delay, func)
            self.sceneLayer:runAction(seq)
        else
            self.sceneLayer:runAction(scaleTo) 
        end
    end

    self:showAllBuildName(true)
    self.m_cnodeBuildState:setVisible(true)
end

function NightCityScene:onEnterFrame(dt)
    for _, build in pairs(self.m_buildNodes) do
        build:onEnterFrame(dt)
    end

    if self.m_funBuildBtnsView then
        self.m_funBuildBtnsView:onEnterFrame(dt)
    end
end

function NightCityScene:checkBuildRes()
    for _, build in pairs(self.m_buildNodes) do
        build:checkBuildRes()
        build:checkUpdateIcon()
    end
end

function NightCityScene:checkBuildItem()
    for _, build in pairs(self.m_buildNodes) do
        build:checkBuildItem()
        build:checkUpdateIcon()
    end
end

function NightCityScene:checkBuildUnlock(ref)
    if not ref then return end
    local pInt = tolua.cast(ref, "CCInteger")
    local buildingKey = pInt:getValue()
        
    for _, build in pairs(self.m_buildNodes) do
        build:checkBuildUnlock(buildingKey)
    end
end

function NightCityScene:onMultySpeedCD(dict)
    local _data = dictToLuaTable(dict)
    if _data then
        local _qid = atoi(_data.qid)
        if 1 == atoi(_data.multySpeedType) and _qid > 0 then
            QueueController:call("startCDMultySpeedQueue", _qid, tostring(_data.tempGoodsStr))
        end
    end
end

function NightCityScene:onEnter()
    self:onEnterFrame(0)
    self.m_entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    self.m_cityController:listen(NightCityEvents.TouchEndBuild, self.onTouchBuild, self)
    self.m_cityController:listen(NightCityEvents.HideBuildBtnView, self.hideBtnsView, self)
    self.m_cityController:listen(NightCityEvents.DockRefreshShipAni, self.playDockAni, self)
    -- 初始化建筑
    self:initBuilding()
    self:initSpeBuilding()
	if FunBuildController:call("IsHaveRecordeByKey", "nightcity_guide") then
        self:checkWillOpenBuild()
    else
        local guideId = CCCommonUtilsForLua:getPropByIdGroup("data_config","night_city","k4")
        if string.isNilOrEmpty(guideId) == false then
            self:playDockAni(true, "dachuan3_ani")
            self.sceneLayer:runAction(cc.Sequence:create(
                cc.DelayTime:create(3), 
                cc.CallFunc:create(function()
                    FunBuildController:call("SendRecordeToServer", "nightcity_guide")
                end)
            ))
        end
    end
    -- 显示perview
    CCSafeNotificationCenter:postNotification("update_preview_info_node", CCInteger:create(0))
    -- 永夜英雄领取活动
    require('game.NightCity.control.NCHeroGetController'):getInstance():tryCreateIcon()
    --永夜城宠物引导
    require("game.NightCity.nightPet.NCPetGuide.NCPetGuideCtl").getInstance():startGuide()
    -- 周年捐献活动--漫游东大路 （开门）
    require("game.EastRoad.EastRoadCtl"):getInstance():tryCreateIcon()
    --回归活动 指引任务
    require("game.activity.ReturnAct.ReturnActCtl").getInstance():reqGoGuideTask()
    self:createLibaoIcon()

    registerScriptObserver(self, self.moveToBuild4Upgrade, "msg_scence_build_focus")
    registerScriptObserver(self, self.moveToBuild4Detail, "msg_scence_build_focus2")
    registerScriptObserver(self, self.onSaveCurPos, "msg_main_scence_savePos")
    registerScriptObserver(self, self.onGoBackOldPos, "msg_main_scence_goback")
    registerScriptObserver(self, self.checkBuildRes, MSG_CITY_RESOURCES_UPDATE)
    registerScriptObserver(self, self.checkBuildItem, MSG_REFREASH_TOOL_DATA)
    registerScriptObserver(self, self.checkBuildUnlock, "msg_update_create_building")
    registerScriptObserver(self, self.onMultySpeedCD, "NightCityScene:onMultySpeedCD")
    registerScriptObserver(self, self.onSingleTouchCancel ,"name_hide")
end

function NightCityScene:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entry)
    self.m_cityController:ignoreScope(self)

    unregisterScriptObserver(self, "msg_scence_build_focus")
    unregisterScriptObserver(self, "msg_scence_build_focus2")
    unregisterScriptObserver(self, "msg_main_scence_savePos")
    unregisterScriptObserver(self, "msg_main_scence_goback")
    unregisterScriptObserver(self, MSG_CITY_RESOURCES_UPDATE)
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    unregisterScriptObserver(self, "msg_update_create_building")
    unregisterScriptObserver(self, "NightCityScene:onMultySpeedCD")
    unregisterScriptObserver(self, "name_hide")
    CCSafeNotificationCenter:postNotification("guide_ui_button_hide")
end

function NightCityScene:onSingleTouchBegan(x, y)
    if self.m_touchedBuild then
        self.m_touchedBuild:stopShadow()
    end

    self.m_touchedBuild = nil
    self.m_touchMoveCnt = 0
    for _, build in pairs(self.m_buildNodes) do
        if build:onTouchBegan(x, y) then
            self.m_touchedBuild = build
            break
        end
    end
    for _, build in pairs(self.m_speBuildNodes) do
        if build:onTouchBegan(x, y) then
            self.m_touchedBuild = build
            break
        end
    end

    self.hideName = cc.UserDefault:getInstance():getBoolForKey("ISetting_CityName", true)
end

function NightCityScene:onSingleTouchMoved(x, y)
    --隐去正在显示的建筑功能按钮
    self.m_touchMoveCnt = self.m_touchMoveCnt + 1
    if self.m_touchMoveCnt == 1 then
        self:hideBtnsView()
    end

    if self.hideName then
        self:showAllBuildName(false)
    end
end

function NightCityScene:onSingleTouchEnded(x, y)
    --遍历场景里面的建筑 元素 判断点中了啥
    self:hideBtnsView()
    if self.m_touchedBuild then
        self.m_touchedBuild:onTouchEnded(x, y)
    end
end

--HFViewport拖动结束通知 依赖于ISetting_CityName为true
function NightCityScene:onSingleTouchCancel()
    self:showAllBuildName(true)
end

function NightCityScene:initBuilding()
    -- 初始化建筑
    self.m_buildNodes = {} -- <pos node>
    self.m_buildPosData = self.m_buildController:getNCBuildPosData()
    -- test
    -- self.m_buildPosData = {
    --     [200] = {pos = 200, itemId = 450000200},
    --     [201] = {pos = 201, itemId = 451000201},
    --     [202] = {pos = 202, itemId = 452000202},
    --     [203] = {pos = 203, itemId = 453000203},
    --     [204] = {pos = 204, itemId = 454000204},
    --     [205] = {pos = 205, itemId = 455000205}
    -- }
    for k,v in pairs(self.m_buildPosData) do
        local buildInfo = v
        local node = self.sceneLayer['m_build_'..k]
        if node then
            local buildingKey = buildInfo:getProperty("itemId")
            local build = self.m_buildController:createBuild(buildingKey)
            node:addChild(build)
            self.m_buildNodes[tostring(buildingKey)] = build
        end
    end

end

function NightCityScene:initSpeBuilding()
    -- 特殊建筑
    require('game.NightCity.building.NCBuildingConfig')
    self.m_speBuildNodes = {}
    for k,v in pairs(NCSpeBuildingConfig) do
        local pos = v.pos
        local node = self.sceneLayer['m_build_'..pos]
        local isShow = true
        if v.isShow then
            isShow = v.isShow()
        end
        if isShow and node then
            local build = self.m_buildController:createSpeBuild(k)
            node:addChild(build)
            self.m_speBuildNodes[tostring(k)] = build
        end
    end
end

function NightCityScene:showAllBuildName(show)
    for _, build in pairs(self.m_buildNodes) do
        build:showName(show)
    end
    for _, build in pairs(self.m_speBuildNodes) do
        build:showName(show)
    end
end

function NightCityScene:getFunBuildBtnsView()
    if not self.m_funBuildBtnsView then
        self.m_funBuildBtnsView = Drequire('game.NightCity.building.NCFunBuildBtns').new()
        self.m_cnodeBuildBtns:addChild(self.m_funBuildBtnsView)
    end
    return self.m_funBuildBtnsView
end

function NightCityScene:showBtnsView(pos, buildingKey, isSpe)
    -- 显示按钮
    local funBtnsView = self:getFunBuildBtnsView()
    funBtnsView:setPosition(pos)
    if isSpe then
        funBtnsView:onShowSpe(buildingKey)
    else
        funBtnsView:onShow(buildingKey)
    end

    self:showAllBuildName(false)
end

function NightCityScene:hideBtnsView()
    -- 隐藏建筑按钮
    if self.m_funBuildBtnsView and self.m_funBuildBtnsView:isVisible() then
        self.m_funBuildBtnsView:onHide()
    end

    if self.m_touchedBuild then
        self.m_touchedBuild:stopShadow()
    end

    self:showAllBuildName(true)
end

function NightCityScene:onTouchBuild(pos, buildingKey, isSpe)
    -- 点击建筑
    self:showBtnsView(pos, buildingKey, isSpe)
    -- 打点
    local buildId = buildingKey
    if not isSpe then
        buildId = string.format('%d', tonumber(buildingKey)/1000)
    end
    LogController:sendUserBehaviorEvent("night_city", 1, tostring(buildId))
end

function NightCityScene:createLibaoIcon()
    local config = {
        iconName = "game.NightCity.NightIcon.NightLibaoIcon",
        iconType = 11,
        scene = "night",
    }
    UiCompoentControoller.getIconEvent():emit({icon_cfg = config, eventType = "create"})
end

return NightCityScene
