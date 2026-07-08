local BuildingAddBtn = class("BuildingAddBtn", cc.Node)

local BuildingAddBtnTag = 686868
local BuildingAddBtnIcon = "bnt_02.png"

local fadeInTime = 0.27
local fadeOutTime = 0.16

local ITEM_TYPE_SPD = 2 -- 加速道具

-- 需要setTouchScaled(true)的类型
local UseScaleType = {
    [cc.CONTROL_EVENTTYPE_TOUCH_DOWN]  = 1,
--    [cc.CONTROL_EVENTTYPE_DRAG_INSIDE] = 2,
--    [cc.CONTROL_EVENTTYPE_DRAG_ENTER]  = 8,
}

local AllButtonEvent = {
    cc.CONTROL_EVENTTYPE_TOUCH_DOWN,
    cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE,
    cc.CONTROL_EVENTTYPE_TOUCH_UP_OUTSIDE,
    cc.CONTROL_EVENTTYPE_TOUCH_CANCEL,
}
local SpeedTypeForNormal = {
    [FUN_BUILD_BARRACK1]     = ItemSpdMenu.ItemSpdMenu_Soldier,
    [FUN_BUILD_BARRACK2]     = ItemSpdMenu.ItemSpdMenu_Soldier,
    [FUN_BUILD_BARRACK3]     = ItemSpdMenu.ItemSpdMenu_Soldier,
    [FUN_BUILD_BARRACK4]     = ItemSpdMenu.ItemSpdMenu_Soldier,
    [FUN_BUILD_FORT]         = ItemSpdMenu.ItemSpdMenu_Trap,
    [FUN_BUILD_SCIENE]       = ItemSpdMenu.ItemSpdMenu_Science,
    [FUN_BUILD_HIGHTECH]     = ItemSpdMenu.ItemSpdMenu_HighTech,
    [FUN_BUILD_HOSPITAL]     = ItemSpdMenu.ItemSpdMenu_Heal,
    [FUN_BUILD_NEWARMY_CURE] = ItemSpdMenu.ItemSpdMenu_Heal,
    [FUN_BUILD_FORGE]        = ItemSpdMenu.ItemSpdMenu_DuanZao,
    [FUN_BUILD_NEWARMY]      = ItemSpdMenu.ItemSpdMenu_JieLv,
    [SPE_BUILD_FLAG]         = ItemSpdMenu.ItemSpdMenu_Tactical,
}

local GUIDE_TROOP_CD_ED = "3073900"
local ITEM_SPD_CCD      = 200200
local ITEM_WOOD_SPD     = 200027
local ITEM_FOOD_SPD     = 200028
local ITEM_IRON_SPD     = 200029
local ITEM_STONE_SPD    = 200030
local ITEM_SCIENCESTONE_SPD = 211189

local BUILD_BTN_TAG = 666

-- 解锁模块按需只 require 一次（若已随 PreloadLuaMgr 预载，此处几乎无开销）
local _unlockCtrl = nil
local _unlockTrace = nil
local _buildingUnlockScatter = nil

local function getUnlockModules()
    if not _unlockCtrl then
        _unlockCtrl = require("unlock_system.UnlockController")
        _unlockTrace = require("unlock_system.UnlockTrace")
        _buildingUnlockScatter = require("unlock_system.BuildingUnlockScatter")
    end
    return _unlockCtrl, _unlockTrace, _buildingUnlockScatter
end

local BuildBtnLimitType = {
    LEVEL    = 1, -- 1 = 建筑等级
    REG_TIME = 2, -- 2 = 创角时间（单位是小时）
}

-- 功能建筑按钮基类
-- 在C的按钮之后，继续追加按钮(偷懒的开发模式)
-- 任何问题联系***!!!

function BuildingAddBtn:ctor(param)
    self.param = param
    self.btnNum = 0
    self.buildType = self.param:valueForKey("buildType"):intValue()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()
    self.manager = require("game.buildingBtns_v2021.BuildingBtnManager").getInstance()
    self.funBuildBtnManager = require("game.buildingBtns_v2021.FunBuildBtnsViewManager").getInstance()
    self.endTimes  = {}
    --self.endTimeLables ={} 
    self:initBase()
end

-- 所有按钮都存储在btnList里面，然后全部返回给C里面，用于设置位置，
function BuildingAddBtn:initBase()
    self:setTag(BuildingAddBtnTag)
    self.btnList = {}
    self.btnKeyList = {}
    self.m_btnParamArr = {}
    self.m_btnParamMap = {}
    self.afterCreateAction = {}
    -- 暂时不考虑
    local effectStr = self.param:valueForKey("effectStr")
    if effectStr and effectStr.getCString then
        self.effectStr = effectStr:getCString()
    end
    -- self.effectIndex = self.effectIndex - 2

    registerNodeEventHandler(self)
end

