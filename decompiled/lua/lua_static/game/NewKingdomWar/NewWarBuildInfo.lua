local NewWarBuildInfo = class("NewWarBuildInfo", function() return PopupBaseView:call("create") end)
NewWarBuildInfo.__index = NewWarBuildInfo


local SelectWarTimeCmd = class("SelectWarTimeCmd", LuaCommandBase)
function SelectWarTimeCmd.create(timeIndex)
    MyPrint("SelectWarTimeCmd.create", timeIndex)
    local ret = SelectWarTimeCmd.new()
    ret:initWithName("kingdom.nextTime.set")
    ret:putParam("timeIndex",CCInteger:create(timeIndex))
    return ret
end

function SelectWarTimeCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("SelectWarTimeCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("war_time_select_success", params)
    return true
end



function NewWarBuildInfo:create(info)
	local view = NewWarBuildInfo.new()
	Drequire("game.NewKingdomWar.NewWarBuildInfo_ui"):create(view,1)
	if view:initView(info) == false then
		return nil
	end
	return view
end

function NewWarBuildInfo:initView( info )
	
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		-- elseif eventType == "moved" then  
		-- 	return self:onTouchMoved(x, y)  
		else  
			return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	self:refreshView()
end

function NewWarBuildInfo:refreshView()
	if NewKingdomWarController.m_timeSelectStr then 
		local tmpVec = string.split(NewKingdomWarController.m_timeSelectStr, "|")
		dump(tmpVec," NewWarBuildInfo:refreshView")
		self.ui:setTableViewDataSource("m_timeTableView", tmpVec)
	end
end

function NewWarBuildInfo:onWarTimeBtnClick(  )
	MyPrint("NewWarBuildInfo:onWarTimeBtnClick", self.m_selectTimeIdx)
	local cmd = SelectWarTimeCmd.create(self.m_selectTimeIdx)
	cmd:send()
end

function NewWarBuildInfo:onInfoClick(  )
	LuaController:call("showFAQ","45201")
end


function NewWarBuildInfo:onTouchBegan( x,y )
	return true
end

function NewWarBuildInfo:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x, y) then 
		self:call("closeSelf")
	end
end


function NewWarBuildInfo:updatePressStatus( params )
	local tbl = dictToLuaTable(params)
	self.m_selectTimeIdx = tbl.selectIdx
end

function NewWarBuildInfo:selectSuccess( params )
	PopupViewController:call("removeAllPopupView")
end

function NewWarBuildInfo:onEnter(  )
	registerScriptObserver(self, self.updatePressStatus, "new_war_time_select")
	registerScriptObserver(self, self.selectSuccess, "war_time_select_success")
end

function NewWarBuildInfo:onExit(  )
	unregisterScriptObserver(self, "new_war_time_select")
	unregisterScriptObserver(self, "war_time_select_success")
end

return NewWarBuildInfo
