-------------------------------------------- kpiCenterActivityPageCell Start --------------------------------------------
local kpiCenterActivityPageCell = class("kpiCenterActivityPageCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

local CellTime_Handler = {}

function kpiCenterActivityPageCell:create(idx)
    local ret = kpiCenterActivityPageCell.new()
    Drequire("game.kpiCenter.ActivityPage.kpiCenterActivityPageCell_ui"):create(ret)
    ret.iconSize = ret.ui.m_iconSize:getContentSize()
    registerTouchHandler(ret)
    ret:setTouchEnabled(true)
    ret:setSwallowsTouches(false)
    return ret
end

function kpiCenterActivityPageCell:refreshCell(info , idx)
    self.m_info = info

    -- dump(info)

    self:refreshKpiCenterActivityPageCell()
    self:refreshHotAnim()
end

function kpiCenterActivityPageCell:refreshHotAnim()
    self.ui.m_pSpriteNew:setVisible(self.m_info.isFirst)

    self.ui.m_animBaseNode:removeAllChildren()
    if self.m_info.isFirst == false and self.m_info.isHot == true then
        local animaObj1 = utils.createSpine( 'ActivityPageHot_face', 'animation' )
        if animaObj1 then
            self.ui.m_animBaseNode:addChild(animaObj1)
        end
    end
end

function kpiCenterActivityPageCell:setIconSpriteFrame(frame, posX, posY)
        self.ui.m_icon:setSpriteFrame(frame)

        local frame = self.ui.m_icon:getSpriteFrame()
        local rote = frame:isRotated()
        local oriRect = frame:getRect()
        local showSize = cc.size(self.iconSize.width, self.iconSize.height)

        local offsetWidth = oriRect.width - showSize.width
        local offsetHeight = oriRect.height - showSize.height
        if offsetWidth < 0 then offsetWidth = 0 end
        if offsetHeight < 0 then offsetHeight = 0 end

        local posOffsetX = posX or 0
        local posOffsetY = posY or 0
        if posOffsetX > offsetWidth then posOffsetX = offsetWidth end
        if posOffsetY > offsetHeight then posOffsetY = offsetHeight end

        local posx = oriRect.x
        local posy = oriRect.y
        local scale = 1
        
        if oriRect.width < showSize.width or oriRect.height < showSize.height then
            scale = math.max(showSize.height/oriRect.height, showSize.width/oriRect.width)
            showSize = cc.size(showSize.width/scale, showSize.height/scale)
        end
        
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
end

function kpiCenterActivityPageCell:refreshByPageInfo()
    local pageInfo = self.m_info.pageInfo
    
    self.m_callActId = pageInfo:call("getCallActivityId")
    if self.m_callActId == "0" then
        self.m_callActId = self.m_info.pageID
    end

    local name = pageInfo:call("getName")
    self.ui.m_nameLabel:setString(name or "")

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

    local frame = pageInfo:call("getAdFrame")
    if not frame then
        frame = CCLoadSprite:call("loadResource", "yue_ka.png")
    end
    if not frame then
        frame = CCLoadSprite:call("loadResource", "506huodong1.png")
    end

    if frame then
        self:setIconSpriteFrame(frame, 
            tonumber(CCCommonUtilsForLua:getPropById(self.m_info.pageID, "posX")), 
            tonumber(CCCommonUtilsForLua:getPropById(self.m_info.pageID, "posY")))
    end
end

function kpiCenterActivityPageCell:refreshByPanelInfo()
    local pageInfo = self.m_info.panelInfo
    self.m_callActId = self.m_info.panelID

    local name = pageInfo:getProperty("name")
    self.ui.m_nameLabel:setString(name or "")

    local text = pageInfo:getProperty("desc")
    if text ~= nil and text ~= "" then
        self.ui.m_infoTTF:setString(text)
        self.ui.m_desNode:setVisible(true)
    else
        self.ui.m_desNode:setVisible(false)
    end

    local endTime = pageInfo:getProperty("endTime")
    if endTime > 0 then
        self.ui.m_timeNode:setVisible(true)
    else
        self.ui.m_timeNode:setVisible(false)
    end

    local frame = pageInfo:call("getAdFrame")
    if not frame then
        frame = CCLoadSprite:call("loadResource", "yue_ka.png")
    end
    if not frame then
        frame = CCLoadSprite:call("loadResource", "506huodong1.png")
    end

    if frame then
        self:setIconSpriteFrame(frame, 
            tonumber(CCCommonUtilsForLua:getPropById(self.m_info.panelID, "posX")), 
            tonumber(CCCommonUtilsForLua:getPropById(self.m_info.panelID, "posY")))
    end
end

function kpiCenterActivityPageCell:showExchangeID1()
    self.ui.m_nameLabel:setString(getLang("9200217"))
    self.ui.m_desNode:setVisible(false)
    self.ui.m_timeNode:setVisible(false)

    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local frame = CCLoadSprite:call("getSF", "DailyRechargeBg.png")
    if not frame then
        frame = CCLoadSprite:call("getSF", "kingRoad_picBG2.png")
    end
    if not frame then
        frame = CCLoadSprite:call("getSF", "activity_ad_beiyong.png")
    end

    if frame then
        self:setIconSpriteFrame(frame, 0, 0)
    end
end

function kpiCenterActivityPageCell:showExchangeID2()
    self.ui.m_nameLabel:setString(getLang("660074"))
    self.ui.m_desNode:setVisible(false)
    self.ui.m_timeNode:setVisible(false)

    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
    if not frame then
        frame = CCLoadSprite:call("getSF", "activity_ad_beiyong.png")
    end

    if frame then
        self:setIconSpriteFrame(frame, 0, 150)
    end
end

function kpiCenterActivityPageCell:refreshByExchangeID()
    self.m_callActId = "exchangeID"..self.m_info.exchangeID
    
    if self.m_info.exchangeID == "1" then
        self:showExchangeID1()
    elseif self.m_info.exchangeID == "2" then
        self:showExchangeID2()
    end  
end

function kpiCenterActivityPageCell:refreshKpiCenterActivityPageCell()
    if self.m_info.pageInfo ~= nil then
        self:refreshByPageInfo()
    elseif self.m_info.panelInfo ~= nil then
        self:refreshByPanelInfo()
    elseif self.m_info.exchangeID ~= nil then
        self:refreshByExchangeID()
    end

    self:update(0)
end

function kpiCenterActivityPageCell:tryShowRedDot()
    if self.m_callActId and self.m_callActId ~= "" then
        local redDotNode = self:makeRedDot()

        local mgrIns = ActivityController.getInstance():accessActMgrIns(self.m_callActId)
        local hasNum = false
        if mgrIns then
            if mgrIns.getRedDotCount then
                local tn = mgrIns:getRedDotCount(self.m_callActId)
                if tn > 0 then
                    self.m_redDotLabel:setString(tostring(tn))
                    hasNum = true
                end
            end

            if mgrIns.isTaskTimeEnd then
                self.m_taskTimeToEnd = mgrIns:isTaskTimeEnd()
            end
        end

        -- local hasDot = require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self.m_info.controlType):hasDot(self.m_callActId)
        redDotNode:setVisible(hasNum)
    end
