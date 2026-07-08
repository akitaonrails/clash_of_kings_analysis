
---昔日巨龙王者界面 排行榜奖励界面cell
local FestivalActDragonRewardCell = class("FestivalActDragonRewardCell", function()
    return CCTableViewCell:new() 
end)

function FestivalActDragonRewardCell:create()
    local view = FestivalActDragonRewardCell.new()
    Drequire("game.FestivalActivities.FestivalActDragonRewardCell_ui"):create(view, 0)
    return view
end
function FestivalActDragonRewardCell:refreshCell(info, idx)
    self.rewardId = info.rewardId
    self.ui.m_lbDesc:setString(info.title)
    self:getRewardBack()
end

function  FestivalActDragonRewardCell:getRewardBack(ref)
    
    if ref and ref:getCString() ~= self.rewardId then
         return
    end
   
    local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    if rwd then
        local data = arrayToLuaTable(rwd) 
        self.ui:setTableViewDataSource("m_listTableView", data)
    else
        GlobalData:call("shared"):call("requestRewardData", self.rewardId)
    end
end

function FestivalActDragonRewardCell:onEnter()
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK") 
end
function FestivalActDragonRewardCell:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
return FestivalActDragonRewardCell