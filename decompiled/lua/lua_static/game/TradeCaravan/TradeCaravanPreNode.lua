local superClass = Drequire("game.anniversary11.Anniversary11PreNode")
local TradeCaravanPreNode = class("TradeCaravanPreNode", superClass)

function TradeCaravanPreNode:create(params)
	local node = TradeCaravanPreNode.new(params)
	if node:initNode(params) then return node end
end

function TradeCaravanPreNode:initNode(params)
    self.super.initNode(self, params)

    local offset = params.offsetY
    self.ui.m_nodeBottom:setPositionY(self.ui.m_nodeBottom:getPositionY() + offset)
    self.ui.m_aniNode:setPositionY(self.ui.m_aniNode:getPositionY() + offset)
    self.ui.m_nodeReward2:setVisible(true)

    self.ui.m_rewardNode:setVisible(true)
    self:setReward()

    local actId = self.params.actId
    local preDesc2 = CCCommonUtilsForLua:call("getPropById", actId, "preDesc2")
    if preDesc2 and preDesc2 ~= "" then
        self.ui.m_lblReward:setString(getLang(preDesc2))
    end
    local preDesc3 = CCCommonUtilsForLua:call("getPropById", actId, "preDesc3")
    if preDesc3 and preDesc3 ~= "" then
        self.ui.m_lblReward2:setString(getLang(preDesc3))
    end
    return true
end

function TradeCaravanPreNode:refreshRewardView(rwdData)
    if rwdData then
        self.m_rewards = {}
        for k, v in pairs(rwdData) do
            self.m_rewards[#self.m_rewards + 1] = v
        end	
    end

    self.ui.m_layerReward:removeAllChildren()
    local width = #self.m_rewards * 100
    local rewardBgWidth = #self.m_rewards * 105
    if width > 500 then
        rewardBgWidth,width = 102 * 5,100 * 5
    end

    local tn = utils.getMultiRewardNode(self.m_rewards,{width,"icon_kuang.png",
    74,100,1,{cc.c3b(255, 255, 255),18},8})
    self.ui.m_layerReward:addChild(tn)
    tn:setPositionY(10)
    local height = self.ui.m_rewardBg:getContentSize().height
    self.ui.m_layerReward:setContentSize(cc.size(width,height))
    self.ui.m_rewardBg:setContentSize(cc.size(rewardBgWidth,height))
end

function TradeCaravanPreNode:refreshRewardView2(rwdData)
    if rwdData then
        self.m_rewards2 = {}
        for k, v in pairs(rwdData) do
            self.m_rewards2[#self.m_rewards2 + 1] = v
        end	
    end

    self.ui.m_layerReward2:removeAllChildren()
    local width = #self.m_rewards2 * 100
    local rewardBgWidth = #self.m_rewards2 * 102
    if width > 500 then
        rewardBgWidth,width = 102 * 5,100 * 5
    end

    local tn = utils.getMultiRewardNode(self.m_rewards2,{width,"icon_kuang.png",
    74,100,1,{cc.c3b(255, 255, 255),18},8})
    self.ui.m_layerReward2:addChild(tn)
    tn:setPositionY(10)
    local height = self.ui.m_rewardBg2:getContentSize().height
    self.ui.m_layerReward2:setContentSize(cc.size(width,height))
    self.ui.m_rewardBg2:setContentSize(cc.size(rewardBgWidth,height))
end

function TradeCaravanPreNode:setReward()
    local actId = self.params.actId
    local preItem = CCCommonUtilsForLua:call("getPropById", actId, "para1")
    local showReward = not string.isNilOrEmpty(preItem) 
    if not showReward then
        return
    end
    local array = {
        CCCommonUtilsForLua:call("getPropById", actId, "para1"),
        CCCommonUtilsForLua:call("getPropById", actId, "para2")
    }
    local arrayReward = {}
    local rewardArr = {}
    for k, v in ipairs(array) do
        local rwd = GlobalData:call("getCachedRewardData", v)
        local rwdData = arrayToLuaTable(rwd)
        if #rwdData == 0 then
            table.insert(rewardArr, v)
        else
            arrayReward[k] = rwdData
        end
    end
    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
    end
    for i=1,2 do
        if arrayReward[i] then
            local array = {}
            for index, value in ipairs(arrayReward[i]) do
                local temp = {
                    type = value.type,
                    value = {
                        id = value.value.id,
                    }
                }
                table.insert(array, temp)
            end
            if i == 1 then
                self:refreshRewardView(array)
            else
                self:refreshRewardView2(array)
            end
        end
    end
end

function TradeCaravanPreNode:onEnter()
    self.super.onEnter(self)
    registerScriptObserver(self, self.setReward, "MSG_GET_REWARD_DETAIL_BACK")
end

function TradeCaravanPreNode:onExit()
    self.super.onExit(self)
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return TradeCaravanPreNode