-- icon, text,callback 前三个参数同BuildingBtn:addBtn,方便后期互转，最后一个tbl包含btnKey字符串，用于查找
--[[
    addBtn(param)
        参数：              必须(*)/可选(?)
            icon                 *          按钮图标
            text                 *          按钮文字
            callback             *          回调
            iconSize             ?          图标尺寸，默认90
            iconGray             ?          图标是否置灰，默认 false
            useOriginText        ?          默认 false，即使用 getLang(text) 设置按钮文字。若为true，则直接使用text
            btnKey               ?          按钮Key，可通过 self.btnKeyList 查找
            needGuide            ?          按钮是否在引导中用到，默认 false
            redpoint             ?          红点
            afterCreateCall      ?          创建按钮之后的附加操作，比如创建后添加特效
]]
function BuildingAddBtn:addBtn(param)
    local isOpen = true
    local limitData = nil
    isOpen, limitData = self:checkOpenLimit(param.btnKey)
    if not isOpen then
        if limitData and limitData.show then -- 按钮未开启且存在限制条件时，显示内容需要替换
            param.iconGray = true
            param.isUnlock = true
            param.useOriginText = true
            if limitData.limitType == BuildBtnLimitType.LEVEL then
                if limitData.limitValue <= 30 then
                    param.text = getLang("52311719", limitData.limitValue) -- 52311719={0}城堡开启
                else
                    param.text = getLang("52311721", limitData.limitValue - 30) -- 52311721=荣耀{0}堡开启
                end
            else
                param.text = getLang("52311720", limitData.limitValue) -- 52311720={0}开启
            end
            param.callback = function()
                CCCommonUtilsForLua:call("flyHint", "", "", param.text)
            end
        else
            return
        end
    end
    
    
    param.isOpen = isOpen
    param.limitData = limitData
    param.arrIndex = #self.m_btnParamArr + 1
    table.insert(self.m_btnParamArr, param)
    if param.btnKey then
        self.m_btnParamMap[param.btnKey] = param

        if param.endTime then 
            local data = {}
            data.endTime =  param.endTime
            data.node = nil 
            self.endTimes[param.btnKey] = data
        end 
    end
end

function BuildingAddBtn:openScheduleId()
    if self.v_scheduleId == nil and  next(self.endTimes) ~= nil then 
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end 
end 


function BuildingAddBtn:updateStamp()

    for key, value in pairs(self.endTimes) do
        local ds = value.endTime - getTimeStamp()
        if ds > 0 then 
            value.lableTime:setString(CC_SECTOA(ds))
        else 
            value.lableTime:setString(CC_SECTOA(0))
        end 
    end
    Dprint("")
end 

function BuildingAddBtn:closeScheduleId()
    if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end 

