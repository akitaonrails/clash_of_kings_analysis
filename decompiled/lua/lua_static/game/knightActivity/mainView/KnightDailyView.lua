--@Description: 骑士活动内容界面
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-26 17:32:33

local KnightDailyView = class("KnightDailyView",cc.Layer)
local KnightActivityItemNode = Drequire("game.knightActivity.mainView.KnightActivityItemNode")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
--位置
local positionTbl = {
    [1] = ccp(100,697),
    [2] = ccp(305,626),
    [3] = ccp(536,659),
    [4] = ccp(432,410),
    [5] = ccp(253,327),
    [6] = ccp(92,175),
    [7] = ccp(424,112)
}
function KnightDailyView:create(viewSize)
    local view = KnightDailyView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"KnightDailyView.ccbi",0,viewSize,true,{"onClickDailyBtn","onClickFeedBack"})
    if view:initView(viewSize) then
        return view
    end
end

function KnightDailyView:initView(viewSize)
    self.ctl = require("game.knightActivity.KnightActivityController"):getInstance()    
    self:initLayout()
    return true
end

--添加界面元素，子活动，进度条
function KnightDailyView:initLayout( )
    CCLoadSprite:call("loadDynamicResourceByName", KnightActConstData.dynamicRes.main)
    local viewSize = self.ui.m_listNode:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)
    self.scrollView = scrollView
    if viewSize.height > 820 then
        self.scrollView:setTouchEnabled(false)
    end
    self.ui.m_centerNode:retain()
    self.ui.m_centerNode:removeFromParent()
    self.scrollView:addChild(self.ui.m_centerNode)
    self.ui.m_centerNode:release()
    self.scrollView:setContentSize(cc.size(640,820))
    self.scrollView:setContentOffset(ccp(0,viewSize.height - 820))
    --倒计时用到的dialogId
    self.dialogId = "610008"
end

function KnightDailyView:onEnter( )
    self:registerUpdate()
    registerScriptObserver(self,self.refreshView,KnightActConstData.NOTIFI.updateKnightBase)
    registerScriptObserver(self,self.updateRedDot,KnightActConstData.NOTIFI.updateRedDotNum)
end

function KnightDailyView:onExit( )
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.updateKnightBase)
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.updateRedDotNum)
    self:unregisterUpdate()
end

function KnightDailyView:refreshView( )
    self:addProgressNode()
    local process = self.ctl:getKnightScoreValue()
    self.ui.m_tips1Label:setString(getLang("681917",process)) --681917=本周期骑士荣誉：{0}
    if self.ctl:getState() == KnightActConstData.ActState.NotOpen then
        --未开启
        self.ui.m_stateLabel:setString(getLang("681894"))--681894=休息期
        self.scrollView:getContainer():removeAllChildren()
        return
    elseif self.ctl:getState() == KnightActConstData.ActState.Prepare then
        --准备中
        self.ui.m_listNode:setVisible(false)
        self.ui.m_downNode:setVisible(false)
        self.ui.m_stateLabel:setString(getLang("681926"))--681926=即将开始        
        return
    end
    --681927=进行中
    self.ui.m_listNode:setVisible(true)    
    self.m_data = self.ctl:getSubActivityData()
    self.ui.m_actIconNode:removeAllChildren()
    self.ui.m_lineNode:removeAllChildren()
    for k,v in pairs(self.m_data) do
        local node = KnightActivityItemNode:create(v)        
        local _index = v:getObjIndex() + 1
        local pos = positionTbl[_index]
        node:setPosition(pos)
        self.ui.m_actIconNode:addChild(node)
        if _index > 1 then
            local st = positionTbl[_index-1]
            local et = positionTbl[_index]
            self:drawLine(st,et)
        end
    end    
    local id = self.ctl:getConfigId()
    local stage = self.ctl:getStage()
    local diaStr = CCCommonUtilsForLua:getPropByIdGroup(KnightActConstData.XMLConfig.circle,id,"period_title")
    if not string.isNilOrEmpty(diaStr) then
        local dias = string.split(diaStr,";")
        self.dialogId = dias[stage] or self.dialogId
    end
    diaStr = CCCommonUtilsForLua:getPropByIdGroup(KnightActConstData.XMLConfig.circle,id,"period_box_txt")
    if not string.isNilOrEmpty(diaStr) then
        local dias = string.split(diaStr,";")
        local tip = dias[stage] or ""
        if not string.isNilOrEmpty(tip) then
            local levelCtl = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
            local score = levelCtl:getUpgradeNeedScore()
            if score > 0 then
                self.ui.m_tipsLbl2:setString(getLang(tip,score))
            end
        end
    end
