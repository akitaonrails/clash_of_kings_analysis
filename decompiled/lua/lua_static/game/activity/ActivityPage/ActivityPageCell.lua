-------------------------------------------- ActivityPageCell Start --------------------------------------------
local ActivityPageCell = class("ActivityPageCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

local CellTime_Handler = {}

function ActivityPageCell:create(idx)
    local ret = ActivityPageCell.new()
    Drequire("game.activity.ActivityPage.ActivityPageCell_ui"):create(ret)
    ret.iconSize = ret.ui.m_iconSize:getContentSize()
    registerTouchHandler(ret)
    ret:setTouchEnabled(true)
    ret:setSwallowsTouches(false)
    return ret
end

function ActivityPageCell:refreshCell(info , idx)
    self.m_info = info
    self:refreshActivityPageCell()
    self:refreshHotAnim()
end

function ActivityPageCell:refreshHotAnim()
    self.ui.m_animBaseNode:removeAllChildren()
    if self.m_info.isNew then
        local animaObj1 = utils.createSpine( 'ActivityPageHot_face', 'animation' )
        if animaObj1 then
            self.ui.m_animBaseNode:addChild(animaObj1)
        end
    end
end

function ActivityPageCell:refreshActivityPageCell()
    local pageInfo = self.m_info.pageInfo
    self.m_callActId = pageInfo:call("getCallActivityId")
    local name = pageInfo:call("getName")
    self.ui.m_nameLabel:setString(name);
    local text = pageInfo:call("getDesc")
    if text ~= "" then
        self.ui.m_infoTTF:setString(text)
        self.ui.m_desNode:setVisible(true)
    else
        self.ui.m_desNode:setVisible(false)
    end
    local endTime = pageInfo:call("getEndTime")
    if endTime > 0 then
        self.ui.m_timeNode:setVisible(true)
    else
        self.ui.m_timeNode:setVisible(false)
    end

    local nameBGSpf = CCLoadSprite:call("getSF", "506biaoti.png")
    if not nameBGSpf then
        self.ui.m_nameLabel:setColor(cc.c3b(33,22,33))
    end

    local frame = pageInfo:call("getAdFrame")
    if not frame then
        frame = CCLoadSprite:call("loadResource", "yue_ka.png")
        -- self.ui.m_nameLabel:setColor(cc.c3b(33,22,33))
    end

    if frame then
        self.ui.m_icon:setSpriteFrame(frame)

        local frame = self.ui.m_icon:getSpriteFrame()
        local rote = frame:isRotated()
        local oriRect = frame:getRect()

        local posOffsetX = tonumber(CCCommonUtilsForLua:getPropById(self.m_info.id, "posX")) or 0
        local posOffsetY = tonumber(CCCommonUtilsForLua:getPropById(self.m_info.id, "posY")) or 0
        -- local mFP = tonumber(CCCommonUtilsForLua:getPropById(self.id, "merge_flip")) or 0

        local posx = oriRect.x
        local posy = oriRect.y
        local scale = 1
        local showSize = cc.size(self.iconSize.width, self.iconSize.height)
        if oriRect.width < showSize.width or oriRect.height < showSize.height then
            scale = math.max(showSize.height/oriRect.height, showSize.width/oriRect.width)
            showSize = cc.size(showSize.width/scale, showSize.height/scale)
        end
        local offsetWidth = oriRect.width - showSize.width
        local offsetHeight = oriRect.height - showSize.height
        if posOffsetX == 0 and posOffsetY == 0 then
            if rote == false then
                posx = posx + (offsetWidth) * 0.5
                posy = posy + (offsetHeight) * 0.5
            else
                posy = posy + (offsetWidth) * 0.5
                posx = posx + (offsetHeight) * 0.5
            end
        else
            if rote == false then
                posx = posx + posOffsetX
                posy = posy + posOffsetY
            else
                posx = posx + offsetHeight - posOffsetY
                posy = posy + posOffsetX
            end
        end

        self.ui.m_icon:setTextureRect(cc.rect(posx, posy, showSize.width, showSize.height), rote, showSize)
        self.ui.m_icon:setScale(scale)
    else
        self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", "506huodong1.png"))
        self.ui.m_icon:setScale(1)
    end

    self:tryShowRedDot()
    self:update(0)
end

function ActivityPageCell:tryShowRedDot(  )
    if self.m_callActId and self.m_callActId ~= "" then
        local redDotNode = self:makeRedDot()
        local mgrIns = ActivityController.getInstance():accessActMgrIns(self.m_callActId)
        local hasDot = require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self.m_info.controlType):hasDot(self.m_callActId)
        redDotNode:setVisible(not not hasDot)
        if mgrIns then
            if mgrIns.getRedDotCount then
                local tn = mgrIns:getRedDotCount()
                if tn > 0 then
                    self.m_redDotLabel:setString(tostring(tn))
                end
            end

            if mgrIns.isTaskTimeEnd then
                self.m_taskTimeToEnd = mgrIns:isTaskTimeEnd()
            end
        end
    end