function BuildingAddBtn:createBtn(param)
    local icon = param.icon
    local iconSize = param.iconSize or 90
    local iconGray = param.iconGray
    local text = param.text
    local useOriginText = param.useOriginText
    local callback = param.callback
    if icon and text and callback then
        self.btnKey = param.btnKey or ""

        local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", BuildingAddBtnIcon))
        btn:setPreferredSize(cc.size(100, 100))
        btn:setScale(0.8)
        self:addBtnEvent(btn, callback)
        btn:setTag(BUILD_BTN_TAG)
        btn:setTouchPriority(4) 
      
         
        local bg = CCLoadSprite:createSprite(BuildingAddBtnIcon)
        local icon = CCLoadSprite:createSprite(icon)
        icon:setTag(99)

        if param.bindName ~= nil then 
            LuaScriptGuideController:getInstance():addUI(param.bindName, icon)
        end

        if iconGray then
            CCCommonUtilsForLua:setSpriteGray(icon, true)
        end
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, iconSize, true)
        local tmp = CCLabelIF:call("create1", useOriginText and text or getLang(text))
        tmp:call("setFontSize", 20)
        local txt = CCLabelIF:call("create1", useOriginText and text or getLang(text))
        txt:call("setColor", cc.c3b(254, 253, 212))
        if tmp:call("getContentSize").width > 105 then
            txt:call("setFontSize", 18)
        else
            txt:call("setFontSize", 20)
        end
        txt:call("setAnchorPoint",ccp(0.5, 1))
        txt:call("setDimensions", cc.size(110, 0))
        
        txt:call("setHorizontalAlignment", cc.TEXT_ALIGNMENT_CENTER)
        txt:setPosition(cc.p(0, -50))
        
        
        local baseNode = cc.Node:create()
        baseNode:addChild(btn)
        baseNode:addChild(bg)
        baseNode:addChild(icon)
        baseNode:addChild(txt)


        if self.endTimes[param.btnKey] then 
            local node = cc.Node:create()
            baseNode:addChild(node)
            self.endTimes[param.btnKey].node = node
            
            local timeBg = getSafeSprite("technology_11.png")
            timeBg:setPositionY(-20)
            timeBg:setScaleX(0.7)
            timeBg:setScaleY(1)
            node:addChild(timeBg)

        --     local label = cc.Marquee:createEasy("", {x=0, y=0, width= 120, height=18}, 20, 8)
        --    -- self.labelTime:setPosition(ccp((self.m_iconSize.width) * 0.5,  -10))
        --    	--self.labelTime:setString(CC_SECTOA(self.endTime))
        --     label:setString(getLang(param.dialogId))
        --     label:setAnchorPoint(ccp(0.5, 0))
        --     node:addChild(label, 2)
             
            local lableTime = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
            --lableTime:setAnchorPoint(0, 0.5)
            lableTime:setColor(cc.c3b(184,172,132))
            lableTime:setString(CC_SECTOA(0))
             lableTime:setPositionY(-20)
            node:addChild(lableTime, 3)
            self.endTimes[param.btnKey].lableTime = lableTime
            node:setPositionY(-10)
        end 
        if param.redpoint then
            local _sprRedPoint = CCLoadSprite:createSprite("unlock_tipPt.png")
            if _sprRedPoint then
                _sprRedPoint:setPosition(btn:getContentSize().width / 2 - 15, btn:getContentSize().height / 2 - 15)
                baseNode:addChild(_sprRedPoint)
            end
        end
        baseNode:setUseTouchScale(true)
        self:addChild(baseNode)
        self.btnList[#self.btnList + 1] = baseNode
        self.btnNum = #self.btnList

        if param.guidEffect and  param.guidEffect ~= "" then
             local dataPoolMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
            local step = dataPoolMgr:getData(param.guidEffect) or 0
            if not (step == 1) then 
               local effect =   self:showButtonGuideSpine(baseNode,ccp(0,0))
               self.afterCreateAction[param.guidEffect] = effect
            end
           
        end
        if self.btnKey then
            self.btnKeyList[self.btnKey] = baseNode
            baseNode.callback = callback
            baseNode.needGuide = param.needGuide
        end

        baseNode.param = param

        if self.btnKey ~= "" and self.btnKey == self.effectStr then
            self:addBtnEffect(baseNode)
        end
        -- 添加按钮动画
        if param.btnAni and param.btnAni ~= "" then
            local aniArr = string.split(param.btnAni,";")
            local aniType = aniArr[1]
            if aniType == "Particle" then
                self:addBtnParticle(baseNode)
            elseif aniType == "Spine" then
                --"Spine;HolyLand_face;skinparticle/guideCircle;sk_guideCircle;0.5"
                local scaleNum = aniArr[5]
                self:addBtnSpine(baseNode,aniArr[2],aniArr[3],aniArr[4],scaleNum)
            end
        end
        --   self:addBreathFadeAnimation(baseNode, 0, 1.0, true)

        if param.afterCreateCall then
            param.afterCreateCall(baseNode)
        end
    end
    return 
end


function BuildingAddBtn:addBreathFadeAnimation(sprite, minOpacity, duration)
    -- 参数默认值（合理的默认值保证开箱即用）
    minOpacity = minOpacity or 150    -- 最小透明度，值越小「隐」的效果越明显
    duration = duration or 1.0        -- 单次呼吸（隐+显）总时长
 



    -- 记录精灵原始透明度（动画停止后还原）
    local originOpacity = sprite:getOpacity()
    -- 确保最小透明度在合法范围（0-255）
    minOpacity = math.max(0, math.min(255, minOpacity))

 
     local sequene = cc.Sequence:create(cc.FadeTo:create(duration, 100), cc.FadeTo:create(duration, 255))
           
  

    -- 设置循环（无限循环/单次播放）
    local breathAction = cc.RepeatForever:create(sequene)

    -- 执行动画
    sprite:runAction(breathAction)

    -- 返回动画对象（方便外部精准控制）
    return breathAction
end

function BuildingAddBtn:createAllBtns()
    local realBtnsParam = {}
    for index, param in ipairs(self.m_btnParamArr) do
        local btnKey = param.btnKey
        local limitData = param.limitData
        local preBtnKey = limitData and limitData.preBtnKey or nil
        local needCreate = true
        if btnKey ~= nil and btnKey ~= "" and preBtnKey then
            local preBtnParam = self.m_btnParamMap[preBtnKey]
            -- 当前按钮依赖的上一个按钮没开，则无需创建当前按钮
            if preBtnParam and not preBtnParam.isOpen then
                needCreate = false
            end
        end

        if needCreate then
            table.insert(realBtnsParam, param)
        end
    end
    
    -- 增加排序，未解锁功能处于最后
    table.stable_sort(realBtnsParam, function (left, right)
        if left and right then
            if left.isUnlock == right.isUnlock then
                return false
            else
                return not left.isUnlock
            end
        end
    end)

    for _, param in ipairs(realBtnsParam) do
        self:createBtn(param)
    end
end

function BuildingAddBtn:checkOpenLimit(btnKey)
    if not btnKey or btnKey == "" then
        return true
    end

    local limitData = self.funBuildBtnManager:getButtonLimit(self.buildType, btnKey)
    --[[
        buildType   建筑类型
        btnKey      按钮名
        show        是否显示    0 = 不显示， 1 = 显示
        limitType   限制类型    1 = 建筑等级，2 = 创角时间（单位是小时）
        limitValue  限制数值
    ]]
    if limitData then
        if not limitData.show then
            return false
        end

        if limitData.limitType == BuildBtnLimitType.LEVEL then
            -- 主城等级
            local mainCityLv = FunBuildController:call("getMainCityLv")
            if mainCityLv == 30 then
                mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
            end
            return mainCityLv >= limitData.limitValue, limitData
        elseif limitData.limitType == BuildBtnLimitType.REG_TIME then
            -- 创角时间
            local regHours = math.floor(PlayerInfoController:getRegTime() / 1000 / 3600)
            return regHours >= limitData.limitValue, limitData
        end
    end

    return true
end

function BuildingAddBtn:addBtnEvent(btn, callback)
    local function realCallback(pSender, event)
        pSender:getParent():setTouchScaled(UseScaleType[event] ~= nil)

        if event ~= cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE then
            return
        end

        SoundController:call("playEffects", SFX_UI_CONFIRM_CLICK)
        callback(pSender, event)
    end
    
    for _, eventType in ipairs(AllButtonEvent) do
        btn:addHandleOfControlEvent(realCallback, eventType)
    end
end

function BuildingAddBtn:addBtnEffect(baseNode)
    if baseNode then
        local sp1 = CCLoadSprite:createSprite("build_btn_effect.png")
        local sp2 = CCLoadSprite:createSprite("build_btn_effect.png")
        sp1:setScale(1.8)
        sp1:setColor(cc.c3b(255, 169, 0))
        sp2:setScale(1.8)
        sp2:setColor(cc.c3b(255, 214, 0))
        sp2:setOpacity(180)

        local function runAction(sp)
            local fadeOut = cc.FadeOut:create(0.75)
            local fadeIn = cc.FadeIn:create(0.75)
            local seq = cc.Sequence:create(fadeOut, fadeIn)
            local forever = cc.RepeatForever:create(seq)
            sp:stopAllActions()
            sp:runAction(forever)
        end

        runAction(sp1)
        runAction(sp2)

        local effect = ParticleController:call("createParticle", "buildButton")
        baseNode:addChild(sp1)
        baseNode:addChild(sp2)
        baseNode:addChild(effect)
    end
end

function BuildingAddBtn:getBtnNum()
    return 0
end

function BuildingAddBtn:getBtnList()
    return self.btnList
end

function BuildingAddBtn:hideSelf()
    self:setVisible(false)
    self.manager:clearShowBtn()

    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("hideBuildBtnView")
        imscene:call("stopShadow", self.buildKey)
        imscene:call("onResetLastBuildId")
    end
end

function BuildingAddBtn:showAni(param)
    local intObj = tolua.cast(param, "CCInteger")
	if param and intObj then
		local aniType = intObj:getValue()
        for i, btn in pairs(self.btnList) do
            self:playAni(btn, aniType,i)
        end

        if aniType == 1 then
            self.manager:clearShowBtn()
        end
    end
end

function BuildingAddBtn:playAni(node, aniType,i)
    if aniType == 0 then
        local fadeIn = cc.ScaleTo:create(fadeInTime, node:getScale())
        local moveBy = cc.MoveBy:create(fadeInTime, ccp(0, -100))
        local spawn = cc.Spawn:create(fadeIn, moveBy)

        local seq = cc.Sequence:create(spawn, cc.CallFunc:create(function ()
           
          
        end))
        node:stopAllActions()
        node:setScale(0)
        node:runAction(seq)
        node:setPositionY(node:getPositionY() + 100)
    else
        local fadeOut = cc.ScaleTo:create(fadeOutTime, 0)
        node:stopAllActions()
        -- node:setScale(1)
        node:runAction(fadeOut)
    end
end

-- function BuildingAddBtn:adjust4work(param)
--     local cbtnNum = param:valueForKey("num"):getCString()
--     if param and cbtnNum then
--         self:adapt4CBtnNum(tonumber(cbtnNum),param)
--     end
-- end

function BuildingAddBtn:showButtonGuideSpine(node,pos)
    local p = pos or ccp(40,40)
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/guideCircle.json"
    local _spineAtlas = _rootPath .. "sk_guideCircle.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
           animationObj:setToSetupPose()
           animationObj:setAnimation(0, "animation", true)
           node:addChild(animationObj)
           animationObj:setPosition(p)
           animationObj:setTag(9999)
           animationObj:setScale(0.5)
        --    local function playResult ()
        --         animationObj:removeFromParent()
        --    end
        --    runTimeDelayFunc(self, playResult, 3)
            return animationObj
        end
    end

   return nil
end


function BuildingAddBtn:deleteEffect()

    for _, effect in pairs(self.afterCreateAction) do
        if effect then
            effect:stopAllActions()
            effect:removeFromParent()
        end 
    end
end 

function BuildingAddBtn:addBtnParticle(baseNode)
    for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			baseNode:addChild(particle)
		end
	end
end

function BuildingAddBtn:addBtnSpine(baseNode,resName,jsonName,atlasName,scaleNum)
    CCLoadSprite:call("loadDynamicResourceByName", resName)
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath ..jsonName..".json"
    local _spineAtlas = _rootPath .. atlasName..".atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
            local loopState = isLoop or true
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "animation", loopState)
            if scaleNum then
                animationObj:setScale(scaleNum)
            end
            baseNode:addChild(animationObj)
            return animationObj
        end
    end
    return nil
