-- 龙魂赐福 详情展示


local BPDragonAchievementView = class("BPDragonAchievementView",
	function()
		return PopupBaseView:create()
	end
)

function BPDragonAchievementView:create(data)
	local view = BPDragonAchievementView.new()
	Drequire("game.activity.BP2021.view.BPDragonAchievementView_ui"):create(view, 1)
	if view:initView(data) then
		return view
	end
	return nil
end

function BPDragonAchievementView:initView(data)
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

    local cloneData = {}
    for k, v in pairs(data.tasks) do
        if v.taskConfig.groupId == '3' then
            table.insert(cloneData, v)
        end
    end
	local function sort(m1, m2)
		return m1.taskId < m2.taskId
	end
	table.sort(cloneData, sort)
   
	self.ui:setTableViewDataSource("m_listTableView", cloneData)

	return true
end

function BPDragonAchievementView:onEnter( )

end

function BPDragonAchievementView:onExit( )
	
end

function BPDragonAchievementView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function BPDragonAchievementView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function BPDragonAchievementView:onClickBtnClose()
	self:call("closeSelf")
end

return BPDragonAchievementView