end

function kpiCenterActivityPageCell:makeRedDot()
    if self.m_redDotNode then
        return self.m_redDotNode
    end

    self.m_redDotNode = cc.Node:create()
    self.m_redDotNode:setPosition(self.ui.m_pRedPot:getPosition())
    self.m_redDotNode:setScale(3)
    self:addChild(self.m_redDotNode, 1)

    local redDotSprite = CCLoadSprite:call("createSprite", "Ui_shuzi_frame.png")
    redDotSprite:setScale(0.5)
    self.m_redDotNode:addChild(redDotSprite)

    self.m_redDotLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0, 0))
    self.m_redDotLabel:setScale(0.5)
    self.m_redDotLabel:setColor(cc.c3b(255, 220, 160))
    self.m_redDotLabel:setPositionY(1)
    self.m_redDotNode:addChild(self.m_redDotLabel)

    self.m_redDotNode:setVisible(false)

    return self.m_redDotNode
end

function kpiCenterActivityPageCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
        if not tolua.isnull(self) then
            self:update(dt) 
        end
    end, 1, false)
end

function kpiCenterActivityPageCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function kpiCenterActivityPageCell:getEndTimeForFestival()
    local getActObj = ActivityController:call("getActObj", "57189")
    if not getActObj then return false end
    local endTime = tonumber(getActObj:getProperty("endTime"))
    local res = getWorldTime() > endTime

    return res
end

function kpiCenterActivityPageCell:getEndTimeForActivity(activityId)
    local getActObj = ActivityController:call("getActObj", activityId)
    if not getActObj then return false end
    local endTime = tonumber(getActObj:getProperty("endTime"))
    local res = getWorldTime() > endTime

    return res
end

function kpiCenterActivityPageCell:updateByPageInfo(dt)
    local pageInfo = self.m_info.pageInfo
    local Obj = pageInfo and pageInfo:call("getCallActivityObj")

    if Obj ~= nil and type(Obj) ~= "number" then
        self.ui.m_timeLabel1:setString(Obj:call("getGameTickStr"))
    else
        local leftTime = pageInfo:call("getEndTime") - getTimeStamp()
        if leftTime > 0 then
            -- // 105805=
            self.ui.m_timeLabel1:setString(getLang("105805", CC_SECTOA(leftTime)))
        else
            -- // 138018=活动进行中
            self.ui.m_timeLabel1:setString(getLang("138018"))
        end
    end

    local actId = self.m_info.pageID
    local hd = CellTime_Handler[actId]
    local _ = hd and hd(self,pageInfo, Obj)