end

function ActivityPageCell:makeRedDot(  )
    if self.m_redDotNode then
        return self.m_redDotNode
    end

    self.m_redDotNode = cc.Node:create()
    self.m_redDotNode:setPosition(cc.p(495, 172))
    self.m_redDotNode:setScale(3)
    self:addChild(self.m_redDotNode, 1)

    local redDotSprite = CCLoadSprite:call("createSprite", "Ui_shuzi_frame.png")
    redDotSprite:setScale(0.5)
    self.m_redDotNode:addChild(redDotSprite)

    self.m_redDotLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0, 0))
    self.m_redDotLabel:setScale(0.5)
    self.m_redDotLabel:setColor(cc.c3b(255, 220, 160))
    self.m_redDotNode:addChild(self.m_redDotLabel)

    self.m_redDotNode:setVisible(false)

    return self.m_redDotNode
end

function ActivityPageCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
        if not tolua.isnull(self) then
            self:update(dt) 
        end
    end, 1, false)
end

function ActivityPageCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function ActivityPageCell:getEndTimeForFestival()
    local getActObj = ActivityController:call("getActObj", "57189")
    if not getActObj then return false end
    local endTime = tonumber(getActObj:getProperty("endTime"))
    local res = getWorldTime() > endTime

    return res
end

function ActivityPageCell:getEndTimeForActivity(activityId)
    local getActObj = ActivityController:call("getActObj", activityId)
    if not getActObj then return false end
    local endTime = tonumber(getActObj:getProperty("endTime"))
    local res = getWorldTime() > endTime

    return res
end

function ActivityPageCell:update(dt)
    -- local pageInfo = self.m_info.pageInfo
    local pageInfo = self.m_info.pageInfo
    local Obj = pageInfo and pageInfo:call("getCallActivityObj")
    if Obj and not tolua.isnull(Obj) then
        self.ui.m_timeLabel1:setString(Obj:call("getGameTickStr"))
    else
        local leftTime = pageInfo:call("getEndTime") - getTimeStamp()
        if leftTime > 0 then
            -- // 138018=活动进行中
            self.ui.m_timeLabel1:setString(getLang("105805", CC_SECTOA(leftTime)))
        else
            -- // 138018=活动进行中
            self.ui.m_timeLabel1:setString(getLang("138018"))
        end
    end
    local actId = self.m_info.id
    local hd = CellTime_Handler[actId]
    local _ = hd and hd(self,pageInfo, Obj)
end

function ActivityPageCell:onTouchBegan(x, y)
    -- dump(" ActivityPageCell:onTouchBegan ~~~~~ ")
    -- self.touchMoved = false
    self.touchType = nil
    if touchInside(self.m_info.parent, x, y) 
        and touchInside(self.ui.m_touchNode, x, y) 
        then
        self.touchX = x
        self.touchY = y
        self.touchType = 1
        return true
    end

    return false
end

function ActivityPageCell:onTouchMoved(x, y)
    -- dump(" ActivityPageCell:onTouchMoved ~~~~~ ")
    if self.touchType == 1 and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        self.touchType = nil
    end
end

function ActivityPageCell:onTouchEnded(x, y)
    if self.touchType == 1 then
        --PopupViewController:call("removeAllPopupView")
        if self.m_info.id == "9012501" then                   
            if isCrossServerNow() then
                LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
                return
            end
            require("game.LiBao.Repay.RepayController")
            if RepayController.getInstance():isBegin() then
                -- local back2name = self.m_info.controlType == 1 and "back2_kpi_center1" or "back2_kpi_center2"
                -- require('game.controller.BackFromMgr').getInstance():recordView(true,"57426",back2name)

                RepayController.getInstance():fireEvent("RepayViewCreate")
                LogController:postEventLog("ActivityPageCell_clicked", {TIME=getWorldTime(),ActId=self.m_info.id})
            end
        elseif self.m_actIsClosed then
            LuaController:flyHint("", "", getLang("176074"))  -- 176074=活动暂未开启
        elseif self.m_info.pageInfo.actPageHandler then
            self.m_info.pageInfo.actPageHandler()
        else
            local pageInfo = ActivityController:call("getActPageInfo", self.m_info.id)
            local actId = pageInfo:call("getCallActivityId")
            -- local actId = self.m_info.pageInfo:call("getCallActivityId")
            if actId and actId ~= "" then
                -- local back2name = self.m_info.controlType == 1 and "back2_kpi_center1" or "back2_kpi_center2"
                -- require('game.controller.BackFromMgr').getInstance():recordView(true,actId,back2name)
                ActivityController.getInstance():shouActUIById(actId)
                LogController:postEventLog("ActivityPageCell_clicked", {TIME=getWorldTime(),ActId=actId})
            end
        end
    end
