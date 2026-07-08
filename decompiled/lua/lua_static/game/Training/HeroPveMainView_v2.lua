---
--- Created by pengzhou.
--- DateTime: 2018/5/9 上午9:46
---

local EFFECT_VALUE_HERO_PVE = 6001 -- 付费用：英雄试炼（含扫荡）奖励提高
local MSG_STATUS_PUSH = "MSG_STATUS_PUSH"

local HeroPveMainView_v2 = class("HeroPveMainView_v2",
function()
    return cc.Node:create()
end)

function HeroPveMainView_v2:create(dict)
    local view = HeroPveMainView_v2.new()
    view:initTouchLayer()
    
    Drequire("game.Training.HeroPveMainView_v2_ui"):create(view, 0)
    if view:initView(dict) == false then
        return nil
    end
    return view
end

function HeroPveMainView_v2:ctor()
    self.HeroTowerCleanController = require("game.hero.NewHeroClean.HeroTowerCleanController").getInstance()
end

function HeroPveMainView_v2:initView(dict)
    local  m_belowNode = dict:objectForKey("m_belowNode")
    local  titleNode   = dict:objectForKey("titleNode")
    local extH = dict:objectForKey("ExtendHeight"):getValue()

    self.m_lblTitle = titleNode
    self.PveDataController = require("game.Training.PveDataController")
    self:updateTitle()

    m_belowNode:removeAllChildren()
    m_belowNode:addChild(self)
    self.ui.m_reButton:setPositionY(self.ui.m_reButton:getPositionY() + extH)
    self.ui.m_btnNode2:setPositionY(self.ui.m_btnNode2:getPositionY() + extH)
    self.ui.m_btnNode3:setPositionY(self.ui.m_btnNode3:getPositionY() + extH)
    self.ui.m_statusCard:setPositionY(self.ui.m_statusCard:getPositionY() + extH)
    self.ui.m_pControlButton3:setVisible(false)
    self.ui.m_pLabelTTF4:setString(getLang("169009")) --169009=扫荡

    -- 特权周卡 开关
    if CCCommonUtilsForLua:isFunOpenByKey("status_card") then
        self.ui.m_statusCard:setVisible(true)
    else
        self.ui.m_statusCard:setVisible(false)
    end

    self:initTableView()

    if self.PveDataController.getInstance():isInEndlessView() 
    and self.PveDataController.getInstance().heroPveViewNum ~= 1 then
        self:initEndlessData()
    else
        self:initData()
    end
    
    if  CCCommonUtilsForLua:isFunOpenByKey("hero_challenge_optimize") then
            --关卡进度
        self.ui.m_node:setVisible(true)    

        --胜利标志       

        self.m_sprWin = CCLoadSprite:createSprite("icon_win.png")
        self.m_sprWin:setPositionY(self.m_sprWin:getContentSize().height*0.5)
        self.ui.m_node:addChild(self.m_sprWin)
        self.m_sprWin:setVisible(false)      

         --  全部奖励按钮
        self.ui.m_nodeAllReward:setVisible(true)
        self.ui.m_nodeAllReward:setPositionY(self.ui.m_nodeAllReward:getPositionY() + extH)

    end  

    self.nodeProcessHeight = self.ui.m_nodeProcess:getPositionY() + extH
    self.btnNode2Height = self.ui.m_btnNode2:getPositionY() + 60
    self.nodeAllRewardHeight = self.ui.m_nodeAllReward:getPositionY() + 120
    
    return true
end

function HeroPveMainView_v2:initTouchLayer()
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(true)
end

function HeroPveMainView_v2:initTableView()
    local PveDataController = require("game.Training.PveDataController")
    local queueArray = PveDataController:getInstance().m_queueArray

    if queueArray then
        local showList = {}
        for i, v in pairs(queueArray) do
            local percent = 1
            if v.leadLimit and v.maxLeadLimit then
                percent = tonumber(v.leadLimit) / tonumber(v.maxLeadLimit)

            end

            table.insert(showList, {id = v.generalId, process = percent })
        end

        if #showList > 0 then
            self.ui:setTableViewDataSource("m_listTableView", showList)
            self.ui.m_pTableNode:setVisible(true)
        else
            self.ui.m_pTableNode:setVisible(false)
        end
    end
