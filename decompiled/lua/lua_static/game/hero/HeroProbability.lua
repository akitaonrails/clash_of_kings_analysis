HeroProbability = class("HeroProbability", function()
        return PopupBaseView:create()
    end
)
HeroProbability.__index = HeroProbability

-- package.loaded["game.hero.HeroManager"] = nil
------------------------------------------ HeroProbability Start --------------------------------------------

function HeroProbability:create(type)
	local view = HeroProbability.new()
	if view:initView(type) == false then
		return nil
	end
  	return view
end

function HeroProbability:initView(type)
	if self:init(true, 0) == false then
		MyPrint("HeroProbability init error")
    	return false
	end
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/HeroProbability.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("HeroProbability loadccb error")
		return false
	end

 	self:setContentSize(cc.Director:getInstance():getIFWinSize())
    self:setIsHDPanel(true)
	self:addChild(nodeccb)
	if  CCCommonUtilsForLua:isIosAndroidPad() then 
        self:setScale(2.4)
    end
	local propid = "89680"
	if type == 2 then
		propid = "89681"
	end
	local tittle = CCCommonUtilsForLua:getPropByIdGroup("general_draw_rate",propid, "tittle")
	local rate_show = CCCommonUtilsForLua:getPropByIdGroup("general_draw_rate",propid, "rate_show")
	MyPrint("rate_show",rate_show)
	local list = string.split(rate_show, "|")

	self.m_nameLabel:setString(getLang(tittle))
	local dh = -50
	local h = 137
	for k = 1,6 do  
		local rate = self:getRate(k,list)
		self["m_rate" ..tostring( k ) ]:setString(rate.."%")
		self["m_name" ..tostring( k ) ]:setString(self:getName(k,list))
		if tonumber(rate) == 0 then 
			self["m_Node" ..tostring( k ) ]:setVisible(false)
		else
			self["m_Node" ..tostring( k ) ]:setPositionY(h)
			h = h + dh
		end
	end
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self.m_clickCancel = true
			local scale_factor = 0.6
			self.ui.m_rewardSp:setScale(scale_factor)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
    return true
end

function HeroProbability:getRate(index,list)
	dump(list,"HeroProbability list")
	local tmp = list[index]
	dump(tmp,"HeroProbability tmp")
	if tmp == nil or tmp == "" then 
		return ""
	end
	local value = string.split(tmp,";")
	dump(value,"HeroProbability value")
	if #value <2 then
		return ""
	end
	return value[2]
end

function HeroProbability:getName(index ,list )
		local tmp = list[index]
	if tmp == nil or tmp == "" then 
		return ""
	end
	local value = string.split(tmp,";")
	if #value <2 then
		return ""
	end
	local str = getLang(value[1])
	return str
end

function HeroProbability:onTouchBegan(x, y)
	PopupViewController:call("removeLastPopupView")
	return true
end

function HeroProbability:onTouchMoved(x, y)
end

function HeroProbability:onTouchEnded(x, y)
	if touchInside(self.m_clickArea, x, y) == false then
		MyPrint("HeroProbability:onTouchEnded touchInside m_clickArea")
		self:call("closeSelf")
	end
end


return HeroProbability







