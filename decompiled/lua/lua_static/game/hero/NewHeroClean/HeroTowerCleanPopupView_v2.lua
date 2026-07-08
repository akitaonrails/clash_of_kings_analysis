--英雄试炼之扫荡
local HeroTowerCleanPopupView_v2 = class("HeroTowerCleanPopupView_v2",
    function()
        return PopupBaseView:create()
    end
)
HeroTowerCleanPopupView_v2.__index = HeroTowerCleanPopupView_v2

local hero_tower_clean_state_before = 0
local hero_tower_clean_state_doing = 1
local hero_tower_clean_state_after = 2

function HeroTowerCleanPopupView_v2:create(parentView)
    local view = HeroTowerCleanPopupView_v2.new()
    Drequire("game.hero.NewHeroClean.HeroTowerCleanPopupView_v2_ui"):create(view, 0)
    if view:initView(parentView) == false then
        return nil
    end
    return view
end

function HeroTowerCleanPopupView_v2:ctor()
    self.HeroTowerCleanController = require("game.hero.NewHeroClean.HeroTowerCleanController").getInstance()
end

function HeroTowerCleanPopupView_v2:initView(parentView)
    self.parentView = parentView
    self.curCleanState = hero_tower_clean_state_before
    self:setHDPanelFlag(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.m_titleTxt:setString(getLang("169821"))
    self.ui.m_labelDesc:setString(getLang("169826"))        --169826=扫荡没有兵力损耗
    self.ui.m_saodangTip:setString(getLang("4502099"))      --4502099=请点击开始扫荡
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_challengeBtn, getLang("4502098"))  --4502098=开始扫荡
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("105086"))         --105086=获取
    self.ui.m_storeNode:setVisible(true)

    self.isUseItem = true
    if CCCommonUtilsForLua:isFunOpenByKey("herotrial_sweep_close") then --是否废掉扫荡卷，但是优先消耗未使用的道具
        self.isUseItem = getToolCount(213575) > 0
    end
    self.ui.m_saodangquan:removeAllChildren()
    if self.isUseItem then
        self.ui.m_saodangquantip:setString(getLang("4502089")) -- 4502089=试炼扫荡卷
        local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", "213575", "icon")
        local spr = CCLoadSprite:call("createSprite", icon .. ".png")
        if spr then
            spr:setScale(0.5)
            self.ui.m_saodangquan:addChild(spr)
        end
    else
        _icon = CCLoadSprite:createSprite("ui_gold.png")
        self.ui.m_saodangquan:addChild(_icon)
    end

    self:updateView1(0)
    return true
end

function HeroTowerCleanPopupView_v2:onTouchBegan(x, y)
    return true
end
function HeroTowerCleanPopupView_v2:onTouchMoved(x, y)
    
end
function HeroTowerCleanPopupView_v2:onTouchEnded(x, y)
    if touchInside(self.ui.m_infoList, x, y) then 
        self:removeSchedule2()
    end
    if self.curCleanState == hero_tower_clean_state_doing then
        return
    end
    if touchInside(self.ui.m_touchNode, x, y) == false then
        if self.curCleanState == hero_tower_clean_state_after then
            if self.parentView then
                self.parentView:initData()
            end
        end
        self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")

        CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
        CCSafeNotificationCenter:postNotification("CityAssistView:refreshBtn")
    end
end

function HeroTowerCleanPopupView_v2:onEnter()
    registerScriptObserver(self, self.onHeroTowerCleanInfoBackMsg, HeroTowerCleanInfoBackMsg)
    registerScriptObserver(self, self.onDoHeroTowerCleanBackMsg, DoHeroTowerCleanBackMsg)
    registerScriptObserver(self, self.onDoHeroTowerCleanBackFailMsg, DoHeroTowerCleanBackFailMsg)
    self.HeroTowerCleanController:pullHeroTowerCleanInfo()
end

function HeroTowerCleanPopupView_v2:onExit()
    self:startShowRewards(false)
    unregisterScriptObserver(self, HeroTowerCleanInfoBackMsg)
    unregisterScriptObserver(self, DoHeroTowerCleanBackMsg)
    unregisterScriptObserver(self, DoHeroTowerCleanBackFailMsg)
end

function HeroTowerCleanPopupView_v2:updateView1(remainItemCount)
    if self.isUseItem then
        self.ui.m_saodangquanNum:setString(remainItemCount .. " / 1")
        if remainItemCount > 0 then
            self.ui.m_saodangquanNum:setColor(cc.c3b(0, 100, 0))
            self.ui.m_getBtn:setVisible(false)
        else
            self.ui.m_saodangquanNum:setColor(cc.c3b(139, 0, 0))
            self.ui.m_getBtn:setVisible(true)
        end
    elseif self.HeroTowerCleanController.cleanPriceGold then
        self.ui.m_saodangquanNum:setString(self.HeroTowerCleanController.cleanPriceGold)
    end

    if CCCommonUtilsForLua:isFunOpenByKey("herotrial_sweep_close") then --是否废掉扫荡卷
        self.ui.m_getBtn:setVisible(false)
    end