end

function HeroPveMainView_v2:SelectHeroUpdate(ref)
    self:initTableView()
end

function HeroPveMainView_v2:onEnter()
    -- 特权周卡
    -- 动画
    self.ui.m_statusCardSpr:stopAllActions()
    self.ui.m_statusCardSpr:setPosition(cc.p(0, 0))
    self.ui.m_statusCardSpr:setRotation(22.5)
    local dt = 2.0
    local rt1 = cc.RotateBy:create(dt * 0.5, -7.5)
    local rt2 = cc.RotateBy:create(dt, 15)
    local rt3 = cc.RotateBy:create(dt * 0.5, -7.5)
    local sequence = cc.Sequence:create(rt1, rt2, rt3)
    local action = cc.RepeatForever:create(sequence)
    self.ui.m_statusCardSpr:runAction(action)
    -- 倒计时
    self:UpdateStatusCard()

    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:onEnterFrame(dt)
    end, 1, false))
    registerScriptObserver(self, self.SelectHeroUpdate, "PveHeroView_SelectHeroUpdate") 
    registerScriptObserver(self, self.onPveMapNode_v2_updateView, "PveMapNode_v2_updateView") 
    registerScriptObserver(self, self.UpdateStatusCard, MSG_STATUS_PUSH)
    registerScriptObserver(self, self.popRewardView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function HeroPveMainView_v2:onEnterFrame(dt)
    -- 特权周卡
    if self.m_leftTime > 0 then
        self.m_leftTime = self.m_leftTime - dt
    end
    if self.m_leftTime > 0 then
        self.ui.m_statusCardTime:setVisible(true)
        self.ui.m_statusCardTime:setString(CC_SECTOA(self.m_leftTime))
    else
        self.ui.m_statusCardTime:setVisible(false)
    end
end

function HeroPveMainView_v2:onExit()
    if nil ~= self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self,"PveHeroView_SelectHeroUpdate")
    unregisterScriptObserver(self,"PveMapNode_v2_updateView")
    unregisterScriptObserver(self, MSG_STATUS_PUSH)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function HeroPveMainView_v2:UpdateStatusCard()
    self.m_leftTime = 0
    if CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_HERO_PVE) > 0 then
        self.m_leftTime = CCCommonUtilsForLua:call("getEffectLeftTimeByNum", EFFECT_VALUE_HERO_PVE)
    end
    if self.m_leftTime > 0 then
        self.ui.m_statusCardTime:setVisible(true)
        self.ui.m_statusCardTime:setString(CC_SECTOA(self.m_leftTime))
    else
        self.ui.m_statusCardTime:setVisible(false)
    end
end

function HeroPveMainView_v2:onPveMapNode_v2_updateView()
    self:updateTitle()

   if CCCommonUtilsForLua:isFunOpenByKey("hero_challenge_optimize")  then
      local stage = self.PveDataController.getInstance():getCurStage() 
       local isPass = tonumber(self.PveDataController.getInstance().maxStagePass)
    --    dump(isPass,"PveDataController.getInstance().maxStagePass")
       self.m_sprWin:setVisible(isPass == 1)

       if (stage > 15) then
        stage = 15
       end
       self.ui.m_BMFontPro:setString(stage.."/"..15)
   end

   if self.PveDataController.getInstance():isInEndlessView() then
        self:updateEndlessView()
   end

end

function HeroPveMainView_v2:initEndlessData()
    utils.requestServer( 'endlessChall.getRoadView', nil, nil, function ( tbl )
        -- dump( tbl, 'endlessChall.getRoadView,,,' , 10)
        local PveDataController = require("game.Training.PveDataController")
        PveDataController.getInstance():refreshEndlessAllLevelBase(tbl)
    end )
end

function HeroPveMainView_v2:initData()
    -- dump("HeroPveMainView_v2:initData+++")
    local PveDataController = require("game.Training.PveDataController")
    GameController:call("getInstance"):call("showWaitInterface")
    local cmd = Drequire("game.Training.command.PveGetAllLevelsCmd"):create(function(tbl)
        GameController:call("getInstance"):call("removeWaitInterface")
        PveDataController.getInstance():refreshAllLevelBase(tbl)
    end,
    function(tbl)
        GameController:call("getInstance"):call("removeWaitInterface")
    end)
    cmd:sendAndRelease()
