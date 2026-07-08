local FestivalActCakeWarGetCakeTip = class("FestivalActCakeWarGetCakeTip", function( )
	  return PopupBaseView:create()
end)

function FestivalActCakeWarGetCakeTip:ctor(data, ccb_ui)

    self.data = data
	
end

function FestivalActCakeWarGetCakeTip:create(data, ccb_ui)
	local view = FestivalActCakeWarGetCakeTip.new(data, ccb_ui)
	ccb_ui = ccb_ui or "game.FestivalActivities.FiveAnniversary.FestivalActCakeWarGetCakeTip_ui"
	Drequire(ccb_ui):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActCakeWarGetCakeTip:initNode( )

		---注册触摸事件

	  -- local function touchHandle( eventType, x, y )
   --      if eventType == "began" then                          
            
   --          return self:onTouchBegan(x, y)                  
                
          
   --      elseif eventType == "ended" then            
        
   --          return self:onTouchEnded(x, y)
           
   --      end
   --  end
   registerTouchHandler(self)
     CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("101274"))     
    
	self:refreshUI()
	return true
end

function FestivalActCakeWarGetCakeTip:refreshUI()
	  
	if self.data.num then
		self.ui.m_lbCount:setString("x"..self.data.num )
	end
	
end

function FestivalActCakeWarGetCakeTip:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function FestivalActCakeWarGetCakeTip:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActCakeWarGetCakeTip:onClickOKBtn( ... )
	      PopupViewController:call("removePopupView", self)
end 

function FestivalActCakeWarGetCakeTip:onEnter( )
   
end



function FestivalActCakeWarGetCakeTip:onExit( )
   
end




return FestivalActCakeWarGetCakeTip