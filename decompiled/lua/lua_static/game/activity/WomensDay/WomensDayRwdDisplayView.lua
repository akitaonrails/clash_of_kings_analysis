local WomensDayRwdDisplayView = class("WomensDayRwdDisplayView", function()
	return cc.Layer:create()
end)

WomensDayRwdDisplayView.__index = WomensDayRwdDisplayView
local MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
 
function WomensDayRwdDisplayView:create(parent)
	local view = WomensDayRwdDisplayView.new()
	Drequire("game.activity.WomensDay.WomensDayRwdDisplayView_ui"):create(view, 0)
	if view:initView(parent) then
		return view
	end
end

function WomensDayRwdDisplayView:initView(parent)
	self.tblIndex = 1
	self:updateView()
	return true
end

function WomensDayRwdDisplayView:updateView()
	dump("WomensDayRwdDisplayView:updateView+++")
	self:changeData(self.tblIndex)
	local data = MakeController:getData(actId_MakeCakesOnWomensDay)
	if self.tblIndex == 1 then 
		if data and data.tblRwdInfos then
			local k = 1
			for _, info in pairs(data.tblRwdInfos) do
		        if info then
		        	if k~=4 then
		        		for k,v in pairs(info) do 
		        			v.scale = 0.82
		        			v.posy = 75
		        		end
		        	end
					self.ui:setTableViewDataSource("m_listTableView"..k, info)
		        end
		        k = k+1
		    end
		end
	else
		if data.tblMakingRecords then
			self.ui:setTableViewDataSource("m_listTableView5", data.tblMakingRecords)
		end
	end
end

function WomensDayRwdDisplayView:changeData(index)
	self.ui.m_selectSpL:setVisible(index==1)
	self.ui.m_selectSpR:setVisible(index~=1)
	self.ui.m_nodeRwds:setVisible(index==1)
	self.ui.m_nodeProduction:setVisible(index~=1)
end

function WomensDayRwdDisplayView:onRwdsClick()
	self.tblIndex = 1
	self:updateView()
end

function WomensDayRwdDisplayView:onProductionClick()
	self.tblIndex = 2
	self:updateView()
end

function WomensDayRwdDisplayView:updateRwds(ref)
	local data = MakeController:getData(actId_MakeCakesOnWomensDay)
	local needRefresh = false
	if ref and data and data.tblScoreRwdIds then 
    	local rwdId = ref:getCString()
    	for i, id in pairs(data.tblScoreRwdIds) do
	        if rwdId == id then
	            local rwd = GlobalData:call("getCachedRewardData", rwdId)
	            data.tblRwdInfos[i] = arrayToLuaTable(rwd)
	            needRefresh = true
	            break
	        end
	    end
	    if rwdId == data.basicRwdId then 
	        needRefresh = true
	        local rwd = GlobalData:call("getCachedRewardData", rwdId)
	        data.tblRwdInfos[4] = arrayToLuaTable(rwd)
	    end
    end
    if needRefresh then 
    	self:updateView()
    end
end

function WomensDayRwdDisplayView:onEnter()
    registerScriptObserver(self, self.updateView, MakeController.CakeRewardMsg)
    registerScriptObserver(self, self.updateRwds, MSG_GET_REWARD_DETAIL_BACK)
    MakeController:reqCakeRewards(actId_MakeCakesOnWomensDay)
end

function WomensDayRwdDisplayView:onExit()
    unregisterScriptObserver(self, MakeController.CakeRewardMsg)
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

return WomensDayRwdDisplayView