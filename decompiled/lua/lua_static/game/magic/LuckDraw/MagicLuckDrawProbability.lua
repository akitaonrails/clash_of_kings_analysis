MagicLuckDrawProbability = class("MagicLuckDrawProbability", function()
        return PopupBaseView:create()
    end
)
MagicLuckDrawProbability.__index = MagicLuckDrawProbability

function MagicLuckDrawProbability:create(type)
	local view = MagicLuckDrawProbability.new()
	if view:initView(type) == false then
		return nil
	end
  	return view
end

function MagicLuckDrawProbability:initView(type)
	if self:init(true, 0) == false then
		MyPrint("MagicLuckDrawProbability init error")
    	return false
	end
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/MagicLuckDrawProbability.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("MagicLuckDrawProbability loadccb error")
		return false
	end

 	self:setContentSize(cc.Director:getInstance():getIFWinSize())
    self:setIsHDPanel(true)
	self:addChild(nodeccb)
	if  CCCommonUtilsForLua:isIosAndroidPad() then 
        self:setScale(2.4)
    end
	local propid = "184790"
	if type == 2 then
		propid = "184791"
	end
	local tittle = CCCommonUtilsForLua:getPropByIdGroup("magic_skill_rate",propid, "tittle")
	local rate_show = CCCommonUtilsForLua:getPropByIdGroup("magic_skill_rate",propid, "rate_show")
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

function MagicLuckDrawProbability:getRate(index,list)
	dump(list,"MagicLuckDrawProbability list")
	local tmp = list[index]
	dump(tmp,"MagicLuckDrawProbability tmp")
	if tmp == nil or tmp == "" then 
		return ""
	end
	local value = string.split(tmp,";")
	dump(value,"MagicLuckDrawProbability value")
	if #value <2 then
		return ""
	end
	return value[2]
end

function MagicLuckDrawProbability:getName(index ,list )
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

function MagicLuckDrawProbability:onTouchBegan(x, y)
	PopupViewController:call("removeLastPopupView")
	return true
end

function MagicLuckDrawProbability:onTouchMoved(x, y)
end

function MagicLuckDrawProbability:onTouchEnded(x, y)
	if touchInside(self.m_clickArea, x, y) == false then
		MyPrint("MagicLuckDrawProbability:onTouchEnded touchInside m_clickArea")
		self:call("closeSelf")
	end
end


return MagicLuckDrawProbability







