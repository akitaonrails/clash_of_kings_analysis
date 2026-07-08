local EquipSolderPopupView = class("EquipSolderPopupView", function()
	return PopupBaseView:create()
end)

function EquipSolderPopupView:create(heroId)
	local view = EquipSolderPopupView.new()
	Drequire("game.hero.NewUI_v2.EquipSolderPopupView_ui"):create(view)
	if view:initView(heroId) then
		return view
	end
end

function EquipSolderPopupView:initView(heroId)
	self.ui.m_titleLabel:setString(getLang("190001"))
	self.ui.m_desLabel:setString(getLang("190002"))
	-- cclog("EquipSolderPopupView:initView %s,%s",heroId,debug.traceback())

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	self.strLimitLv = 999	--当前穿着装备最低强化等级
	local haveCount = 0	--当前穿着装备数量
	self.resonanceSuitId = 0	--生效共鸣效果的套装Id
	self.setSize = false
	local sameColor = true --同品质
	self.preColor = nil
	local suitMap = {}
	for i = 0, 5 do
		local equipUuid = EquipmentController:call("FindOnEquipBySite", i, heroId)
		if equipUuid ~= "" then
			local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", equipUuid)
			if equipInfo and equipInfo:call("isSuitEquip")then
				local suitId = equipInfo:call("getSuitId")
				suitMap[suitId] = suitMap[suitId] or 0
				suitMap[suitId] = suitMap[suitId] + 1
			end
			if equipInfo then
				local strLv = equipInfo:call("getStrengthLevel") or 0
				if self.strLimitLv > strLv then
					self.strLimitLv = strLv
				end
				local color = equipInfo:call("getColor")
				if not self.preColor then
					self.preColor = color
				else
					sameColor = (sameColor and (self.preColor == color))
				end
				haveCount = haveCount + 1
			end
		else
			self.strLimitLv = 0
		end
	end

	self.m_data = {}
	for k, v in pairs(suitMap) do
		if v >= 2 then
			table.insert(self.m_data, {suitId = k, equipNum = v,strLimitLv = self.strLimitLv, heroId = heroId,parent=self})
		end
		if v >= 4 then
			self.resonanceSuitId = k
		end
	end
	
	local sinfo = EquipmentController:call("getSuitInfoById", self.resonanceSuitId)
	if haveCount >= 6 and sameColor and sinfo and sinfo:call("getBeResonance")  then
		self.setSize = true
	end
	self.ui:setTableViewDataSource("m_listTableView", self.m_data)
	return true
end

function EquipSolderPopupView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y)then
		self.m_touchPoint = ccp(x, y)
		return true
	else
		return false
	end
end

function EquipSolderPopupView:onTouchEnded(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) and ccpDistance(ccp(x, y), self.m_touchPoint) < 20 then
		self:call("closeSelf")
	end
end

function EquipSolderPopupView:onCloseButtonClick()
	self:call("closeSelf")
end

function EquipSolderPopupView:cellSizeForTable(tab, idx)
	local _wid = 540
	local _hei = 240
	if not self.setSize then
		return _wid,_hei
	end
	local cell_data = self.m_data[idx+1]
	local suitId = cell_data.suitId	
	if suitId == self.resonanceSuitId then
		_hei = 480	
	end
	return _wid,_hei
end

return EquipSolderPopupView