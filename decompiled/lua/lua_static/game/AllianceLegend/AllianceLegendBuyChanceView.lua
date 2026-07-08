local AllianceLegendBuyChanceView = class("AllianceLegendBuyChanceView", function() return PopupBaseView:call("create") end)
AllianceLegendBuyChanceView.__index = AllianceLegendBuyChanceView

---------------------------------
AllianceLegendBuyChanceCmd = class("AllianceLegendBuyChanceCmd", LuaCommandBase) -- 一键升级协议
function AllianceLegendBuyChanceCmd.create(name)
    MyPrint("AllianceLegendBuyChanceCmd.create")
    local ret = AllianceLegendBuyChanceCmd.new()
    ret:initWithName("alliancebounty.incr")
    return ret
end

function AllianceLegendBuyChanceCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("AllianceLegendBuyChanceCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("alliance_legend_quest_refresh", params)
    return true
end

---------------------------------

function AllianceLegendBuyChanceView:create(gold, canBuyTimes)
	local ret = AllianceLegendBuyChanceView.new()
    Drequire("game.AllianceLegend.AllianceLegendBuyChanceView_ui"):create(ret, 1)
    if ret:initView(gold, canBuyTimes) == false then
        return nil
    end
    return ret
end

function AllianceLegendBuyChanceView:initView( gold, canBuyTimes )
	self.ui.m_nameLabel:setString(getLang("160665", canBuyTimes))
	self.ui.m_goldNumLabel:setString(tostring(gold))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, getLang("102148"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, getLang("108532"))
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		else
			return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
end

function AllianceLegendBuyChanceView:onBuyBtnClick(  )
	local cmd = AllianceLegendBuyChanceCmd:create()
	cmd:send()
	PopupViewController:call("removePopupView", self)
end

function AllianceLegendBuyChanceView:onCancelBtnClick()
	PopupViewController:call("removePopupView", self)
end


function AllianceLegendBuyChanceView:onTouchBegan(x, y)
	return true
end

function AllianceLegendBuyChanceView:onTouchEnded( x,y )
	if (not isTouchInside(self.ui.m_bg, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end

function AllianceLegendBuyChanceView:onEnter()
    registerScriptObserver(self, self.getDataBack, "Player_Search_Result")
end


function AllianceLegendBuyChanceView:onExit()
    unregisterScriptObserver(self, "Player_Search_Result")
end
return AllianceLegendBuyChanceView
