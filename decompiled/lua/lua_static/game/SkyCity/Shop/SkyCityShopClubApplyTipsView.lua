
local SkyCityShopClubApplyTipsView = class("SkyCityShopClubApplyTipsView", 
function() 
    return PopupBaseView:create()
end
)

function SkyCityShopClubApplyTipsView:create(succData, failData, punishDay)
    local view = SkyCityShopClubApplyTipsView.new()
    Drequire("game.SkyCity.Shop.SkyCityShopClubApplyTipsView_ui"):create(view, 0)
	if view:initView(succData, failData, punishDay) == false then
		return nil
	end
  	return view
end

function SkyCityShopClubApplyTipsView:initView(succData, failData, punishDay)
    local str = ""
    if #succData ~= 0 then 
        local sstr = ""
        for i, v in ipairs(succData) do
            sstr = sstr .. getLang(v.name)
            if i ~= #succData then 
                sstr = sstr .. ","
            end
        end
        str = getLang("672550", sstr)
        str = str .. "\n"
    end
    self.ui.m_lbSuccess:setString(str)
    local y = self.ui.m_lbSuccess:getPositionY()
    local height = self.ui.m_lbSuccess:getContentSize().height
    self.ui.m_lbHint:setPositionY(y - height - 15)
    self.ui.m_lbHint:setString(getLang("52691806", punishDay) )

    local str2 = ""
    if #failData ~= 0 then 
        local sstr = ""
        for i, v in ipairs(failData) do
            sstr = sstr .. getLang(v.name)
            if i ~= #failData then 
                sstr = sstr .. ","
            end
        end
        str2 = str2 .. getLang("672551", sstr) 
    end
    self.ui.m_lbFail:setString(str2)
    if str ~= "" then
        y = self.ui.m_lbHint:getPositionY()
        height = self.ui.m_lbHint:getContentSize().height
        self.ui.m_lbFail:setPositionY(y - height - 15)
    else
        self.ui.m_lbHint:setString("")
    end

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

function SkyCityShopClubApplyTipsView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function SkyCityShopClubApplyTipsView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end

	if ( (isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:call("closeSelf")
	end
end

return SkyCityShopClubApplyTipsView