end

function HeroPveMainView_v2:showHeroList()
    local view = Drequire("game.Training.PveHeroListView"):create()
    PopupViewController:call("addPopupView", view)
end

function HeroPveMainView_v2:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_listNode, x, y) then
        self.m_touchPoint = ccp(x, y)
        self.m_touchTimeStamp = GlobalData:call("getTimeStamp")
        return true
    end
    return false
end

function HeroPveMainView_v2:onTouchEnded(x, y)
    local timePass = GlobalData:call("getTimeStamp") - self.m_touchTimeStamp
    if timePass > 1 then return end

    local moveDis = ccpDistance(self.m_touchPoint, ccp(x, y))
    if moveDis > 10 then return end

    if self.PveDataController.getInstance().isAttacing then
        return
    end

    self:showHeroList()
end

function HeroPveMainView_v2:onHeroListClick(pSender, event)
    --self:showHeroList()
end

function HeroPveMainView_v2:popRewardView()
     self:onClickCheckAllReward()
end

--查看通关全部奖励
function HeroPveMainView_v2:onClickCheckAllReward(pSender, event)
    if self.PveDataController.getInstance().isAttacing then
        return
    end

    if self.PveDataController.getInstance():isInEndlessView() then
        self.PveDataController.getInstance():parseEndlessReward()
        return
    end

   --全部奖励数据
    local rewardArr= {}
    Drequire("game.CommonPopup.HeroPveRewardShowView")

    local PveController = require("game.Training.PveController")
    local PveDataController = require("game.Training.PveDataController")

    local group = PveDataController.getInstance().groupId
    
    local armyInfoList = PveController.getInstance():getArmyInfoList(group)
    
    local requestRewardArr = {}
    for k,v in pairs(armyInfoList) do     
       
        local rwdData = arrayToLuaTable(GlobalData:call("getCachedRewardData",v.card_reward_show))
        if #rwdData == 0 then
            table.insert(requestRewardArr,v.card_reward_show)
            GlobalData:call("checkAndRequestRewardData", v.card_reward_show)
        else 
      
            for k,v in pairs(rwdData) do
                if rewardArr[v.value.id] then

                   rewardArr[v.value.id].value.num =  rewardArr[v.value.id].value.num +  v.value.num
                else
                    rewardArr[v.value.id]  =  v  
                end
               
            end          
                
        end               
    end
    if #requestRewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", requestRewardArr)
        return
    end   
    -- dump(rewardArr,"self.rewardArr------")

    local  list = {}
    for k,v in pairs(rewardArr) do
        list[#list+1] = v
    end
    local view = HeroPveRewardShowView.create(list, getLang("105823"), false, nil)
    PopupViewController:call("addPopupView", view)
   
end

function HeroPveMainView_v2:onReButtonClick(pSender, event)
    if self.PveDataController.getInstance().isAttacing then
        return
    end

    local PveDataController = require("game.Training.PveDataController")
    local resetTime = PveDataController.getInstance().lastResetTimes
    --Dprint("@@ onReButtonClick ",resetTime)
    resetTime = tonumber(resetTime)
    if resetTime > 0 then
        -- 4502043=您将重置所有关卡和选择的英雄\n并且还可以选择不同的难度进行试炼
        YesNoDialog:call("show", getLang("4502043"), cc.CallFunc:create(function (  )
            --self:showLevelSelectView()
            self:resetCmd()
        end))

    else
        -- 169078=已达到今天最大重置次数，无法重置
        YesNoDialog:call("show", getLang("169078"))
    end


end

function HeroPveMainView_v2:resetCmd()
    --Dprint("@@ HeroPveMainView_v2:resetCmd()")
    GameController:call("getInstance"):call("showWaitInterface")
    local cmd = Drequire("game.Training.command.PveResetTrainingCmd"):create(function(tbl)
        --dump(tbl,"@@ HeroPveMainView_v2:resetCmd")
        GameController:call("getInstance"):call("removeWaitInterface")
        local PveDataController = require("game.Training.PveDataController")
        PveDataController:getInstance():refreshAllLevelBase(tbl)
    end,
    function(tbl)
        GameController:call("getInstance"):call("removeWaitInterface")
    end)
    cmd:sendAndRelease()
end

function HeroPveMainView_v2:onClickAttackAll(pSender, event)
    if self.PveDataController.getInstance().isAttacing then
        return
    end

    local ctl = require("game.Training.PveDataController").getInstance()
    if not ctl:isCanSaoDang()then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("4502097"))
    elseif ctl:hasPassMax() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("4502091"))
    else
        local view = Drequire("game.hero.NewHeroClean.HeroTowerCleanPopupView_v2"):create(self)
        PopupViewController:call("addPopupView", view)
    end