end

function kpiCenterActivityPageCell:updateByPanelInfo(dt)
    local Obj = self.m_info.panelInfo
    if Obj then
        self.ui.m_timeLabel1:setString(Obj:call("getGameTickStr"))
    else
        local leftTime = Obj:getProperty("endTime") - getTimeStamp()
        if leftTime > 0 then
            -- // 138018=活动进行中
            self.ui.m_timeLabel1:setString(getLang("105805", CC_SECTOA(leftTime)))
        else
            -- // 138018=活动进行中
            self.ui.m_timeLabel1:setString(getLang("138018"))
        end
    end
end

function kpiCenterActivityPageCell:updateByExchangeID(dt)
    
end

function kpiCenterActivityPageCell:update(dt)
    if self.m_info.pageInfo ~= nil then
        self:updateByPageInfo(dt)
    elseif self.m_info.panelInfo ~= nil then
        self:updateByPanelInfo(dt)
    elseif self.m_info.exchangeID ~= nil then
        self:updateByExchangeID(dt)
    end

    self:tryShowRedDot()
end

function kpiCenterActivityPageCell:onTouchBegan(x, y)
    -- cclog("kpiCenterActivityPageCell:onTouchBegan")

    if not self:isVisible(true) then return false end
    
    self.touchType = nil
    
    if touchInside(self.m_info.parent, x, y) and touchInside(self.ui.m_touchNode, x, y) then
        self.touchX = x
        self.touchY = y
        self.touchType = 1
        return true
    end

    return false
end

function kpiCenterActivityPageCell:onTouchMoved(x, y)
    -- dump("kpiCenterActivityPageCell:onTouchMoved ~~~~~ ")

    if self.touchType == 1 and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        self.touchType = nil
    end
end

function kpiCenterActivityPageCell:onTouchEndedByPageInfo()
    cclog("kpiCenterActivityPageCell:onTouchEndedByPageInfo "..self.m_info.pageID)

    if self.m_info.pageID == "9012501" then                   
        if isCrossServerNow() then
            LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
            return
        end

        require("game.LiBao.Repay.RepayController")
        if RepayController.getInstance():isBegin() then
            -- local back2name = self.m_info.controlType == 1 and "back2_kpi_center1" or "back2_kpi_center2"
            -- require('game.controller.BackFromMgr').getInstance():recordView(true, "57426", back2name)

            RepayController.getInstance():fireEvent("RepayViewCreate")
            LogController:postEventLog("kpiCenterActivityPageCell_clicked", { TIME=getWorldTime(),ActId=self.m_info.pageID })
        end
    elseif self.m_actIsClosed then
        LuaController:flyHint("", "", getLang("176074"))  -- 176074=活动暂未开启
    elseif self.m_info.pageInfo.actPageHandler then
        local actId = self.m_info.pageInfo:call("getCallActivityId")
        self.m_info.pageInfo.actPageHandler()
    else
        local actId = self.m_info.pageInfo:call("getCallActivityId")
        if actId and actId ~= "" then
            ActivityController.getInstance():shouActUIById(actId)
            LogController:postEventLog("kpiCenterActivityPageCell_clicked", { TIME=getWorldTime(), ActId=actId })
        end
    end
end

function kpiCenterActivityPageCell:onTouchEndedByPanelInfo()
    cclog("kpiCenterActivityPageCell:onTouchEndedByPageInfo "..self.m_info.panelID)
    
    ActivityController.getInstance():shouActUIById(self.m_info.panelID)
    LogController:postEventLog("kpiCenterActivityPageCell_clicked", { TIME=getWorldTime(), ActId=self.m_info.panelID })
end

function kpiCenterActivityPageCell:onTouchEndedByExchangeID()
    cclog("kpiCenterActivityPageCell:onTouchEndedByPageInfo "..self.m_info.exchangeID)
    
    kpiCenterController.showPopupView("exchangeID"..self.m_info.exchangeID)
end

function kpiCenterActivityPageCell:onTouchEnded(x, y)
    cclog("kpiCenterActivityPageCell:onTouchEnded")
    if self.touchType == 1 then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        if self.m_info.pageInfo ~= nil then
            self:onTouchEndedByPageInfo()
        elseif self.m_info.panelInfo ~= nil then
            self:onTouchEndedByPanelInfo()
        elseif self.m_info.exchangeID ~= nil then
            self:onTouchEndedByExchangeID()
        end
    end
end


-------------------------------------------- CellTime_Handler --------------------------------------------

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

-------------------------------------------- kpiCenterActivityPageCell End --------------------------------------------

return kpiCenterActivityPageCell