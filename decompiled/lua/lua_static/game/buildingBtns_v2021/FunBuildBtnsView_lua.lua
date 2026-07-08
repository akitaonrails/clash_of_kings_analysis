--[[
    FunBuildBtnsView_lua
    建筑按钮
]]
local MSG_BUILD_STATE_LOCK  = "msg_build_state_lock"
local MSG_STOP_QUESTANI     = "msg_stop_questani"

local SpecialBuildName = {
    [SPE_BUILD_GOLD_BOX]    = "102375",    -- 酒馆
    [SPE_BUILD_SHIP]        = "101023",    -- 码头
    [SPE_BUILD_XIONGDI]     = "105358",    -- 兄弟会
    -- [SPE_BUILD_QIJI]     = "",          -- 奇迹
    [SPE_BUILD_FLOWERBEDS]  = "9900962",    -- 喷泉 
    [SPE_BUILD_MAIL]        = "101230",    -- 客服中心
    [SPE_BUILD_MERCHANTE]   = "133178",    -- 旅行商人
    [SPE_BUILD_PRESTIGE]    = "5530249",   -- 文明圣殿
    [SPE_BUILD_FLAG]        = "108557",    -- 旗帜
}


local SpecialBuildName_Green = {

    [SPE_BUILD_FLOWERBEDS]  = "164311",    -- 装扮
}

local FunBuildBtnsView_lua = class("FunBuildBtnsView_lua", cc.Layer)
ccb["FunBuildBtnsView_lua"] = ccb["FunBuildBtnsView_lua"] or {}

function FunBuildBtnsView_lua:create()
    local view = FunBuildBtnsView_lua.new()
    Drequire("game.buildingBtns_v2021.FunBuildBtnsView_lua_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function FunBuildBtnsView_lua:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "goods")

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)

    self.animationManager = ccb["FunBuildBtnsView_lua"]["mAnimationManager"]
    local animationFunc = function()
        local name = self.animationManager:getLastCompletedSequenceName()
        if name == "FadeOut" then
            self:doDirHide()
        elseif name == "FadeIn" then
            self.m_initEnd = true
        end
    end
    self.m_initEnd = false
    self.animationManager:setAnimationCompletedCallback(animationFunc)
    self:setScale(1.2)


    return true
end

function FunBuildBtnsView_lua:doDirHide()
    self:setVisible(false)
    CCSafeNotificationCenter:postNotification(MSG_BUILD_STATE_LOCK, CCInteger:create(0))
end

function FunBuildBtnsView_lua:onHide()
    if self.beUpBuildState then
        local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
        if layer then
            --- 替换成 postNotification
            local dict = CCDictionary:create()
            dict:setObject(CCInteger:create(self.m_buildingKey), "buildKey")
            dict:setObject(CCInteger:create(0), "state")
            CCSafeNotificationCenter:postNotification("ImperialScene::updateMoveUpBuildState", dict)
        end
        self.beUpBuildState = false
    end
    self.m_initEnd = false
    self.animationManager:runAnimationsForSequenceNamed("FadeOut")
    CCSafeNotificationCenter:postNotification(MSG_STOP_QUESTANI, CCInteger:create(1))
end

function FunBuildBtnsView_lua:GetBuildInfo()
    if self.m_buildingKey then
        return FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    end
end

function FunBuildBtnsView_lua:loadPosBtnCol()
    self.m_posBtnCol = {}
    local buildBtnsCol = CCCommonUtilsForLua:getGroupByKey("pos_btns_col")
    if buildBtnsCol then
        local RACE_TYPE = CCCommonUtilsForLua:call("RACETYPE")
        for key, value in pairs(buildBtnsCol) do
            if atoi(value["race"]) == RACE_TYPE then
                local tmp = string.split(value["pos"], "|")
                for index, tmpStr in ipairs(tmp) do
                    local tmp2 = string.split(tmpStr, ";")
                    self.m_posBtnCol[atoi(tmp2[1])] = #tmp2 > 1 and atoi(tmp2[2]) or 4
                end
                break
            end
        end
    end
end

function FunBuildBtnsView_lua:getBtnColCount(pos)
    if not self.m_posBtnCol then
        self:loadPosBtnCol()
    end
    
    return self.m_posBtnCol[pos] or 0
end

