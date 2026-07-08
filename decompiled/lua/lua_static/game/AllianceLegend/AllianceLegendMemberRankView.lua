local AllianceLegendMemberRankView = class("AllianceLegendMemberRankView", function() return PopupBaseView:call("create") end)
AllianceLegendMemberRankView.__index = AllianceLegendMemberRankView

---------------------------------
AllianceLegendRankListCmd = class("AllianceLegendRankListCmd", LuaCommandBase) -- 一键升级协议
function AllianceLegendRankListCmd.create()
    MyPrint("AllianceLegendRankListCmd.create")
    local ret = AllianceLegendRankListCmd.new()
    ret:initWithName("alliancebounty.openrank")
    return ret
end

function AllianceLegendRankListCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("AllianceLegendRankListCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("alliance_legend_rank_refresh", params)
    return true
end

-------------------------------
function AllianceLegendMemberRankView:create(info)
	local view = AllianceLegendMemberRankView.new()
	Drequire("game.AllianceLegend.AllianceLegendMemberRankView_ui"):create(view, 0)
	if view:initView(info) == false then
		return nil
	end
	return view
end

function AllianceLegendMemberRankView:initView( info )

	local oldBgHeight = self.ui.m_buildBG:getContentSize().height
	local winSize = cc.Director:sharedDirector():getIFWinSize()
	self.ui.m_buildBG:setScaleY(winSize.height/852)

	local oldListPosY = self.ui.m_infoList:getPositionY()
	self.ui.m_infoList:setViewSize(cc.size(winSize.width, winSize.height - 220))
	self.ui.m_infoList:setPositionY(self.ui.m_infoList:getPositionY()-winSize.height+840)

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
	local cmd = AllianceLegendRankListCmd:create()
	cmd:send()
end

function AllianceLegendMemberRankView:refreshView( params )
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceLegendMemberRankView:refreshView tbl = ")
	local ranksData = tbl.ranks
	if ranksData then
		table.sort(ranksData, function(a, b)
	        return tonumber(a.score) > tonumber(b.score)
	    end)
	    self.ui:setTableViewDataSource("m_infoList", ranksData)
	end
end

function AllianceLegendMemberRankView:setSelfRank( params )
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceLegendMemberRankView:setSelfRank tbl = ", tbl)
	local rank = tbl.rank
	if rank then 
		self.ui.m_rankText:setString(tostring(rank))
	end
end



function AllianceLegendMemberRankView:onEnter(  )
	self:setTitleName(getLang("160667"))
	registerScriptObserver(self, self.refreshView, "alliance_legend_rank_refresh")
	registerScriptObserver(self, self.setSelfRank, "alliance_legend_rank_set_self_rank")
end

function AllianceLegendMemberRankView:onExit(  )
	unregisterScriptObserver(self, "alliance_legend_rank_refresh")
	unregisterScriptObserver(self, "alliance_legend_rank_set_self_rank")
end

function AllianceLegendMemberRankView:onTouchBegan( x, y )
	return true	
end

function AllianceLegendMemberRankView:onTouchMoved( x, y )
	
end

function AllianceLegendMemberRankView:onTouchEnded( x, y )
	
end
return AllianceLegendMemberRankView