end

function HeroPveMainView_v2:showLevelSelectView()
    local view = Drequire("game.Training.HeroPveLevelSelectView"):create()
    PopupViewController:call("addPopupView", view)
end

function HeroPveMainView_v2:onClickReport(pSender, event)
    if self.PveDataController.getInstance().isAttacing then
        return
    end
    
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("openMailDrogonTower"), "name")
    LuaController:call("openPopViewInLua", dict)
end

function HeroPveMainView_v2:onStatusCardBtn(pSender, event)
    if self.PveDataController.getInstance().isAttacing then
        return
    end

    local effctValue = CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_HERO_PVE)
    if effctValue > 0 then
        local leftTime = CCCommonUtilsForLua:call("getEffectLeftTimeByNum", EFFECT_VALUE_HERO_PVE)
        LuaController:flyHint("", "", getLang("301147", CC_SECTOA(leftTime)))
    else
        if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
            CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
        else
            local view = MonthCardView:call("create")
            PopupViewController:addPopupInView(view)
        end
    end
end

function HeroPveMainView_v2:updateTitle()
    if self.m_lblTitle then
        local PveDataController = require("game.Training.PveDataController")
        local groupId = tonumber(PveDataController:getInstance().groupId)
        if groupId == 1 then
            self.m_lblTitle:call("setString", getLang("4502092"))
        elseif groupId == 2 then
            self.m_lblTitle:call("setString", getLang("4502093"))
        elseif groupId == 3 then
            self.m_lblTitle:call("setString", getLang("4502094"))
        elseif groupId == 4 then
            self.m_lblTitle:call("setString", getLang("52052078"))
        end
    end
end

-- 无尽的试炼
function HeroPveMainView_v2:setProcessLabel()
    local leadRate = tonumber(self.PveDataController.getInstance().leadRate) or 0
    local formatStr = string.format( "%.2f%%", leadRate)
    local str = ""
    if leadRate < 30 then
        str = getLang("52052112", formatStr)
    elseif leadRate  < 70 then
        str = getLang("52052113", formatStr)
    else
        str = getLang("52052114", formatStr)
    end
    self.ui.m_nodeHytext:removeAllChildren()
    local text = IFHyperlinkText:call("create",str,cc.size(460,0),true,false)
    text:setAnchorPoint(cc.p(0.5, 0.5))
    text:setPosition(self.ui.m_lblProcess:getPosition())
    self.ui.m_nodeHytext:addChild(text)
end

function HeroPveMainView_v2:updateEndlessView()
    -- 无尽的试炼
    if self.m_sprWin then
        self.m_sprWin:setVisible(false)
    end
    self.ui.m_statusCard:setVisible(false)
    self.ui.m_reButton:setVisible(false)
    self.ui.m_btnNode3:setVisible(false)
    self.ui.m_nodeProcess:setVisible(true)
    self.ui.m_BMFontPro:setString(self.PveDataController.getInstance():getCurStage())
    self:setProcessLabel()

    self.ui.m_nodeProcess:setPositionY(self.nodeProcessHeight)
    self.ui.m_btnNode2:setPositionY(self.btnNode2Height)
    self.ui.m_nodeAllReward:setPositionY(self.nodeAllRewardHeight)
end


return HeroPveMainView_v2