---王者归来 新玩法介绍cell
local KingReturnWaysIntroductionCell = class("KingReturnWaysIntroductionCell", function()
    return CCTableViewCell:new()
end)
function KingReturnWaysIntroductionCell:create(viewSize)

    local node = KingReturnWaysIntroductionCell.new()
    Drequire("game.activity.toNewServer.KingReturnWaysIntroductionCell_ui"):create(node, 0,viewSize)	
	 return node 
end
function KingReturnWaysIntroductionCell:refreshCell(info,idx)
    -- body
    self.ui.m_nodebg:removeAllChildren()
    local icon = CCLoadSprite:createSprite(info.pic)
    icon:setAnchorPoint(ccp(0.5, 1))
    self.ui.m_nodebg:addChild(icon)
    self.rewardId = info.rewardId
    self:getRewardBack()
    self.ui.m_btnGet:setEnabled(info.isReward ==  false)
    local str = getLang("101313") -- 领取
    if info.isReward then
        str = getLang("101312") -- 已领取
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, str)
    self.info = info
end
function KingReturnWaysIntroductionCell:getRewardBack(ref)
    if ref and ref:getCString() ~= self.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)
    else
        local rewardData = arrayToLuaTable(reward)
        self.ui:setTableViewDataSource("m_listTableView", rewardData)
    end
end
function KingReturnWaysIntroductionCell:onExit()
    -- body
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
function KingReturnWaysIntroductionCell:onEnter()
    -- body
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function KingReturnWaysIntroductionCell:onClickBtnGetRewad( ... )
    self.ui.m_btnGet:setEnabled(false)
    if self.info.reqRewardData then
        self.info.reqRewardData()
    end
end
 
return KingReturnWaysIntroductionCell