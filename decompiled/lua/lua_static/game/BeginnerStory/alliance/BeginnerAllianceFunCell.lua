

local BeginnerAllianceFunCell = class("BeginnerAllianceFunCell", cc.Layer)

function BeginnerAllianceFunCell:create()
	local cell = BeginnerAllianceFunCell.new()
	Drequire("game.BeginnerStory.alliance.BeginnerAllianceFunCell_ui"):create(cell)
	cell:initView()
	return cell
end

function BeginnerAllianceFunCell:initView()
    local function touchHandle( eventType, x, y )
		MyPrint("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then

		else
			self:onTouchEnded(x, y)
		end
	end
	
	self.ui.touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.touchLayer:setTouchEnabled(true)
	self.ui.touchLayer:setSwallowsTouches(false)

	LuaScriptGuideController:getInstance():addUI("NewGuide_Alliance_INF_1", self.ui.touchLayer);
end

function BeginnerAllianceFunCell:refreshCell(info, idx)

    self.ui.m_nameTxt:setString(getLang(info.name))
    self.ui.m_iconNode:removeAllChildren()

    local iconSpr = CCLoadSprite:createSprite(string.format("%s.png", info.icon))
    self.ui.m_iconNode:addChild(iconSpr)

end

function BeginnerAllianceFunCell:onTouchBegan(x, y)
	self.m_touchPos = ccp(x, y)
	if (self.ui.touchLayer and isTouchInside(self.ui.touchLayer, x, y)) then
		return true
	end

	return false
end

function BeginnerAllianceFunCell:onTouchEnded(x, y)
	local inside1 = isTouchInside(self.ui.touchLayer, x, y)
	local move = math.abs(self.m_touchPos.y - y)
	if (self.ui.touchLayer and inside1 and (move < 30) ) then
        
		local closeDatas = BeginnerStoryMgr:getDataConfigByType("Alliance_Shop_Close")
		for k,closeData in pairs(closeDatas) do 
			local value = tonumber(LuaScriptGuideController:getInstance().sys.dataPoolMgr:getData(closeData.Para1))
        	if tonumber(closeData.Num1_Min) <= value and value <= tonumber(closeData.Num1_Max) then 
				CCCommonUtilsForLua:call("flyHint", "", "", getLang(closeData.dialog) )
            	return
        	end
		end

        local BeginnerAllianceStoreMainView = Drequire("game.BeginnerStory.alliance.BeginnerAllianceStoreMainView"):create()
		PopupViewController:addPopupInView(BeginnerAllianceStoreMainView)

	end
end

return BeginnerAllianceFunCell