end

function BuildingAddBtn:onEnter()
    -- local function callback(param) self:showAni(param) end
    -- local handler = self:registerHandler(callback)
    registerScriptObserver(self, self.showAni, "msg_stop_questani")
    
    registerScriptObserver(self, self.deleteEffect, "Msg_Outland_Delect_Effect")
    --建筑正在升级或者建筑功能队列正在工作
    -- local function callback2(param) self:adjust4work(param) end
    -- local handler2 = self:registerHandler(callback2)
    -- CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg_build_working")
    self:openScheduleId()
    self:onEnter2()
    
end

function BuildingAddBtn:onCleanUp()
    unregisterScriptObserver(self, "msg_stop_questani")
    unregisterScriptObserver(self, "Msg_Outland_Delect_Effect")
    self:closeScheduleId()
end

function BuildingAddBtn:onExit()
    unregisterScriptObserver(self, "msg_stop_questani")
    self:closeScheduleId()
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_build_working")
    self:onExit2()
end

function BuildingAddBtn:getBtn(index)
    if self["btnNode" .. index] then
        return self["btnNode" .. index]:getChildByTag(BUILD_BTN_TAG)
    end
end

function BuildingAddBtn:getGuideNodeByKey(key)
    if string.isNilOrEmpty(key) == false then
        local view = require("game.buildingBtns_v2021.FunBuildBtnsViewManager").getInstance():getFunBuildBtnsView()
        if view and view:isInit() then
            local node = self.btnKeyList[key]
            local btn = node:getChildByTag(BUILD_BTN_TAG)
            -- 返回btn，否则引导的手指位置不对
            return btn
        end
    end
