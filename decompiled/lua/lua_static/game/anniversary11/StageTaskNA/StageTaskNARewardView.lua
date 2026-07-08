-- 周年庆阶段活动-奖励
local StageTaskNARewardView = class("StageTaskNARewardView", PopupBaseView)

function StageTaskNARewardView:create() 
    local view = StageTaskNARewardView.new()
    Drequire("game.anniversary11.StageTaskNA.StageTaskNARewardView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function StageTaskNARewardView:initView()
    self.ctrl = require("game.anniversary11.StageTaskNA.StageTaskNAController").getInstance()
    self.pageIndex = -1
    self.curSel = -1
    self.m_listData = {}
    registerTouchHandler(self)

    self.stageList = self.ctrl:getStageList()
    if #self.stageList > 1 and not self.tabNode then
        local params = {
            ccbi = "StageTaskTabBtn.ccbi",
            tabList = self.stageList,
            m_tabNode = self.ui.m_tabNode1,
            changeTabSelect = function(idx)
                self:changeTabSelect(idx)
            end
        }
        self.tabNode = Drequire("game.anniversary11.Anniversary11TabNode"):create(params)
        self.ui.m_tabNode1:addChild(self.tabNode)
    end
    self:changePage(1)

    return true
end

function StageTaskNARewardView:onClickPage(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local tag = pSender:getTag()
    self:changePage(tag)
end

function StageTaskNARewardView:changePage( index )
	if self.pageIndex == index then
		return
	end
	self.pageIndex = index
    for i=1,2 do
        self.ui["m_pageBtn"..i]:setEnabled(index ~= i)
    end

    local showStageTab = index == 1 and #self.stageList > 1
    self.ui.m_tabNode1:setVisible(showStageTab)
    local size = self.ui.m_listNode2:getContentSize()
    local height = (self.pageIndex == 2 or #self.stageList <= 1) and size.height or size.height-80
    local cSize = cc.size(size.width, height)
    self.ui.m_listNode1:setContentSize(cSize)
    self.ui.m_contentTable:setViewSize(cSize)
    
    local descPosY = self.ui.m_pageTabNode:getPositionY()
    descPosY = (self.pageIndex == 2 or #self.stageList <= 1) and descPosY-80 or 170
    self.ui.m_contentNode:setPositionY(descPosY)

    if self.curSel == -1 and index == 1 then
        local defaultIdx = self.ctrl.m_currentStage~=-1 and self.ctrl.m_currentStage or 1
        self:changeTabSelect(defaultIdx, true)
        if self.tabNode then
            self.tabNode:setOffsetByIdx(defaultIdx)
        end
        return
    end
    self:refreashData()
end

function StageTaskNARewardView:changeTabSelect( idx, isInit )
    if self.curSel == idx then
        return
    end
    if not isInit then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end
    self.curSel = idx
    local topTableView = self.tabNode and self.tabNode.topTableView or {}
    for i=1,#topTableView do
        topTableView[i]:updateSelect(self.curSel == i)
    end
    
    self:refreashData()
end

function StageTaskNARewardView:refreashData()
    local myRank = self.ctrl:getSelfRankInfo()
    local selfRankNum = atoi(myRank.rank)
    local myRankRewardId = ""
    local stageData = self.ctrl.m_allRankInfo
    local descId = "53119824"
    if self.pageIndex == 1 then
        stageData = self.stageList[self.curSel]
        descId = "53119823"
    end
    self.ui.m_lbDesc:setString(getLang(descId, stageData.limitRank, stageData.limitPoint))
    local temp = {}
    local rewardTemp = string.splitNSep(stageData.rankReward,"|;")
    for i,v in ipairs(rewardTemp) do
        local info = {index = i,rankStr = v[1],rewardId = v[2]}
        temp[i] = info

        if selfRankNum ~= -1 and not string.isNilOrEmpty(v[1]) and myRankRewardId =="" then
            local keyTmp = string.split(v[1], "-")
            local key = v[1]
            if #keyTmp == 2 and (selfRankNum >= atoi(keyTmp[1]) and selfRankNum <= atoi(keyTmp[2])) then 
                myRankRewardId = v[2]
            end
        end
    end
    self.ui:setTableViewDataSource("m_contentTable", temp)
    
    for i=1,3 do
        self.ui["m_numspr"..i]:setVisible(selfRankNum == i)
    end
    self.ui.m_numText:setVisible(selfRankNum> 3 or selfRankNum == -1)  
    local rankStr = selfRankNum == -1 and getLang("150290") or selfRankNum
    self.ui.m_numText:setString(rankStr)
    self.ui.m_rankDesc:setVisible(selfRankNum == -1)
    if selfRankNum > 0 then
        self:checkRewardId(myRankRewardId)
    end
end

function StageTaskNARewardView:checkRewardId(rewardId)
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

function StageTaskNARewardView:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_iconNode:removeAllChildren()
    local tn = utils.getMultiRewardNode(self.m_rewards,{410.0,"icon_kuang.png",
    80,75,0.68,{cc.c3b(255, 255, 255),18},-5})
    self.ui.m_iconNode:addChild(tn)
end

function StageTaskNARewardView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function StageTaskNARewardView:onTouchMoved(x, y)
end

function StageTaskNARewardView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:onClickClose()
    end
end

function StageTaskNARewardView:onClickClose()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:call("closeSelf")
end

return StageTaskNARewardView