end

function HeroTowerCleanPopupView_v2:removeSchedule1( )
    if self.entryId1 then
        self:getScheduler():unscheduleScriptEntry(self.entryId1)
    end
    self.entryId1 = nil
end

function HeroTowerCleanPopupView_v2:removeSchedule2( )
    if self.entryId2 then
        self:getScheduler():unscheduleScriptEntry(self.entryId2)
    end
    self.entryId2 = nil
end

function HeroTowerCleanPopupView_v2:addRewardsInTableView( count )
    local tblRewards = self.HeroTowerCleanController.tblRewards
    local curTableRewards = {}
    for k=1, count do 
        if k <= #tblRewards then 
            curTableRewards[#curTableRewards+1] = tblRewards[k]
        end
    end
    self.ui:setTableViewDataSource("m_infoList", curTableRewards)
end

function HeroTowerCleanPopupView_v2:startShowRewards(bStart)
    self.currentRewardCount = nil
    self:removeSchedule1()
    self:removeSchedule2()
    function autoMove2Bottom( dt )
        local curOffset = self.ui.m_infoList:getContentOffset()
        if curOffset.y >= 0 then 
            self:removeSchedule2()
            return 
        end
        curOffset.y = curOffset.y + 30
        self.ui.m_infoList:setContentOffset(curOffset)
    end

    function updateRewardsTableView( dt )
        local tblRewards = self.HeroTowerCleanController.tblRewards
        if not tblRewards or #tblRewards == 0 then
            return
        end
        local totalRewarsCount = #tblRewards
        self.currentRewardCount = self.currentRewardCount+1
        if self.currentRewardCount < 3 then 
            self:addRewardsInTableView(self.currentRewardCount)
        else
            if not self.entryId2 then
                self.curCleanState = hero_tower_clean_state_after
                self.ui.m_storeNode:setVisible(false)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_challengeBtn, getLang("101274")) --101274=确定
                self:removeSchedule1()
                self:addRewardsInTableView(totalRewarsCount)
                self.entryId2 = tonumber(self:getScheduler():scheduleScriptFunc(autoMove2Bottom, 0, false)) 
            end 
        end     
    end

    if bStart then 
        self.currentRewardCount = 0
        updateRewardsTableView(0)
        self.entryId1 = tonumber(self:getScheduler():scheduleScriptFunc(updateRewardsTableView, 0.5, false))
    end
end

function HeroTowerCleanPopupView_v2:onDoHeroTowerCleanBackFailMsg()
    self.curCleanState = hero_tower_clean_state_after
    self.ui.m_storeNode:setVisible(true)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_challengeBtn, getLang("101274")) --101274=确定
end

function HeroTowerCleanPopupView_v2:onDoHeroTowerCleanBackMsg()
    dump("HeroTowerCleanPopupView_v2:onDoHeroTowerCleanBackMsg+++")
    self.ui.m_saodangTip:setVisible(false)
    if self.HeroTowerCleanController.remainItemCount > 0 then
        self.HeroTowerCleanController.remainItemCount = self.HeroTowerCleanController.remainItemCount - 1
        self:updateView1(self.HeroTowerCleanController.remainItemCount)
    end
    self:startShowRewards(false)
    self:startShowRewards(true)
end

function HeroTowerCleanPopupView_v2:onHeroTowerCleanInfoBackMsg()
    dump(self.HeroTowerCleanController, "HeroTowerCleanPopupView_v2:onHeroTowerCleanInfoBackMsg+++",10)
    self:updateView1(self.HeroTowerCleanController.remainItemCount)
end

--扫荡
function HeroTowerCleanPopupView_v2:onChallengeClick()
    if self.curCleanState == hero_tower_clean_state_before then
        self.curCleanState = hero_tower_clean_state_doing

        if CCCommonUtilsForLua:isFunOpenByKey("herotrial_sweep_close") then --是否废掉扫荡卷
            if getToolCount(213575) > 0 then
                self.HeroTowerCleanController:doHeroTowerClean(0)
            else
                local gold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
                if gold < atoi(self.HeroTowerCleanController.cleanPriceGold) then
                    self.curCleanState = hero_tower_clean_state_before
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100001"))  --E100001=金币不足
                    YesNoDialog:call("gotoPayTips")
                else
                    self.HeroTowerCleanController:doHeroTowerClean(1)
                end
            end
        else
            self.HeroTowerCleanController:doHeroTowerClean()
        end
    elseif self.curCleanState == hero_tower_clean_state_after then
        if self.parentView then
            self.parentView:initData()
        end
        self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")
    end
end

--获取道具
function HeroTowerCleanPopupView_v2:onGetBtnClick()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create("213575"))
end

return HeroTowerCleanPopupView_v2