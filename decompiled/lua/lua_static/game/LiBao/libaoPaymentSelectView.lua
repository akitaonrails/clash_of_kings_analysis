
local libaoPaymentSelectView = class("libaoPaymentSelectView", function( )
	return PopupBaseView:create()
end)

function libaoPaymentSelectView:create(callBack)

	
    local view = libaoPaymentSelectView.new()
    Drequire("game.LiBao.libaoPaymentSelectView_ui"):create(view, 0)
	if view:initView(callBack) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function libaoPaymentSelectView:ctor()
  
 
end


--miniMap
function libaoPaymentSelectView:initView(callBack)
     self:call("setModelLayerOpacity", 0)
	 self.callBack = callBack
     
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end

  

    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    return true
end

function libaoPaymentSelectView:onButtonNew()
     LiBaoController.getInstance().isNewPayment = true
     if self.callBack then 
        self.callBack()
     end
     self:call("closeSelf")
end 

function libaoPaymentSelectView:onButtonOld()
     LiBaoController.getInstance().isNewPayment = false
      if self.callBack then 
        self.callBack()
     end
     self:call("closeSelf")
end 


function libaoPaymentSelectView:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function libaoPaymentSelectView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	 self:call("closeSelf")
end

return libaoPaymentSelectView