function FunBuildBtnsView_lua:onShow(isSpecial, buildId, questType)
    self.beUpBuildState = false
    if buildId/1000 == FUN_BUILD_SCIENE then
        CCSafeNotificationCenter:postNotification(MSG_BUILD_STATE_LOCK, CCInteger:create(1))
        local mainLevel = FunBuildController:call("getMainCityLv")
        if mainLevel >= 10 and isFunOpenByKey("magic_skill") and not FunBuildController:call("IsHaveRecordeByKey", "magic_guide") then
            FunBuildController:call("SendRecordeToServer", "magic_guide")
        end
    end
    
    self.m_initEnd = false
    self.guidKey = ""
    -- m_toolInfoId = 0;
    self.m_questType = questType or -1
    self.m_luaBtnNum = 0
    self.ui.m_toolNode:removeChildByTag(686868)
    -- isShowResAcc = true;
  
    -- 收到服务器消息之后重置标志
    local flag = FunBuildController:call("isWaitServerFlag", buildId)
    if flag then
        dump("onShow isWaitServerFlag!!!")
        return
    end
    
    self.m_buildingKey = buildId
    local buildState = nil
    if isSpecial then
        self.buildType = self.m_buildingKey

        -- --崔家豪，旅行商人标题名
        if AvatarController:getInstance():isFunOpenSkinMall() then
            -- self.ui.m_nameLabel:setString(getLang('9900962'))
            local isGreen = GlobalDataCtr.checkIsGreenServer()      
            
            local name = nil 
            if  isGreen then 
                name = SpecialBuildName_Green[self.buildType]
            end 
            
            if name then 
                self.ui.m_nameLabel:setString(getLang(name))
            else  
                self.ui.m_nameLabel:setString(getLang(SpecialBuildName[self.buildType]))
            end 
           
        else
            self.ui.m_nameLabel:setString(getLang(SpecialBuildName[self.buildType]))
        end
    else
        self.buildType = math.floor(self.m_buildingKey/1000)
        local buildInfo = self:GetBuildInfo()
        if not buildInfo then
            return
        end

        self.ui.m_nameLabel:setString(getLang(buildInfo:getProperty("name")))
        buildState = buildInfo:getProperty("state")
    end
    
    self.ui.m_toolNode:setVisible(false)
    self.m_queueId = QID_MAX
    local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", self.buildType)
    if qType > 0 then -- 判断是否是 特殊建筑，并取得是否有正在工作的 队列
        self.m_queueId = QueueController:call("getMinTimeQidByType", qType)
    end

    if self.buildType == FUN_BUILD_TRAINFIELD then -- 校场
        self.m_queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ARMORY)
        if self.m_queueId == QID_MAX then
            self.m_queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ARMY_REFORM)
        end
    elseif self.buildType == FUN_BUILD_NEWARMY then -- 戒律大厅
        self.m_queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_NEWARMY)
        if self.m_queueId == QID_MAX then
            self.m_queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ANGLE_ARMY_TRAIN)
        end
    end

    if buildState ~= FUN_BUILD_NORMAL then
        self.m_queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING, CC_ITOA(self.m_buildingKey))
    end
    
    local cellCnt = 2
    
    -- 建筑按钮部分走lua
    local trans = CCDictionary:create()
    trans:setObject(self.ui.m_toolNode, "btnNode")
    trans:setObject(CCString:create(CC_ITOA(self.buildType)), "buildType")
    trans:setObject(CCString:create(CC_ITOA(self.m_buildingKey)), "buildKey")
    trans:setObject(CCString:create(CC_ITOA(self.m_questType)), "effectIndex")
    self.m_btnManager = require("game.buildingBtns_v2021.BuildingBtnManager").getInstance()
    self.m_btnManager:addBtn(trans)
    self.m_luaBtnNum = trans:valueForKey("btnNum"):intValue()
    local luaAddBtnNum = trans:valueForKey("addBtnNum"):intValue()
    
    -- m_IncreasedNode->setVisible(false);

    self.m_btnNum = self.m_luaBtnNum
    if not isFunOpenByKey("NewBuildBtnConfig") then
        self:setVisible(true)
        self:onShowInfo()
        
    else
        self:setVisible(true)
        self:onShowInfo()
        

        local nodeVer = {}
        for index = 1, luaAddBtnNum do
            local btnNode = trans:objectForKey("addBtn"..CC_ITOA(index))
            if btnNode then
                table.insert(nodeVer, btnNode)
            end
        end
        
        -- 坐标顺序为 2(详情)、1(升级)、5(基本上为加速专用|偶尔用于资源产量翻倍)、3、4、6、7
        local pos = {
            {ccp(0, -16)},
            {ccp(-52, -10),  ccp(52, -10)},
            {ccp(-107, 6),   ccp(0, -16),    ccp(107, 6)},
            {ccp(-156, 30),  ccp(-52, -10),  ccp(52, -10),  ccp(156, 30)},
            {ccp(-200, 60),  ccp(-107, 6),   ccp(0, -16),   ccp(107, 6),    ccp(200, 60)},
            {ccp(-240, 110), ccp(-156, 30),  ccp(-52, -10), ccp(52, -10),   ccp(156, 30),   ccp(240, 110)},
            {ccp(0, 130),    ccp(-240, 110), ccp(-156, 30), ccp(-52, -10),  ccp(52, -10),   ccp(156, 30),   ccp(240, 110)},
        }
        
        -- 重新获取lua端按钮数量，如：医院在治疗状态下会变化
        local transNew = CCDictionary:create()
        self.m_btnManager:fireCommonEvent("onBuildingBtn", "getBtnNum", transNew)
        self.m_luaBtnNum = transNew:valueForKey("btnNum"):intValue()
        
        local buildpos = self.m_buildingKey % 1000
        local colCount = self:getBtnColCount(buildpos)
        if colCount == 0 then
            colCount = 6
        end

        cellCnt = #nodeVer
        if cellCnt <= colCount then
            for j = 1, cellCnt do
                nodeVer[j]:setScale(1)
                nodeVer[j]:setPosition(pos[cellCnt][j])
            end
        else
            self.beUpBuildState = true
            -- 按钮大于6个的，按顺序前面的排第一排，且按钮缩小一点
            if cellCnt > 12 then
                -- 这个已经不能忍了，抛弃
                for i = 13, cellCnt do
                    nodeVer[i]:setVisible(false)
                end
                cellCnt = 12
            end

            local offset = cellCnt - colCount
            for i = 1, offset do
                nodeVer[i]:setScale(0.8)
                local off = ((offset - 1)/2 - (i - 1)) * 20
                local tempPos = pos[offset][i]
                nodeVer[i]:setPosition(ccp(tempPos.x + off, tempPos.y + 120 - math.abs(offset/2)*10))
            end

            for j = offset + 1, cellCnt do
                nodeVer[j]:setScale(1)
                nodeVer[j]:setPosition(pos[cellCnt - offset][j - offset])
            end
        end
    end


    if self.beUpBuildState then
        local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
        if layer then
            --- 替换成 postNotification
            local dict = CCDictionary:create()
            dict:setObject(CCInteger:create(self.m_buildingKey), "buildKey")
            dict:setObject(CCInteger:create(1), "state")
            CCSafeNotificationCenter:postNotification("ImperialScene::updateMoveUpBuildState", dict)
        end
    end
    
    self.animationManager:runAnimationsForSequenceNamed("FadeIn")
    CCSafeNotificationCenter:postNotification(MSG_STOP_QUESTANI, CCInteger:create(0))

    local imscene = ImperialScene:call("getInstance")
    if imscene then
        imscene:call("setQuestEffect", 0)
    end
