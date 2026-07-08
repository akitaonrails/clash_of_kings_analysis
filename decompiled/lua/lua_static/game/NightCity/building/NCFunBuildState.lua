-- @Author: yanwei
-- @Date: 2021-05-13 17:36:49
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-13 17:36:49
-- 建筑上的状态  进度条、气泡等
local NCFunBuildState = class('NCFunBuildState', cc.Node)

function NCFunBuildState:ctor(buildingKey, funBuild)
    CCBLoadFile('NCFunBuildState', self)
    self:initBuildState(buildingKey, funBuild)
end

function NCFunBuildState:initBuildState(buildingKey, funBuild)
    self.m_buildingKey = buildingKey
    self.m_funbuild = funBuild
    self.m_buildInfo = FunBuildController:call("getFunbuildForLua", buildingKey)
    
    registerNodeEventHandler(self)

    self.m_helpNode:setVisible(false)
    self.m_upNode:setVisible(false)
    self.m_bubbleNode:setVisible(false)
    self.m_msgNode:setVisible(false)
    self.m_bar2:setVisible(false)
    local tIcon = CCLoadSprite:createSprite("icon_shengji1.png")
    self.m_iconNode:addChild(tIcon)
    self.m_qid = QID_MAX

    self.m_allianceHelpMinTime = 0
    self.helpFunOn = CCCommonUtilsForLua:isFunOpenByKey("alliances_help_min_time")
    if self.helpFunOn then
        self.m_allianceHelpMinTime = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliances_help_min_time", "k1"))
    end

    self:initBubble()
    self:onCheckBubble()
end

function NCFunBuildState:onEnterFrame(dt)
    -- uping
    self.m_helpNode:setVisible(false)
    self.m_upNode:setVisible(false)

    self.m_buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    local state = self.m_buildInfo:getProperty("state")
    local tmpSt = false
    if state == FUN_BUILD_UPING or state == FUN_BUILD_DESTROY then
        self.m_upNode:setVisible(true)

        local updateTime = self.m_buildInfo:getProperty("updateTime")
        local nowTime = getWorldTime()
        
        if updateTime <= nowTime then
            tmpSt = true
            state = FUN_BUILD_UPING_END
            self.m_buildInfo:setProperty("state", state)
        end
            
        -- 刷新
        if self.m_qid == QID_MAX then
            self.m_qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING, tostring(self.m_buildingKey))
        end

        local qInfo = QueueController:call("getQueueInfoByQid", self.m_qid)
        if not qInfo then return end
        
        local totalTime = qInfo:getProperty("totalTime")
        
        local leftTime = qInfo:getProperty("finishTime") - nowTime
        leftTime = math.max(leftTime, 0)
        totalTime = math.max(totalTime, 0)
        local pro = (totalTime - leftTime) / totalTime
        if pro > 1 then pro = 1 end
        if pro < 0 then pro = 0 end
        self.m_bar:setScaleX(pro)
        self.m_bar:setVisible(true)
        self.m_bar2:setVisible(false)
        self.m_timeLabel:setString(format_time(leftTime))

        local freeSpdT = GlobalData:call("shared"):getProperty("freeSpdT")
        if leftTime <= freeSpdT then
            self.m_bar:setVisible(false)
            self.m_bar2:setVisible(true)
            self.m_bar2:setScaleX(pro)
            self:showFreeBubble()
        end

        self:onCheckAllianceHelp()
    end

    --队列取消转为正常状态
    if state == FUN_BUILD_CANCEL_OTH then
        state = FUN_BUILD_NORMAL
        self.m_buildInfo:setProperty("state", state)
    end

    if state == FUN_BUILD_NORMAL then
        self.m_freeTouchNode:removeAllChildren()
        self.m_freeNode:setVisible(false)
    end

    if state == FUN_BUILD_UPING_END then
        if FunBuildController:call("completeUpOrCreate", self.m_buildingKey, true) then
            self.m_funbuild:onPlayUpEnd()
            if tmpSt then
                FunBuildController:call("startFinish", self.m_buildingKey)
            else
                local qid = QueueController:call("getQueueQidByKey", tostring(self.m_buildingKey))
                QueueController:call("startFinishQueue", qid, false)
                CCSafeNotificationCenter:postNotification("msg_refreash_build_upgrade",CCString:create(self.m_buildingKey))
                CCSafeNotificationCenter:postNotification("msg_refreash_prestige_upgrade")
                FunBuildController:call("clearUpBuildingInfo", self.m_buildingKey)
            end
        end

        self.m_qid = QID_MAX
    end
end