end

function BuildingAddBtn:getNodeByKey(key)
    if key then
        return self.btnKeyList[key]
    end
end

function BuildingAddBtn:onEnter2()
    dump("override me if necessary")
end

function BuildingAddBtn:onExit2()
    dump("override me if necessary")
end

--添加扩建按钮
function BuildingAddBtn:addExtensionBtn()
    local buildKey = self.param:valueForKey("buildKey"):intValue()
    if DataController.ExtensionDataController:checkBuildExtensionIsOpen(buildKey) then
        local openExtension = function()
            self:hideSelf()
            DataController.ExtensionDataController:openMainView(buildKey)
            LogController:sendUserBehaviorEvent("building", 2, tostring(math.floor(buildKey / 1000)), "expand")
        end
        self:addBtn({
            icon = "icon_buildExtension.png",
            text = "194000",
            callback = openExtension,
            btnKey = "buildExtension",
        })
    end
end

-- 添加自定义按钮
function BuildingAddBtn:addCustomBtn( conditionFunc,dynRes,iconName,defaultIcon,text,btnKey,clickFunc )
    if conditionFunc() then
        CCLoadSprite:call("loadDynamicResourceByName", dynRes)
        local _,def = utils.getSafeSprite( iconName, defaultIcon )
        iconName = def and defaultIcon or iconName
        self:addBtn({
            icon = iconName,
            text = text,
            callback = function (  )
                self:hideSelf()
                if clickFunc then
                    clickFunc()
                end
            end,
            btnKey = btnKey,
        })
    end
end


function BuildingAddBtn:getSPDTypeByBuildingState()
    local speedType = 0
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
    if not buildInfo then
        return speedType
    end

    local buildState = buildInfo:getProperty("state")
    if buildState == FUN_BUILD_UPING or buildState == FUN_BUILD_CREATE or buildState == FUN_BUILD_INIT then
        speedType = ItemSpdMenu.ItemSpdMenu_City
    elseif buildState == FUN_BUILD_NORMAL then
        if self.buildType and SpeedTypeForNormal[self.buildType] then
            speedType = SpeedTypeForNormal[self.buildType]
        end
    end

    return speedType
end

function BuildingAddBtn:getBuildingQueueId()
    local queueId = QID_MAX
    local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", self.buildType)
    if qType > 0 then -- 判断是否是 特殊建筑，并取得是否有正在工作的 队列
        queueId = QueueController:call("getMinTimeQidByType", qType)
    end

    if self.buildType == FUN_BUILD_TRAINFIELD then -- 校场
        queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ARMORY)
        if queueId == QID_MAX then
            queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ARMY_REFORM)
        end
    elseif self.buildType == FUN_BUILD_NEWARMY then -- 戒律大厅
        queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_NEWARMY)
        if queueId == QID_MAX then
            queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ANGLE_ARMY_TRAIN)
        end
    end
    
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
    if not buildInfo then
        return QID_MAX
    end

    local buildState = buildInfo:getProperty("state")
    if buildState ~= FUN_BUILD_NORMAL then
        queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING, CC_ITOA(self.buildKey))
    end

    return queueId
end

-- 详情按钮 其他建筑基本通用，不包含文明堡垒
function BuildingAddBtn:addDetailBtn()
    -- 详情
    self:addBtn({
        icon = "build_info_icon.png",
        text = "102271",    --102271=详情
        btnKey = "detail",
        needGuide = true,
        callback = function()
            self:hideSelf()
            
            CCSafeNotificationCenter:postNotification(MSG_MAINSCENCE_SAVEPOS)
            local buildId = self.buildKey/1000
            local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
            if layer then
                layer:call("onMoveToBuildAndOpen", self.buildKey, 1)
            end

            local dict = CCDictionary:create()
            dict:setObject(CCString:create("openFunBuildView"), "name")
            dict:setObject(CCString:create(self.buildKey), "buildingKey")
            LuaController:call("openPopViewInLua", dict)

            LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(buildId), "info");
            CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create(string.format("BU_%d_detail", self.buildType)))
        end,
    })
end


function BuildingAddBtn:addGoldSpeedBtn(goldCost)
    if goldCost > 0 then
        self:addBtn({
            icon = "ui_gold.png",
            iconSize = 50,
            text = "104903",  --104903=加速
            btnKey = "cd",
            needGuide = true,
            callback = function()
                self:onClickUpgradeOrSpeedByGoldBtn()
            end,
            afterCreateCall = function(btnNode)
                if btnNode then
                    local goldLabel = CCLabelIF:call("create1", tostring(goldCost))
                    goldLabel:call("setFontSize", 20)
                    goldLabel:call("setHorizontalAlignment", cc.TEXT_ALIGNMENT_CENTER)
                    goldLabel:setColor(cc.c3b(245, 178, 0))
                    goldLabel:setPosition(cc.p(0, 35))
                    btnNode:addChild(goldLabel)
                end
            end
        })
    end
end