end

function FunBuildBtnsView_lua:onHideShadow()
    
end

function FunBuildBtnsView_lua:onShowInfo()
    self.ui.m_toolNode:setVisible(true)
    self.ui.m_mainNode:setPosition(cc.p(40, 80))

    if self.m_buildingKey == SPE_BUILD_FLOWERBEDS then
        self.ui.m_mainNode:setPosition(cc.p(40, -50))
    elseif self.buildType == SPE_BUILD_GOLD_BOX then
        self.ui.m_toolNode:setPositionY(-100)
        self.ui.m_nameNode:setPositionY(330)
    else
        local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
        local buildState = FUN_BUILD_NORMAL
        if buildInfo then
            buildState = buildInfo:getProperty("state")
        end
    
        self.ui.m_toolNode:setPositionY(-70)
        self.ui.m_nameNode:setPositionY(250)
        if buildState == FUN_BUILD_NORMAL then
            local queueId = self:getBuildingQueueId()
            if queueId == QID_MAX then
                self.ui.m_toolNode:setPositionY(0)
                self.ui.m_nameNode:setPositionY(250)

                if self.buildType == FUN_BUILD_WOOD or self.buildType == FUN_BUILD_STONE or self.buildType == FUN_BUILD_IRON or self.buildType == FUN_BUILD_FOOD or self.buildType == FUN_BUILD_BARRACK or self.buildType == FUN_BUILD_HOSPITAL or self.buildType == FUN_BUILD_SCIENCESTONE then
                    self.ui.m_toolNode:setPositionY(-20)
                    self.ui.m_nameNode:setPositionY(200)
                elseif self.buildType == FUN_BUILD_ARTILLERY then -- 火器营
                    self.ui.m_toolNode:setPositionY(250)
                    self.ui.m_nameNode:setPositionY(350)
                elseif self.buildType == FUN_BUILD_WORKSHOP then -- 作坊
                    self.ui.m_toolNode:setPositionY(-120)
                    self.ui.m_nameNode:setPositionY(220)
                end
            else  -- 建筑正在造兵 或者 正在研究
                self.ui.m_toolNode:setPositionY(-70)
                self.ui.m_nameNode:setPositionY(330)
                if self.buildType == FUN_BUILD_HOSPITAL then
                    self.ui.m_toolNode:setPositionY(-20)
                    self.ui.m_nameNode:setPositionY(260)
                elseif self.buildType == FUN_BUILD_ARTILLERY then -- 火器营
                    self.ui.m_toolNode:setPositionY(250)
                    self.ui.m_nameNode:setPositionY(350)
                end
            end
        else  -- 升级 或者 建造中， 显示 秒建筑的 cd按钮
            self.ui.m_toolNode:setPositionY(-70)
            self.ui.m_nameNode:setPositionY(330)

            if self.buildType == FUN_BUILD_WOOD or self.buildType == FUN_BUILD_STONE or self.buildType == FUN_BUILD_IRON or self.buildType == FUN_BUILD_FOOD or self.buildType == FUN_BUILD_BARRACK or self.buildType == FUN_BUILD_HOSPITAL or self.buildType == FUN_BUILD_SCIENCESTONE then
                self.ui.m_toolNode:setPositionY(-70)
                self.ui.m_nameNode:setPositionY(200)
            end
        end
    end

    self:onEnterFrame()
