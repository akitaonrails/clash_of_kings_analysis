local AllianceBossRewardView = class("AllianceBossRewardView", 
    function()
        return PopupBaseView:create()            
    end
)

function AllianceBossRewardView:create(info)
	MyPrint("AllianceBossRewardView:create")
    local view = AllianceBossRewardView.new()
    Drequire("game.allianceBoss.AllianceBossRewardView_ui"):create(view, 0)
	if view:initView(info) == false then
		return nil
	end
  	return view
end

function AllianceBossRewardView:initView( info )
	self.m_info = info
	
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	CCLoadSprite:call("loadDynamicResourceByName", "ChristmasDay_face")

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
	if self.m_info == nil then
		return
	end
	self:setData(1)
end

function AllianceBossRewardView:setData( type )
	local tbl = {}
	if type == 1 then 
		self.ui.m_atkBtn:setEnabled(false)
		self.ui.m_killBtn:setEnabled(true)
		self.ui:setTableViewDataSource("m_listView", self.m_info[1])
	elseif type == 2 then 
		self.ui.m_atkBtn:setEnabled(true)
		self.ui.m_killBtn:setEnabled(false)
		self.ui:setTableViewDataSource("m_listView", self.m_info[2])
	end
end

function AllianceBossRewardView:onAtkBtnClick(  )
	self:setData(1)
end

function AllianceBossRewardView:onKillBtnClick(  )
	self:setData(2)
end

function AllianceBossRewardView:onCloseBtnClick(  )
	self:call("closeSelf")
end

function AllianceBossRewardView:onEnter()
end

function AllianceBossRewardView:onExit(  )
end

function AllianceBossRewardView:onTouchBegan( x,y )

	return true
end
function AllianceBossRewardView:onTouchMoved( x,y )
	
end

function AllianceBossRewardView:onTouchEnded( x,y )

end

return AllianceBossRewardView