end

--节日狂欢特殊处理，商店延后关闭，显示不同文字
CellTime_Handler["9012514"] = function ( self, pageInfo, Obj)
    if ConvertHappyFestivalContrllerInst:isOpenMultipleColumns() then
        local endTime = atoi(ConvertHappyFestivalContrllerInst.m_mallEndTime) / 1000
        local leftTime = endTime - getTimeStamp()
        if leftTime > 0 then
            self.ui.m_timeLabel1:setString(getLang("171173", CC_SECTOA(leftTime)))
        else
            self.ui.m_timeLabel1:setString(getLang("171173", CC_SECTOA(0)))
        end
    else
        local isTimeToEnd = self:getEndTimeForFestival()
        if isTimeToEnd then
            local leftTime = pageInfo:call("getEndTime") - getTimeStamp()
            if leftTime > 0 then
            -- // 9441790=兑换商店将于{0}后关闭
                self.ui.m_timeLabel1:setString(getLang("9441790", CC_SECTOA(leftTime)))
            else
                -- // 138018=活动进行中
                self.ui.m_timeLabel1:setString(getLang("138018"))
            end
        end
    end
end

--幸运翻牌特殊处理，商店延后关闭，显示不同文字
CellTime_Handler["9012526"] = function ( self, pageInfo, Obj)
    local isTimeToEnd = self:getEndTimeForActivity("57275")
    if isTimeToEnd then
        local leftTime = pageInfo:call("getEndTime") - getTimeStamp()
        if leftTime > 0 then
        -- 105806={0}后关闭
            self.ui.m_timeLabel1:setString(getLang("105806", CC_SECTOA(leftTime)))
        else
            -- // 138018=活动进行中
            self.ui.m_timeLabel1:setString(getLang("138018"))
        end
    end
end

-- 幸运夺宝，只显示倒计时和活动结束
CellTime_Handler["9012525"] = function ( self, pageInfo, Obj)
    local stageObj = Obj:call("getCurActivityStageAndLeftTime")
    local case_cond = stageObj.curStage
    if case_cond ~= ActivityStage.ActivityStage_Running then
        self.ui.m_timeLabel1:setString(getLang("105801"))
    end
end

-- 活动任务时间结束奖励未领取，特殊显示处理
CellTime_Handler["9012541"] = function ( self, pageInfo, Obj)
    local isTimeToEnd = self:getEndTimeForActivity(self.m_callActId)
    if isTimeToEnd then
        local leftTime = pageInfo:call("getEndTime") - getTimeStamp()
        if leftTime > 0 then
            self.ui.m_timeLabel1:setString(getLang("9461257", CC_SECTOA(leftTime))) -- 9461257=领奖倒计时：{0}
        else
            self.m_actIsClosed = true
            self.ui.m_timeLabel1:setString(getLang("105800"))   -- 105800=活动准备中
        end
    end
end

-- 黄金探宝、节日祝福 活动任务时间结束奖励未领取，特殊显示处理
CellTime_Handler["9012542"] = function ( self, pageInfo, Obj)
    return CellTime_Handler["9012541"](self, pageInfo, Obj)
end

-- 丰收礼金活动时间延后处理
CellTime_Handler["9012546"] = function ( self, pageInfo, Obj)
    return CellTime_Handler["9012541"](self, pageInfo, Obj)
end

-- 幸运轮盘活动道具兑换奖励时间延后，特殊显示处理
CellTime_Handler["9012547"] = function ( self, pageInfo, Obj)
    return CellTime_Handler["9012541"](self, pageInfo, Obj)
end

-- 幸运直购活动道具兑换奖励时间延后，特殊显示处理
CellTime_Handler["9012549"] = function ( self, pageInfo, Obj)
    return CellTime_Handler["9012541"](self, pageInfo, Obj)
end

-- 地心探宝活动道具兑换奖励时间延后，特殊显示处理
CellTime_Handler["9012555"] = function ( self, pageInfo, Obj)
    return CellTime_Handler["9012541"](self, pageInfo, Obj)
end

-- 幸运抽奖活动
CellTime_Handler["9012559"] = function ( self, pageInfo, Obj)
    return CellTime_Handler["9012541"](self, pageInfo, Obj)
end

-- 圣诞献礼活动
CellTime_Handler["9012560"] = function ( self, pageInfo, Obj)
    return CellTime_Handler["9012541"](self, pageInfo, Obj)
end

-- 自选礼包活动
CellTime_Handler["9012561"] = function ( self, pageInfo, Obj)
    return CellTime_Handler["9012541"](self, pageInfo, Obj)
end

-- COK年货节活动
CellTime_Handler["9012563"] = function ( self, pageInfo, Obj)
    return CellTime_Handler["9012541"](self, pageInfo, Obj)
end

-------------------------------------------- ActivityPageCell End --------------------------------------------

return ActivityPageCell