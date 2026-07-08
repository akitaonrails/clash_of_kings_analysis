local LongjingInitateView = class("LongjingInitateView", 
    function()
        return PopupBaseView:create()            
    end
)

function LongjingInitateView:create()
	MyPrint("LongjingInitateView:create")
    local view = LongjingInitateView.new()
    Drequire("game.longjing.LongjingInitateView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function LongjingInitateView:initView(  )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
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
	self:refreshView()
end

function LongjingInitateView:refreshView()
	

end



function LongjingInitateView:onEnter()

end

function LongjingInitateView:onExit(  )

end

function LongjingInitateView:onTouchBegan( x,y )
	return true
end
function LongjingInitateView:onTouchMoved( x,y )
	
end

function LongjingInitateView:onTouchEnded( x,y )

end

return LongjingInitateView