local BuyMoreGetMoreViewCell = class("BuyMoreGetMoreViewCell", function()
    return cc.Layer:create()
end)

function BuyMoreGetMoreViewCell:create()
	local view = BuyMoreGetMoreViewCell.new()
    Drequire("game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreViewCell_ui"):create(view)
    view:initView()
	return view
end

function BuyMoreGetMoreViewCell:ctor()
    
end

function BuyMoreGetMoreViewCell:onEnter()
    registerScriptObserver(self, self.refreshState, "BuyMoreGetMoreController_reqGetReward_callback")
end

function BuyMoreGetMoreViewCell:initView()
    self.ctrl = require("game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreController").getInstance()
end

function BuyMoreGetMoreViewCell:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "BuyMoreGetMoreController_reqGetReward_callback")
end

function BuyMoreGetMoreViewCell:refreshState(params)
    local stage = params:getCString()
    if self.m_info and self.m_info.stage == stage then
        self.m_info.state = "2"
        self.ui.m_rewardBtn:setEnabled(self.m_info.state  == "1")
        self.ui.m_spFinished:setVisible(self.m_info.state == "2")
        -- self.ui.m_rewardBtn:setVisible(self.m_info.state  == "1")
        self:refreshProgress(self.m_info, self.m_index)
    end
end

function BuyMoreGetMoreViewCell:refreshProgress(info, index)
    self.ui.m_sprProgress2:setVisible(true)
    self.ui.m_sprProgress1:setVisible(info.state ~= "0" or index == self.ctrl:getCurrentIndex()) 
    self.ui.m_sprProgress2:setVisible(index < self.ctrl:getCurrentIndex())
    if self.ctrl:isLastCell(index) then
        self.ui.m_sprProgress2:setVisible(false)
        self.ui.m_spLineBg:setAnchorPoint(cc.p(0.5, 0))
        self.ui.m_spLineBg:setPreferredSize(cc.size(12, 76))
    else
        self.ui.m_spLineBg:setAnchorPoint(cc.p(0.5, 0.5))
        self.ui.m_spLineBg:setPreferredSize(cc.size(12, 152))
    end
    self.ui.m_spBg1:setVisible(not self.ctrl:isLastCell(index))
    self.ui.m_spBg2:setVisible(self.ctrl:isLastCell(index))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("561018"))
    if info.state == "2" then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, "")
    elseif info.state == "0" then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("351397"))
    end
end

function BuyMoreGetMoreViewCell:refreshCell(info, index)
    self.m_info = info
    self.m_index = index + 1
    self.ui.m_lblPoint:setString(CC_CMDITOA(tonumber(info.needPoints)))
    self.ui.m_rewardBtn:setEnabled(info.state == "1")
    self.ui.m_spFinished:setVisible(info.state == "2")
    -- self.ui.m_rewardBtn:setVisible(self.m_info.state ~= "2")
    if info.state == "0" then
        local num = tonumber(info.needPoints) - tonumber(self.ctrl.m_activityData.points)
        self.ui.m_lbDes:setString(getLang("53119808", CC_CMDITOA(num)))
        local sf = CCLoadSprite:call("getSF", "anni11NA_level_off_buymore.png")
        self.ui.m_sprPointsOpen:setSpriteFrame(sf)
    else
        self.ui.m_lbDes:setString(getLang("52145740"))
        local sf = CCLoadSprite:call("getSF", "anni11NA_level_on_buymore.png")
        self.ui.m_sprPointsOpen:setSpriteFrame(sf)
    end
    self:refreshProgress(info, self.m_index)

    self.rewardId = info.reward
    local reward = GlobalData:call("getCachedRewardData", self.rewardId)
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rewardData = arrayToLuaTable(reward)
		        if not table.isNilOrEmpty(rewardData) then
                    -- self.ui:setTableViewDataSource("m_tableView", rewardData)
                    self:setListNode(rewardData)
                end
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rewardData = arrayToLuaTable(reward)
		if not table.isNilOrEmpty(rewardData) then
            -- self.ui:setTableViewDataSource("m_tableView", rewardData)
            self:setListNode(rewardData)
        end
    end
end

function BuyMoreGetMoreViewCell:onBtnRewardClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctrl:reqGetReward(self.m_info.stage)
end

function BuyMoreGetMoreViewCell:setListNode(rewardData)
    for index, value in ipairs(rewardData) do
        if value.value.id == self.ctrl.m_activityData.para1 then
            self.m_currentData = value
            break
        end
    end
    local func = function(node, data)
        if data.itemId == self.ctrl.m_activityData.para1 then
            local view = Drequire("game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreAvatarView"):create(self.m_currentData, self.ctrl.m_activityData.para2, self.ctrl.m_activityData.para3)
            PopupViewController:addPopupView(view)
        end
    end
    local temp = {
        listeners = {},
        emit = function(self, node, data)
            -- 触发所有监听器
            for _, listener in ipairs(self.listeners) do
                listener(node, data)
            end
        end,
        on = function(self, callback)
            table.insert(self.listeners, callback)
        end
    }
    temp:on(function(node, data)
        func(node, data)
    end)
    self.ui.m_nodeList:removeAllChildren()
    local tn = utils.getMultiRewardNode(rewardData, {340,"icon_kuang.png",80,83,0.8,{cc.c3b(255, 255, 255),18},-5}, temp)
    self.ui.m_nodeList:addChild(tn)
end

return BuyMoreGetMoreViewCell