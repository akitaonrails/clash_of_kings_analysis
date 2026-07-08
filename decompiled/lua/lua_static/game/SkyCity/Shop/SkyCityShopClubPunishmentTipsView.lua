
local SkyCityShopClubPunishmentTipsView = class("SkyCityShopClubPunishmentTipsView", 
function() 
    return PopupBaseView:create()
end
)

function SkyCityShopClubPunishmentTipsView:create(data)
    local view = SkyCityShopClubPunishmentTipsView.new()
    Drequire("game.SkyCity.Shop.SkyCityShopClubApplyTipsView_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

function SkyCityShopClubPunishmentTipsView:initView(data)
    self.m_endTime = tonumber(data.punishTime)/1000
    self.leftTime = self.m_endTime - getTimeStamp()
    self.ui.m_lbSuccess:setString(getLang("52691807"))
    self.ui.m_lbHint:setString( getLang("52691808", CC_SECTOA(self.leftTime)) )
    local y = self.ui.m_lbSuccess:getPositionY()
    local height = self.ui.m_lbSuccess:getContentSize().height
    self.ui.m_lbHint:setPositionY(y - height - 50)

    local function touchHandle (eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_touchLayer:setTouchEnabled(true)
	self.ui.m_touchLayer:setSwallowsTouches(false)
    return true
end

function SkyCityShopClubPunishmentTipsView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function SkyCityShopClubPunishmentTipsView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end

	if ( (isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:call("closeSelf")
	end
end

function SkyCityShopClubPunishmentTipsView:startUpdateLeftTime()
    if not self.m_endTime then
        return
    end
    self.leftTime = self.m_endTime - getTimeStamp()
    if self.leftTime == nil or self.leftTime <= 0 then return end
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.updateLeftTime)
    self.ui.m_lbHint:setString( getLang("52691808", CC_SECTOA(self.leftTime)) )
end

function SkyCityShopClubPunishmentTipsView:updateLeftTime()
    if self.leftTime ~= nil and self.leftTime <= 0 and self.entry ~= nil then 
        unscheduleLuaScriptFunc(self.entry)
    end
	if self.ui == nil then 
		if self.entry then
			unscheduleLuaScriptFunc(self.entry)
			self.entry = nil
		end
		return
	end
    self.ui.m_lbHint:setString( getLang("52691808", CC_SECTOA(self.leftTime)) )
    self.leftTime = self.leftTime - 1
end

function SkyCityShopClubPunishmentTipsView:onEnter( )
	self:startUpdateLeftTime()
end
function SkyCityShopClubPunishmentTipsView:onExit( )
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

return SkyCityShopClubPunishmentTipsView