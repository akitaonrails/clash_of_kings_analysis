local ShuaHaoPingView = class("ShuaHaoPingView", 
    function()
        return PopupBaseView:create()            
    end
)

function ShuaHaoPingView:create()
	MyPrint("ShuaHaoPingView:create")
    local view = ShuaHaoPingView.new()
    Drequire("game.ShuaHaoPing.ShuaHaoPingView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function ShuaHaoPingView:initView(  )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	CCLoadSprite:call("loadDynamicResourceByName", "FourthAnniversary_face")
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
	self.touchLayer:setSwallowsTouches(true)
end

function ShuaHaoPingView:onChaPingBtnClick(  )
	self:call("closeSelf")
	if CCCommonUtilsForLua:isFunOpenByKey("game_evaluation_box") then
		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("showComplaintView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	else
		local view = Drequire("game.ShuaHaoPing.ChaPingView"):create()
		PopupViewController:addPopupView(view)
	end
	
end

function ShuaHaoPingView:onHaoPingBtnClick(  )
	self:call("closeSelf")
	local cmd = Drequire("game.ShuaHaoPing.ShuaHaoPingCmd").create("", 0)
	cmd:send()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("jumpAppStoreToComment"), "name")
    LuaController:call("openPopViewInLua", dict)
	
end

function ShuaHaoPingView:onClickCloseBtn(  )
	self:call("closeSelf")
	local cmd = Drequire("game.ShuaHaoPing.ShuaHaoPingCmd").create("", 2)
	cmd:send()
end

function ShuaHaoPingView:onEnter()
	CCCommonUtilsForLua:call("setHardExitEnabled" , false)
end

function ShuaHaoPingView:onExit(  )
	CCCommonUtilsForLua:call("setHardExitEnabled" , true)
end

function ShuaHaoPingView:onTouchBegan( x,y )
	return true
end
function ShuaHaoPingView:onTouchMoved( x,y )
	
end

function ShuaHaoPingView:onTouchEnded( x,y )

end

return ShuaHaoPingView