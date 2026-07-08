local FestivalActRewardTip = class("FestivalActRewardTip", function( )
	  return PopupBaseView:create()
end)

function FestivalActRewardTip:ctor(data, ccb_ui)

    self.data = data   
end

function FestivalActRewardTip:create(data, ccb_ui)
	local view = FestivalActRewardTip.new(data, ccb_ui)
	ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActRewardTip_ui"
	Drequire(ccb_ui):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActRewardTip:initNode( )
    registerTouchHandler(self)	  
	if self.data and  self.data.title then
		self.ui.m_lbDesc:setString(self.data.title)
   
		local size = self.ui.m_lbDesc:getContentSize()
		local  richText = IFHyperlinkText:call("create", self.data.title, size, true)
		richText:setAnchorPoint(ccp(0.5, 0.5))
		self.ui.m_lbDesc:getParent():addChild(richText)
		richText:setPosition(self.ui.m_lbDesc:getPosition())

	end
	self:refreshUI()	
	return true
end

function FestivalActRewardTip:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function FestivalActRewardTip:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActRewardTip:onClickOKBtn( ... )
	PopupViewController:call("removePopupView", self)
end 
function FestivalActRewardTip:onButtonClose( ... )
	  PopupViewController:call("removePopupView", self)
end 
function FestivalActRewardTip:refreshUI()
	if not self.data then return end
	if not self.data.rewardId or  self.data.rewardId == "" then return end
	local rwdData = GlobalData:call("getCachedRewardData", self.data.rewardId)
    rwdData = arrayToLuaTable(rwdData)   
    if rwdData and #rwdData > 0 then
    	local rewardData = {}
	   for i=1,#rwdData do
	       local data = {}
	       data.itemId = rwdData[i].value.id
		   data.type =  rwdData[i].type 
		   data.num =   rwdData[i].value.num
		   data.quiz = 1
	       table.insert(rewardData,data)   

	   end
       self.ui:setTableViewDataSource("m_listTableView", rewardData)
    else
        GlobalData:call("checkAndRequestRewardData", self.data.rewardId)
    end   

end

function FestivalActRewardTip:onEnter( ... )
	-- body	
	registerScriptObserver(self, self.refreshUI, 'MSG_GET_REWARD_DETAIL_BACK')   
end
function FestivalActRewardTip:onExit( ... )
	-- body
	 registerScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
end


return FestivalActRewardTip