-- 周年庆阶段活动-奖励
local ArmsDrillRankRewardView = class("ArmsDrillRankRewardView", PopupBaseView)

function ArmsDrillRankRewardView:create() 
    local view = ArmsDrillRankRewardView.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillRankRewardView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function ArmsDrillRankRewardView:initView()
    self.ctrl = require("game.anniversary11.ArmsDrill.ArmsDrillController").getInstance()
    self.pageIndex = -1
    self.curSel = -1
    self.m_listData = {}
    registerTouchHandler(self)

    self:refreashData()

    return true
end

function ArmsDrillRankRewardView:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function ArmsDrillRankRewardView:onClickPage(pSender, event)
    local tag = pSender:getTag()
    self:changePage(tag)
end

function ArmsDrillRankRewardView:changeTabSelect( idx )
    if self.curSel == idx then
        return
    end
    self.curSel = idx
    local topTableView = self.tabNode.topTableView
    for i=1,#topTableView do
        topTableView[i]:updateSelect(self.curSel == i)
    end
    
    self:refreashData()
end

function ArmsDrillRankRewardView:refreashData()
    local stageData = self.ctrl.m_rankInfo
    local descId = "53119843"
    self.ui.m_lbDesc:setString(getLang(descId, stageData.limitRank, stageData.limitPoints))
    local temp = {}
    local rewardTemp = string.splitNSep(stageData.rankReward,"|;")
    for i,v in ipairs(rewardTemp) do
        local info = {index = i,rankStr = v[1],rewardId = v[2]}
        temp[i] = info
    end
    self.ui:setTableViewDataSource("m_contentTable", temp)

    local rewards = stageData.myRank
    local selfRankNum = atoi(rewards.rank)
    for i=1,3 do
        self.ui["m_numspr"..i]:setVisible(selfRankNum == i)
    end
    self.ui.m_numText:setVisible(selfRankNum> 3 or selfRankNum == -1)  
    local rankStr = selfRankNum == -1 and getLang("150290") or atoi(rewards.rank)
    self.ui.m_numText:setString(rankStr)
    self.ui.m_rankDesc:setVisible(selfRankNum == -1)
    if selfRankNum > 0 then
        for index, value in ipairs(rewardTemp) do
            local array = string.splitNSep(value[1],"-")
            if selfRankNum >= atoi(array[1]) and selfRankNum <= atoi(array[2]) then
                self:checkRewardId(value[2])
                break
            end
        end
    end
end

function ArmsDrillRankRewardView:checkRewardId(rewardId)
    if string.isNilOrEmpty(rewardId) then return end
    local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", rewardId)

        local function onGetRewardDetailBack(ref)
            local _rewardId = ""
            if ref then _rewardId = ref:getCString() end
            if rewardId and rewardId == _rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
                local rwdData = arrayToLuaTable(reward)
                self:refreshRewardView(rwdData)
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rwdData = arrayToLuaTable(reward)
        self:refreshRewardView(rwdData)
    end
end

function ArmsDrillRankRewardView:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_iconNode:removeAllChildren()
    local tn = utils.getMultiRewardNode(self.m_rewards,{410.0,"icon_kuang.png",
    80,75,0.68,{cc.c3b(255, 255, 255),18},-5})
    self.ui.m_iconNode:addChild(tn)
end

function ArmsDrillRankRewardView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function ArmsDrillRankRewardView:onTouchMoved(x, y)
end

function ArmsDrillRankRewardView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:onClickClose()
    end
end

function ArmsDrillRankRewardView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:call("closeSelf")
end

return ArmsDrillRankRewardView