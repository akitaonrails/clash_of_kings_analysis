local AllianceLegendRewardView = class("AllianceLegendRewardView", function() return PopupBaseView:call("create") end)
AllianceLegendRewardView.__index = AllianceLegendRewardView


function AllianceLegendRewardView:create(info)
	local view = AllianceLegendRewardView.new()
	Drequire("game.AllianceLegend.AllianceLegendRewardView_ui"):create(view)
	if view:initView(info) == false then
		return nil
	end
	return view
end

function AllianceLegendRewardView:initView( info )
	self.m_info = info
	CCLoadSprite:call("doResourceByCommonIndex",101, true)
	CCLoadSprite:call("doResourceByCommonIndex",520, true)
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
	local extH = self:getExtendHeight()
	self.ui.m_mainNode:setPositionY(self.ui.m_mainNode:getPositionY()+extH)
	self:refreshView()
end

function AllianceLegendRewardView:refreshView(  )

	self.ui.m_curPointLabel:setString(getLang("160674") .. self.m_info.curScore)
	-- self.ui.m_goalLabel:setString(getLang("160675") .. tostring(self.m_info.curScore - ))
	local rewardStepList = AllianceLegendManager:getRewardStepList()
	-- dump(rewardStepList, "AllianceLegendRewardView:refreshView") 
	local stepData = {}
	local prePointTmp = 0
	function sortById( a,b )
        return tonumber(a.score_limit) < tonumber(b.score_limit)
    end
    table.sort(rewardStepList,sortById)
	for k, v in pairs(rewardStepList) do 
		-- if v.level ~= "1" then
			stepData[#stepData+1] = {
				userPoint = self.m_info.curScore,
				curPoint = tonumber(v.score_limit),
				prePoint = prePointTmp
			}
			if prePointTmp <= self.m_info.curScore then
				self.ui.m_goalLabel:setString(getLang("160675") .. tostring(math.max(tonumber(v.score_limit) - self.m_info.curScore , 0)))
			end
			prePointTmp = tonumber(v.score_limit)

		-- end
	end
	-- function sortById( a,b )
 --        return tonumber(a.score_limit) < tonumber(b.score_limit)
 --    end
 --    table.sort(rewardStepList,stepData)
	self.ui:setTableViewDataSource("m_stepTableView", stepData)

	local listData = {}




	for k, v in pairs(rewardStepList) do 
		local rewardId = v.reward
		local rwd = GlobalData:call("getCachedRewardData", rewardId)
	    local rwdData = arrayToLuaTable(rwd)
	    if #rwdData == 0 then
		    GlobalData:call("checkAndRequestRewardData", rewardId)
	    end
	    listData[#listData+1] = {
			data = v.score_limit,
			showType = 2,
		}
		for kk,vv in pairs(rwdData) do
			listData[#listData+1] = {
				data = vv,
				showType = 1,
			}
		end
	end
	-- dump(listData, "AllianceLegendRewardView:refreshView listData") 
	self.ui:setTableViewDataSource("m_rewardListView", listData)
end

function AllianceLegendRewardView:onEnter(  )
	registerScriptObserver(self, self.refreshView, MSG_GET_REWARD_DETAIL_BACK)
end

function AllianceLegendRewardView:onExit(  )
	unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function AllianceLegendRewardView:onClickClose(  )
	self:call("closeSelf")
end

function AllianceLegendRewardView:onHelpBtnClick(  )
	LuaController:call("showFAQ","45287")
end

function AllianceLegendRewardView:onTouchBegan( x, y )
	return true	
end

function AllianceLegendRewardView:onTouchMoved( x, y )
	
end

function AllianceLegendRewardView:onTouchEnded( x, y )
	
end
return AllianceLegendRewardView
