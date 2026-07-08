-- 贤者赐福成就展示
local SagaBlessAchievementView = class("SagaBlessAchievementView",
	function()
		return PopupBaseView:create()
	end
)

function SagaBlessAchievementView:create(data)
	local view = SagaBlessAchievementView.new()
	Drequire("game.civilization.Blessing.AncestorsBlessingAchievementView_ui"):create(view, 1)
	if view:initView(data) then
		return view
	end
	return nil
end

function SagaBlessAchievementView:initView(data)
	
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

	local cloneData = clone(data)
	local function sort(m1, m2)
		local complete1 = atoi(m1.value) >= atoi(m1.needTimes)
		local complete2 = atoi(m2.value) >= atoi(m2.needTimes)

		if complete1 ~= complete2 then
			return complete2 and true or false
		else
			local order1 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "saga_tower_science_mission", tostring(m1.missionId), "order"))
			local order2 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "saga_tower_science_mission", tostring(m2.missionId), "order"))
			if order1 == order2 then 
				return tonumber(m1.missionId) < tonumber(m2.missionId)
			else
				return order1 < order2
			end
		end
	end
	table.sort(cloneData, sort)

	self.ui:setTableViewDataSource("m_listTableView", cloneData)

	return true
end

function SagaBlessAchievementView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listTableView", "game.HighTech.SagaBless.SagaBlessAchievementCell", 1, 0, "AncestorsBlessingAchievementCell")
end

function SagaBlessAchievementView:onEnter( )

end

function SagaBlessAchievementView:onExit( )
	
end

function SagaBlessAchievementView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function SagaBlessAchievementView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function SagaBlessAchievementView:onClickBtnClose()
	self:call("closeSelf")
end

return SagaBlessAchievementView