function NCFunBuildState:showFreeBubble()
    if not self.m_freeNode:isVisible() then
        self.m_freeLabel:setString(getLang("103672"))

        if self.m_freeTouchNode:getChildrenCount() == 0 then
            for i = 1, 2 do
                local path = string.format("QueueGlow_%d", i)
                local particle = ParticleController:call("createParticle", path)
                particle:setPosition(66, 66)
                self.m_freeTouchNode:addChild(particle)
            end
        end

        self:playNodeShakeState(self.m_freeNode)
        self.m_freeNode:setVisible(true)
        self.m_bubbleNode:setVisible(false)
    end
end

function NCFunBuildState:addBubbleAnimation(node)
    -- 气泡动画
    node:stopAllActions()
    local buildSize = self.m_funbuild:getMainSize()
    node:setPositionY(buildSize.height/3*2)
    local mb1 = cc.MoveBy:create(0.8, CCPointMake(0, 30))
    local seq = cc.Sequence:create(mb1, mb1:reverse())
    node:runAction(cc.RepeatForever:create(seq));
end

function NCFunBuildState:playNodeShakeState(node)
    -- 晃动动画
    node:stopAllActions()
    node:setRotation(0)
    local rt0 = cc.RotateTo:create(0.01, 0)
    local rt1 = cc.RotateBy:create(0.1, 15)
    local rt2 = cc.RotateBy:create(0.1, -30)
    local rt3 = cc.RotateBy:create(0.1, 22)
    local rt4 = cc.RotateBy:create(0.1, -14)
    local rt5 = cc.RotateBy:create(0.1, 7)
    local dt = cc.DelayTime:create(2)
    local seq = cc.Sequence:create(rt0, rt1, rt2, rt3, rt4, rt5, dt)
    node:runAction(cc.RepeatForever:create(seq))
    node:setVisible(true)
end

function NCFunBuildState:onCheckAllianceHelp()
    if self.m_freeNode:isVisible() then return end
    if self.m_helpNode:isVisible() then return end
    if not PlayerInfoController:isInAlliance() then return end
    if not self.helpFunOn then return end
    
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    if not buildInfo then return end

    local state = buildInfo:getProperty("state")
    --拆除不能联盟帮助
    if state == FUN_BUILD_UPING then
        if self.m_qid == QID_MAX then
            self.m_qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING, tostring(self.m_buildingKey))
        end
    end

    if self.m_qid ~= QID_MAX and state ~= FUN_BUILD_DESTROY then
        local qInfo = QueueController:call("getQueueInfoByQid", self.m_qid)
        if not qInfo then return end

        local qType = qInfo:getProperty("type")
        if qType == QueueType.TYPE_BUILDING then
            local canHelp = qInfo:getProperty("canHelp")
            local finishTime = qInfo:getProperty("finishTime")
            local startTime = qInfo:getProperty("startTime")

            if canHelp and finishTime - startTime > self.m_allianceHelpMinTime then
                --大使馆
                local buildId = FunBuildController:call("getMaxLvBuildByType", 402000)
                if buildId > 0 then
                    self.m_helpNode:setVisible(true)
                    self.m_bubbleNode:setVisible(false)
                    self.m_helpIconNode:removeAllChildren()
                    local icon = CCLoadSprite:createSprite("alliances_help.png")
                    self.m_helpIconNode:addChild(icon)
                    self:playNodeShakeState(self.m_helpNode)
                end
            end
        end
    end
end

function NCFunBuildState:isCanClick()
    if self.m_freeNode:isVisible() or self.m_helpNode:isVisible() then
        return true
    end

    return false
end

function NCFunBuildState:onClickState()
    if self.m_freeNode:isVisible() then
        self:onFreeBtnClick()
    elseif self.m_helpNode:isVisible() then
        self:onHelpBtnClick()
    end
end

function NCFunBuildState:onFreeBtnClick()
    FunBuildController:call("costCD", self.m_buildingKey, "", 0)

    self.m_freeNode:setVisible(false)
    self.m_freeNode:stopAllActions()

    self:onCheckBubble()
end

function NCFunBuildState:onHelpBtnClick()
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    if not buildInfo then return end

    self.m_helpNode:stopAllActions()
    self.m_helpNode:setVisible(false)

    AllianceManager:call("callHelp", self.m_qid)
    LogController:sendUserBehaviorEvent("building", 3, tostring(math.floor(self.m_buildingKey / 1000)), "bubble", "help")

    self:onCheckBubble()
end

function NCFunBuildState:initBubble()
    dump("override me if necessary")
end

function NCFunBuildState:onCheckBubble()
    dump("override me if necessary")
    -- 公共的限制条件
    if self.m_helpNode:isVisible() or self.m_freeNode:isVisible() then
        return false
    end
    return true
end

function NCFunBuildState:onBubbleBtnClick()
    dump("override me if necessary")
end

--子类注册消息监听气泡
function NCFunBuildState:onEnter()
    dump("override me if necessary")
end

function NCFunBuildState:onExit()
    dump("override me if necessary")
end

return NCFunBuildState