-- building 散表 unlock_condition：按当前等级匹配明细散落，不满足则不透出升级按钮
function BuildingAddBtn:canShowBuildingUpgradeByUnlock(currentBuildLevel)
    local UnlockController, UnlockTrace, BuildingUnlockScatter = getUnlockModules()
    if not UnlockController or not BuildingUnlockScatter then
        return true
    end

    local okRun, ret = pcall(function()
        UnlockTrace.print(
            "building_btn_gate_enter",
            "buildType=" .. tostring(self.buildType),
            "buildKey=" .. tostring(self.buildKey),
            "currentLevel=" .. tostring(currentBuildLevel)
        )
        if not UnlockController.isUnlockConditionEnabled() then
            UnlockTrace.print("building_btn_gate", "show_upgrade=true", "reason=unlock_switch_off_bypass")
            return true
        end

        local spec, scatterSegments = BuildingUnlockScatter.getScatterSpecForLevel(self.buildType, currentBuildLevel)
        if spec == nil then
            local hasRules = false
            if type(BuildingUnlockScatter.hasAnyUnlockRuleForBuildType) == "function" then
                hasRules = not not BuildingUnlockScatter.hasAnyUnlockRuleForBuildType(self.buildType)
            elseif type(BuildingUnlockScatter.getLevelScatterMap) == "function" then
                local map = BuildingUnlockScatter.getLevelScatterMap(self.buildType)
                hasRules = map ~= nil and next(map) ~= nil
            end
            if hasRules then
                UnlockTrace.print("building_btn_gate", "show_upgrade=false", "reason=no_rule_for_this_level")
                return false
            end
            UnlockTrace.print("building_btn_gate", "show_upgrade=true", "reason=no_unlock_condition_for_building")
            return true
        end

        local passed = BuildingUnlockScatter.checkScatterPassed(spec, scatterSegments)
        UnlockTrace.print(
            "building_btn_gate",
            "show_upgrade=" .. tostring(passed),
            "reason=detail_check"
        )
        return passed == true
    end)

    if not okRun then
        return true
    end
    return ret == true
end

-- 升级 / 加速按钮
function BuildingAddBtn:addUpgradeOrSpeedBtn()
    local queueId = self:getBuildingQueueId()
    
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
    if not buildInfo then
        return
    end
    
    local buildState = buildInfo:getProperty("state")

    if buildState == FUN_BUILD_NORMAL then
        if queueId == QID_MAX then
            local buildLevel = buildInfo:getProperty("level")
            local buildMaxLv = buildInfo:getProperty("maxLv")
            
            local building_Miracle_open = FunBuildController:call("getInstance"):getProperty("building_Miracle_open")
            if (buildLevel >= 30 or self.buildType == FUN_BUILD_QIJI) and building_Miracle_open then
                if not self:canShowBuildingUpgradeByUnlock(buildLevel) then
                    return
                end

                if buildInfo:getProperty("starNum") >= buildInfo:getProperty("starMax") and isFunOpenByKey("building_honor6_hide") then
                    return
                else
                    local btnTitle
                    local btnKey
                    local btnIcon = "rongyuxunzhang_UP.png"
                    -- local needGuide = false

                    -- 显示升级还是解锁按钮
                    local buildUuid = buildInfo:getProperty("uuid")
                    local isNeedUnlock = require("game.Glory6.Glory6Manager").isNeedUnlock(buildUuid)
                    if isNeedUnlock then
                        btnTitle = "102113"
                        btnKey = "unlock"
                    else
                        btnTitle = "160001"
                        btnKey = "up"
                        -- needGuide = true
                    end

                    -- 荣耀升级按钮
                    self:addBtn({
                        icon = btnIcon,
                        text = btnTitle,
                        btnKey = btnKey,
                        -- needGuide = needGuide,
                        callback = function()
                            self:onClickUpgradeOrSpeedByGoldBtn()
                        end,
                    })
                end
            else
                if buildMaxLv > 0 and buildMaxLv <= buildLevel and isFunOpenByKey("building_honor6_hide") then
                    return
                elseif not self:canShowBuildingUpgradeByUnlock(buildLevel) then
                    return
                else
                    -- 升级按钮
                    local upBtnParam = {
                        icon = "build_up_icon.png",
                        text = "102270",
                        btnKey = "up",
                        needGuide = true,
                        bindName = "BUILD_PUW_LEVELUP",
                        callback = function()
                            self:onClickUpgradeOrSpeedByGoldBtn()
                        end,
                    }
                    if CCCommonUtilsForLua:isFunOpenByKey("building_opt_upgrade_btnani") then
                        upBtnParam.btnAni = "Particle"
                    end
                    self:addBtn(upBtnParam)

                    -- if (m_info->level <= 3 && m_questType == 1) {
                    --     auto btnEffect = FunBuildBtnsEffect::create();
                    --     m_icon1Node->addChild(btnEffect);
                    -- }
                end
            end
        else  -- 建筑正在造兵 或者 正在研究
            -- 金币加速按钮
            if queueId ~= QID_MAX then
                local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
                local qInfo = queueInfos[queueId]
                local lastTime = qInfo:getProperty("finishTime") - getWorldTime()
                local goldCost = CCCommonUtilsForLua:call("getGoldByTime", lastTime, qInfo:getProperty("type"))

                if goldCost > 0 then
                    self:addGoldSpeedBtn(goldCost)
                end
            end

            -- 道具加速按钮
            local toolId = ToolController:call("getSPDItem", self:getSPDTypeByBuildingState(), isFunOpenByKey("speedup_new"))
            local toolInfo = ToolController:call("getToolInfoForLua", toolId)
            if toolInfo:call("getCNT") <= 0 and not isFunOpenByKey("speedup_new") then
                return
            end

            -- 加速按钮
            self:addBtn({
                icon = CCCommonUtilsForLua:call("getIcon", CC_ITOA(toolId)),
                text = "104903",  --104903=加速
                btnKey = "spd",
                needGuide = true,
                callback = function()
                    self:onClickSpeedByGoods()
                end,
            })
        end
    else  -- 升级 或者 建造中， 显示 秒建筑的 cd按钮
        queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING, CC_ITOA(self.buildKey))

        -- 金币加速按钮
        if queueId ~= QID_MAX then
            local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
            local qInfo = queueInfos[queueId]
            local lastTime = qInfo:getProperty("finishTime") - getWorldTime()
            local goldCost = CCCommonUtilsForLua:call("getGoldByTime", lastTime, qInfo:getProperty("type"))

            if goldCost > 0 then
                self:addGoldSpeedBtn(goldCost)
            end
        end

        -- 道具加速按钮
        local toolId = ToolController:call("getSPDItem", self:getSPDTypeByBuildingState(), isFunOpenByKey("speedup_new"))
        local toolInfo = ToolController:call("getToolInfoForLua", toolId)
        if toolInfo:call("getCNT") <= 0 and not isFunOpenByKey("speedup_new") then
            return
        end

        self:addBtn({
            icon = CCCommonUtilsForLua:call("getIcon", CC_ITOA(toolId)),
            text = "104903",  --104903=加速
            btnKey = "spd",
            needGuide = true,
            callback = function()
                self:onClickSpeedByGoods()
            end,
        })
    end