end

function FunBuildBtnsView_lua:getBuildingQueueId()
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
    
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    if not buildInfo then
        return QID_MAX
    end

    local buildState = buildInfo:getProperty("state")
    if buildState ~= FUN_BUILD_NORMAL then
        queueId = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING, CC_ITOA(self.m_buildingKey))
    end

    return queueId
end

function FunBuildBtnsView_lua:onEnterFrame(dt)
    if self:isVisible() then
        if self.m_queueId ~= QID_MAX then
            local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
            local qInfo = queueInfos[self.m_queueId]
            local lastTime = qInfo:getProperty("finishTime") - getWorldTime()
            local qType = qInfo:getProperty("type")
            local goldCost = CCCommonUtilsForLua:call("getGoldByTime", lastTime, qType)

            if qType == QueueType.TYPE_BUILDING then
                if lastTime <= GlobalData:call("shared"):getProperty("freeSpdT") then
                    goldCost = 0
                    self:doDirHide()
                end
            end

            if lastTime <= 0 and qType ~= QueueType.TYPE_BUILDING then
                local imscene = ImperialScene:call("getInstance")
                if imscene then
                    imscene:call("setUnMoveScence", false)
                end
                CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create(string.format("BU_%d_cd", self.buildType)))
                self:doDirHide()
            end
        end
    end
end

function FunBuildBtnsView_lua:onEnter()

end

function FunBuildBtnsView_lua:onExit()

end

function FunBuildBtnsView_lua:onCleanup()
    require("game.buildingBtns_v2021.FunBuildBtnsViewManager").getInstance():clearFunBuildBtnsView()
end

function FunBuildBtnsView_lua:onTouchBegan(x, y)
    return self:isVisible() and isTouchInside(self.ui.m_touchNode, x, y)
end

function FunBuildBtnsView_lua:onTouchMoved(x, y)

end

function FunBuildBtnsView_lua:onTouchEnded(x, y)

end

-- 引导相关
function FunBuildBtnsView_lua:getGuideNode(_key)
    if self.m_initEnd and self:isVisible() and self.ui.m_toolNode:isVisible() and self.ui.m_toolNode:getScale()>=1.0 then
        self.guidKey = _key
        return self.m_btnManager:getGuideNodeByKey(_key)
    end
end

function FunBuildBtnsView_lua:isInit()
    return self.m_initEnd
end

return FunBuildBtnsView_lua
