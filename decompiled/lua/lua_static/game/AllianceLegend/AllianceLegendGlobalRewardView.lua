local AllianceLegendGlobalRewardView = class("AllianceLegendGlobalRewardView", function() return PopupBaseView:call("create") end)
AllianceLegendGlobalRewardView.__index = AllianceLegendGlobalRewardView


function AllianceLegendGlobalRewardView:create(info)
	local view = AllianceLegendGlobalRewardView.new()
	Drequire("game.AllianceLegend.AllianceLegendGlobalRewardView_ui"):create(view)
	if view:initView(info) == false then
		return nil
	end
	return view
end

function AllianceLegendGlobalRewardView:initView( info )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then  
			return self:onTouchMoved(x, y)  
		else  
			return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	self:refreshView()
end

function AllianceLegendGlobalRewardView:refreshView(  )
	local tmp = AllianceLegendManager:getGlobalRewardList()
	-- dump(tmp, "AllianceLegendGlobalRewardView:refreshView")
	local listData = {}
	local lastKey = ""
	for idx=1, #tmp do 
		local rwd = GlobalData:call("getCachedRewardData", tmp[idx].rewardId)
	    local rwdData = arrayToLuaTable(rwd)
	    if #rwdData == 0 then
		    GlobalData:call("checkAndRequestRewardData", tmp[idx].rewardId)
	    end
		-- local reward = 
		-- if listData[k] == nil then
		-- else
		local key = ""
		local keyTmp = string.split(tmp[idx].rankStr, "-")
		if #keyTmp == 2 then 
			if keyTmp[1] == keyTmp[2] then 
				key = keyTmp[1]
			else
				key = tmp[idx].rankStr
			end
		end


		listData[#listData+1] = {
			data = key,
			showType = 0,
		}
		for kk,vv in pairs(rwdData) do
			listData[#listData+1] = {
				data = vv,
				showType = 1,
			}
		end
	end
	-- dump(listData, "AllianceLegendGlobalRewardView:refreshView222222")
	self.ui:setTableViewDataSource("m_pTableView1", listData)
end

-- function AllianceLegendGlobalRewardView:refreshView(  )
-- 	local rwd = GlobalData:call("getCachedRewardData", self.m_rewardId)
--     local rwdData = arrayToLuaTable(rwd)
-- end

function AllianceLegendGlobalRewardView:onEnter(  )
	registerScriptObserver(self, self.refreshView, MSG_GET_REWARD_DETAIL_BACK)
end

function AllianceLegendGlobalRewardView:onExit(  )
	unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function AllianceLegendGlobalRewardView:onTouchBegan( x, y )
	return true	
end

function AllianceLegendGlobalRewardView:onTouchMoved( x, y )
	
end

function AllianceLegendGlobalRewardView:onTouchEnded( x, y )
	
end

function AllianceLegendGlobalRewardView:onCloseBtnClick(  )
	self:call("closeSelf")
end
return AllianceLegendGlobalRewardView
