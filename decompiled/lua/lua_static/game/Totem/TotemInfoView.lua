local TotemInfoView = class("TotemInfoView", function (  )
	return PopupBaseView:call("create")
end)

function TotemInfoView:ctor( index )
	-- body
end

function TotemInfoView.create( index )
	-- body
end

function TotemInfoView:initSelf( )
	-- body

	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		self:setContentSize(cc.size(1536, 2048))
	else
		self:setContentSize(cc.size(640, 852))
	end

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "TotemView"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        MyPrint("nil == node")
        return false
    end

    local tlayer = cc.Layer:create()
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return true
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:addChild(tlayer)
	tlayer:setTouchEnabled(true)
	tlayer:setSwallowsTouches(true)
	tlayer:registerScriptTouchHandler(touchHandle)

	self:addChild(node)

	return true
end

-- function TotemInfoView:onTouchBegan( ... )
-- 	-- body
-- end