end

function KnightDailyView:addProgressNode( )
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    self.ui.m_progressNode:removeAllChildren()
    --积分
    self.ui.m_tips1Label:setString(table.concat({getLang("682121"),":",self.ctl:getKnightScoreValue()})) 
    -- 进度宝箱
    local _precessData = self.ctl:getProgressData()
    if not table.isNilOrEmpty(_precessData) then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 600)
        if _view then
            _view:setScale(0.95)
            self.ui.m_progressNode:removeAllChildren()            
            self.ui.m_progressNode:addChild(_view)
        end
    end
    --每日宝箱
    local bgName = "common11baoxiangjin.png"
    self.ui.dailyRwdTimeNode:setVisible(false)
    self.ui.m_dailyRwdRedSpr:setVisible(true)
    if self.ctl:getHasDailyRwd() then
        self:registerUpdate()
        bgName = "common11baoxiangkaijin.png"
        self.ui.dailyRwdTimeNode:setVisible(true)
        self.ui.m_dailyRwdRedSpr:setVisible(false)
    end
    local sf = CCLoadSprite:call("getSF",bgName)
    self.ui.m_dailyRwdSpr:setSpriteFrame(sf)
    --判断是否需要请求rewardId内容
    local id = self.ctl:getDailyRwdId()
    if not string.isNilOrEmpty(id) then
        local reward = GlobalData:call("getCachedRewardData", id)
        local rewardData = arrayToLuaTable(reward)
        local rewardNum = #rewardData
        if rewardNum == 0 then
            GlobalData:call("requestRewardData", id)
        end       
    end
end

function KnightDailyView:registerUpdate( )
    if self.m_entryId then
        self:unregisterUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
end

function KnightDailyView:unregisterUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function KnightDailyView:update(t)
    -- local dialogId = self.ctl.m_isTrain and "681914" or "681915"
    local actLessTime = self.ctl:getStageStartTime() - getTimeStamp()
    if actLessTime >= 0 then
        self.ui.m_stateLabel:setString(getLang(self.dialogId,CC_SECTOA(actLessTime)))
    end
    local tomorrowTime = GlobalDataCtr.getTomorrowTime()
    local lessTime = tomorrowTime - getTimeStamp()
    if self.ctl:getHasDailyRwd() and lessTime >= 0 then
        self.ui.m_pLabelTTF152:setString(CC_SECTOA(lessTime))
    end
end

local function getAngleByPos(p1,p2)
    local x = p2.x - p1.x
    local y = p2.y - p1.y
    return 360 - math.atan2(y, x) * 180 / math.pi
end

function KnightDailyView:drawLine(st,et)
    local angle = getAngleByPos(st,et)
    local dis = ccpDistance(st,et)
    local pos = ccp((st.x+et.x)/2,(st.y+et.y)/2)
    local line = utils.getSafeSprite("Bg_knight_start_line.png","line_01.png")
    line:setAnchorPoint(ccp(0.5, 0.5))
    line:setRotation(angle)
    local lineSize = line:getContentSize()
    line:setScaleX(dis/lineSize.width)  
    line:setPosition(pos)
    self.ui.m_lineNode:addChild(line)
end

function KnightDailyView:onClickDailyBtn()
    --打开预览界面
    local id = self.ctl:getDailyRwdId()
    if not string.isNilOrEmpty(id) then
        local reward = GlobalData:call("getCachedRewardData", id)
        local rewardData = arrayToLuaTable(reward)
        local rewardNum = #rewardData
        if rewardNum > 0 then
            local p = {
                data=rewardData,
                title=getLang("681922"),
                canReceive = not self.ctl:getHasDailyRwd(),
                callback = function()
                    self.ctl:getDailtRwd()
                end,
                newCCB = true,
                tipsText = getLang("682252")
            }
            local view = Drequire("game.CommonPopup.RewardShowView").createEx(p)
            PopupViewController:addPopupView(view)
        else
            GlobalData:call("requestRewardData", id)
        end       
    end
end

function KnightDailyView:onClickFeedBack()
    local view = Drequire("game.knightActivity.mainView.KnightActCirclePopView").new()
    if view then
        PopupViewController:addPopupView(view)
    end
end

function KnightDailyView:updateRedDot( )
    self.ui.m_dailyRwdRedSpr:setVisible(true)
    if self.ctl:getHasDailyRwd() then
        self:registerUpdate()
        bgName = "common11baoxiangkaijin.png"
        self.ui.dailyRwdTimeNode:setVisible(true)
        self.ui.m_dailyRwdRedSpr:setVisible(false)
    end
end

return KnightDailyView