end

function BuildingAddBtn:onClickSpeedByGoods()
    self:hideSelf()
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
    if not buildInfo then
        return
    end

    local queueId = self:getBuildingQueueId()

    local buildState = buildInfo:getProperty("state")
    if buildState ~= FUN_BUILD_NORMAL then
        queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING, CC_ITOA(self.buildKey))
    end

    local speedType = self:getSPDTypeByBuildingState()
    local toolId = ToolController:call("getSPDItem", self:getSPDTypeByBuildingState(), isFunOpenByKey("speedup_new"))
    local toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(toolId))
    if toolInfo:getProperty("type") == ITEM_TYPE_SPD then  -- 加速道具
        if queueId ~= QID_MAX then
            if isFunOpenByKey("speedup_UI") then    --【Awen】新加速
                local view = Drequire('game.speedup.UseSpeedUpView').create(speedType, self.buildKey, queueId)
                PopupViewController:addPopupInView(view)
            elseif isFunOpenByKey("speedup_new") then
                local view = UseSpeedToolView:call("create", speedType, self.buildKey, queueId)
                PopupViewController:call("addPopupInView", view)
            else
                PropSpeedupView:call("show", speedType, self.buildKey, queueId)
            end
        end
    end
end

function BuildingAddBtn:onClickUpgradeOrSpeedByGoldBtn()
    self:hideSelf()
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
    if not buildInfo then
        return
    end

    local buildState = buildInfo:getProperty("state")
    local buildLevel = buildInfo:getProperty("level")
    local buildMaxLv = buildInfo:getProperty("maxLv")

    local queueId = self:getBuildingQueueId()

    if buildState == FUN_BUILD_NORMAL then
        if queueId == QID_MAX then
            -- TODO: 升星升级区别判断
            if buildMaxLv > 0 and buildMaxLv <= buildLevel then
                CCCommonUtilsForLua:call("flyHint", "", "", _lang("102103")) -- 102103=当前建筑已达到最大等级，无法继续升级！
            else
                local building_Miracle_open = FunBuildController:call("getInstance"):getProperty("building_Miracle_open")
                local MaxBuildLv = GlobalData:call("shared"):getProperty("MaxBuildLv")
                if not building_Miracle_open and buildLevel >=  MaxBuildLv then
                    CCCommonUtilsForLua:call("flyHint", "", "", _lang("102103"))
                elseif buildLevel >= 30 or self.buildType == FUN_BUILD_QIJI then -- 判断是要荣耀升星
                    if FunBuildController:call("checkOpenUpstar", self.buildType) then -- 建筑可以升级荣耀
                        if self.buildType == FUN_BUILD_WATCH_TOWER and isFunOpenByKey("glory_watchtower") == false then
                            CCCommonUtilsForLua:call("flyHint", "", "", _lang("160005"))
                            return
                        end

                        local starNum = buildInfo:getProperty("starNum")
                        if starNum >= buildInfo:getProperty("starMax") then -- 荣耀升级已满
                            local name = buildInfo:getProperty("name")
                            CCCommonUtilsForLua:call("flyHint", "", "", getLang("160021", getLang(name), CC_ITOA(starNum)))
                            return
                        else -- 荣耀升级未满
                            CCSafeNotificationCenter:postNotification(MSG_MAINSCENCE_SAVEPOS)
                            local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
                            if layer then
                                layer:call("onMoveToBuildAndOpen", self.buildKey, 1, 0.15, false, true) -- TYPE_POS_UP = 1
                            end
                            
                            local buildUuid = buildInfo:getProperty("uuid")
                            local isNeedUnlock = require("game.Glory6.Glory6Manager").isNeedUnlock(buildUuid)
                            if isNeedUnlock then
                                local view = Drequire("game.Glory6.Glory6UnlockView"):create(buildUuid, 1)
                                PopupViewController:addPopupInView(view)
                            else
                                local dict = CCDictionary:create()
                                dict:setObject(CCString:create("UpstarView"), "name")
                                dict:setObject(CCString:create(tostring(self.buildKey)), "buildKey")
                                -- dict:setObject(CCString:create(tostring(pos)), "pos")
                                LuaController:call("openPopViewInLua", dict)
                            end
                        end
                    else -- 建筑不能够升级荣耀
                        CCCommonUtilsForLua:call("flyHint", "", "", _lang("160005"))
                    end
                else -- 判断是要普通建筑升级
                    self:openBuildUpgradeView()
                end
            end
            CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create(string.format("BU_%d_up", self.buildType)))
            LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(self.buildType), "upgrade")
        else
            local m_gold = 0
            if queueId ~= QID_MAX then
                local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
                local qInfo = queueInfos[queueId]
                local lastTime = qInfo:getProperty("finishTime") - getWorldTime()
                m_gold = CCCommonUtilsForLua:call("getGoldByTime", lastTime, qInfo:getProperty("type"))
            end

            if PopupViewController:call("getCanPopPushView") then
                local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
                local useGoldCureCDTime = playerInfo:getProperty("useGoldCureCDTime")
                local left = useGoldCureCDTime - getWorldTime()
                local serverType = GlobalData:call("shared"):getProperty("serverType")
                if left > 0 and (serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL) and self.buildType == FUN_BUILD_HOSPITAL then
                    YesNoDialog:call("show", getLang("140192"))
                else
                    local function onCostGoldBack()
                        local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
                        if not buildInfo then
                            return
                        end

                        local buildState = buildInfo:getProperty("state")

                        local m_gold = 0
                        if queueId ~= QID_MAX then
                            local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
                            local qInfo = queueInfos[queueId]
                            local lastTime = qInfo:getProperty("finishTime") - getWorldTime()
                            m_gold = CCCommonUtilsForLua:call("getGoldByTime", lastTime, qInfo:getProperty("type"))
                        end

                        if buildState == FUN_BUILD_NORMAL then
                            if m_gold > 0 then
                                local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
                                if playerInfo:getProperty("gold") < m_gold then
                                    YesNoDialog:call("gotoPayTips")
                                    return
                                end
                            end
                            QueueController:call("startCCDQueue", queueId, "", false, m_gold, "", 1)
                        else
                            if FunBuildController:call("costCD", self.buildKey, "", m_gold) then
                            end
                        end
                    end
                    
                    local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
                    local qInfo = queueInfos[queueId]
                    local lastTime = qInfo:getProperty("finishTime") - getWorldTime()
                    local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", self.buildType)
                    YesNoDialog:call("showTimeEx", getLang("102283"), cc.CallFunc:create(onCostGoldBack), lastTime, getLang("104903"), false, 0, 0, qType)
                end
            else
                if m_gold > 0 then
                    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
                    if playerInfo:getProperty("gold") < m_gold then
                        YesNoDialog:call("gotoPayTips")
                        return
                    end
                end

                QueueController:call("startCCDQueue", queueId, "", false, m_gold, "", 1)
            end
        end
    else
        -- 升级 或者 建造中， 显示 秒建筑的 cd按钮
        local m_gold = 0
        if queueId ~= QID_MAX then
            local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
            local qInfo = queueInfos[queueId]
            local lastTime = qInfo:getProperty("finishTime") - getWorldTime()
            m_gold = CCCommonUtilsForLua:call("getGoldByTime", lastTime, qInfo:getProperty("type"))
        end

        if PopupViewController:call("getCanPopPushView") and m_gold > 0 then
            local function onCostGoldBack()
                local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
                if not buildInfo then
                    return
                end

                local buildState = buildInfo:getProperty("state")

                local m_gold = 0
                if queueId ~= QID_MAX then
                    local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
                    local qInfo = queueInfos[queueId]
                    local lastTime = qInfo:getProperty("finishTime") - getWorldTime()
                    m_gold = CCCommonUtilsForLua:call("getGoldByTime", lastTime, qInfo:getProperty("type"))
                end

                if buildState == FUN_BUILD_NORMAL then
                    if m_gold > 0 then
                        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
                        if playerInfo:getProperty("gold") < m_gold then
                            YesNoDialog:call("gotoPayTips")
                            return
                        end
                    end
                    QueueController:call("startCCDQueue", queueId, "", false, m_gold, "", 1)
                else
                    if FunBuildController:call("costCD", self.buildKey, "", m_gold) then
                    end
                end
            end

            local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
            local qInfo = queueInfos[queueId]
            local lastTime = qInfo:getProperty("finishTime") - getWorldTime()
            YesNoDialog:call("showTime", getLang("102283"), cc.CallFunc:create(onCostGoldBack), lastTime, getLang("104903"))
        else
            if FunBuildController:call("costCD", self.buildKey, "", m_gold) then
            end
        end
    end
end

-- 打开建筑升级
function BuildingAddBtn:openBuildUpgradeView()
    if CCCommonUtilsForLua:isFunOpenByKey("building_opt_upgrade") then
        local params = {buildId=self.buildKey, cityType=CityType.CityMain, pos=0}
        local view = Drequire("game.building.BuildUpgradeViewLua"):create(params)
        PopupViewController:addPopupInView(view)
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("BuildUpgradeView"), "name")
        dict:setObject(CCString:create(tostring(self.buildKey)), "buildId")
        dict:setObject(CCString:create(tostring(CityType.CityMain)), "cityType")
        dict:setObject(CCString:create("0"), "pos")
        LuaController:call("openPopViewInLua", dict)
    end
end

return BuildingAddBtn