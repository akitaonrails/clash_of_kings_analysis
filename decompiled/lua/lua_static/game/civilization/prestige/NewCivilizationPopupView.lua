local NewCivilizationPopupView = class("NewCivilizationPopupView", function() return PopupBaseView:call("create") end)
NewCivilizationPopupView.__index = NewCivilizationPopupView
-------------------------------------------
NewCivilizationCmd = class("NewCivilizationCmd", LuaCommandBase)
function NewCivilizationCmd.create()
    local ret = NewCivilizationCmd.new()
    ret:initWithName("civilization.prestige.info")
    return ret
end

function NewCivilizationCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("Civilization_Info_Refresh",params)
    return true
end


-------------------------------------------
function NewCivilizationPopupView:create()
	local ret = NewCivilizationPopupView.new()
    Drequire("game.civilization.prestige.NewCivilizationPopupView_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function NewCivilizationPopupView:initView(  )
	self.ui.m_titleLabel:setString(getLang("190364"))

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	local cmd = NewCivilizationCmd.create()
    cmd:send()
end

function NewCivilizationPopupView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		PopupViewController:call("removePopupView", self)
	end
end

function NewCivilizationPopupView:getDataback( ref )
	local tbl = dictToLuaTable(ref)
	dump(tbl.prestiges, "24355667")
	self.ui:setTableViewDataSource("m_listTableView", tbl.prestiges)
end

function NewCivilizationPopupView:onEnter(  )
	registerScriptObserver(self, self.getDataback, "Civilization_Info_Refresh")
end

function NewCivilizationPopupView:onExit(  )
	unregisterScriptObserver(self, "Civilization_Info_Refresh")
end



return NewCivilizationPopupView