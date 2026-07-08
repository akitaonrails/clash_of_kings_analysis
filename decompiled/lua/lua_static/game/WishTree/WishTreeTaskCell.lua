--许愿树 cell

local WishTreeTaskCell = class("WishTreeTaskCell", function()
    return CCTableViewCell:new() 
end)
function WishTreeTaskCell:initCell()
    
   
    self.ctrl = require("game.WishTree.WishTreeController").getInstance()
end
function WishTreeTaskCell:create()
    local view = WishTreeTaskCell.new()
    Drequire("game.WishTree.WishTreeTaskCell_ui"):create(view, 0)
    view:initCell()
    return view
end
function WishTreeTaskCell:refreshCell( info, idx )

    if #info.sList == 0 then 
        self.ui.m_lbTitle:setString(getLang(info.title,info.target))
    else 
        self.ui.m_lbTitle:setString(getLang(info.title,unpack(info.sList)))
    end 
   
    self.ui.m_lbPro:setString(table.concat({info.now,"/",info.target}))
    local btnText = info.status == self.ctrl.taskState.FINISH_AND_REWARD and getLang("180015") or getLang("180014")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, btnText)
    self.ui.m_btnGet:setEnabled(info.status ==  self.ctrl.taskState.FINISH_NOT_REWARD)
    self.info = info
    self.index = idx + 1
    self:getRewardBack()
end
function WishTreeTaskCell:getRewardBack(ref)
    local rewardId = self.info.rewardId
	if not rewardId or rewardId == "" then return end
    if ref and ref:getCString() ~= rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",rewardId)
	else
		
        local rewardData = arrayToLuaTable(reward)
        for i, v in ipairs(rewardData) do
            v.scale = 1.1
            v.posy = 30
        end
       
		if not table.isNilOrEmpty(rewardData) then
            self.ui:setTableViewDataSource("m_listTableView",rewardData)
        end
    end
end
function WishTreeTaskCell:onClickBtnGet()
    self.ui.m_btnGet:setEnabled(false)
    self.ctrl:reqTaskReward(self.info.taskId, self.index)
end

function WishTreeTaskCell:onEnter()
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function WishTreeTaskCell:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end



return WishTreeTaskCell
