local FestivalActHelpView = class("FestivalActHelpView", function( )
	  return PopupBaseView:create()
end)

function FestivalActHelpView:ctor(data, ccb_ui)

    self.data = data
    self.controller = require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance()
	self.cdTime = {self.controller.kingHelpCD,self.controller.cd}
end

function FestivalActHelpView:create(data, ccb_ui)
	local view = FestivalActHelpView.new(data, ccb_ui)
	ccb_ui = ccb_ui or "game.FestivalActivities.FiveAnniversary.FestivalActHelpView_ui"
	Drequire(ccb_ui):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActHelpView:initNode( )
     registerTouchHandler(self)
	   self:refreshUI()
	
	return true
end
function FestivalActHelpView:refreshUI( ... )
	-- body
	 for i=1,2 do

		local endTime = i == 1 and self.controller.kingHelpCD   or self.controller.cd 
		 self["leftTime"..i] = endTime - getTimeStamp()
		--Dprint("time----",self.controller.kingHelpCD,self.controller.cd)
		if self["entry"..i] then
	      self:getScheduler():unscheduleScriptEntry( self["entry"..i])
	      self["entry"..i] = nil
	    end

		if  self["leftTime"..i] >0 then
			  
	          self.ui["m_btn"..i]:setEnabled(false)
			  self["entry"..i] = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			  self:onUpdateTime(dt,i)
		       end, 1, false))
	          self:onUpdateTime(0,i)
		end
	 	 
	 end 
end

function FestivalActHelpView:onUpdateTime(dt,type)	
	dt = math.floor(dt)
	--Dprint("onUpdateTime----",dt,type,self.controller.kingHelpCD ,self.controller.cd)
	
	if   self["leftTime"..type] > 0 then 
		 self["leftTime"..type] =  self["leftTime"..type] - dt
		 self.ui["m_lb"..type]:setString(CC_SECTOA( self["leftTime"..type]))
		 
	else
		  self["leftTime"..type] = 0         
		 self:getScheduler():unscheduleScriptEntry(self["entry"..type])
         self["entry"..type] = nil

          self.ui["m_lb"..type]:setString("")         
          self.ui["m_btn"..type]:setEnabled(true)

	end
end





function FestivalActHelpView:onClickBtn1( ... )
	-- body
	 self.controller:reqHelp(self.controller.activityId,1)
     self.ui.m_btn1:setEnabled(false)
end

function FestivalActHelpView:onClickBtn2( ... )
	-- body

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	  if not playerInfo:call("isInAlliance") then
	    CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
	    PopupViewController:call("removeAllPopupView")
	    LuaController:call("openJoinAllianceView")
	    return
	  end

	  self.ui.m_btn2:setEnabled(false)
     self.controller:reqHelp(self.controller.activityId,0)
end


function FestivalActHelpView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function FestivalActHelpView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActHelpView:onClickOKBtn( ... )
	      PopupViewController:call("removePopupView", self)
end 

function FestivalActHelpView:onEnter( )
	registerScriptObserver(self, self.refreshUI, "FestivalActHelpView_refresh")
   
end



function FestivalActHelpView:onExit( )

	unregisterScriptObserver(self, "FestivalActHelpView_refresh")
	 if self.entry1 then
      self:getScheduler():unscheduleScriptEntry(self.entry1)
      self.entry1 = nil
     end

     if self.entry2 then
      self:getScheduler():unscheduleScriptEntry(self.entry2)
      self.entry2 = nil
     end
     
     --  Dprint("FestivalActHelpView---",self.leftTime1,self.leftTime2)
     -- if self.leftTime1 then
     -- 	  self.controller.kingHelpCD =  self.leftTime1

     -- end

     -- if self.leftTime2 then
     -- 	   self.controller.cd =  self.leftTime2

     -- end
   
   

     
end




return FestivalActHelpView