local TreasureFamMonsterTipsView = class("TreasureFamMonsterTipsView", function() return PopupBaseView:call("create") end)
TreasureFamMonsterTipsView.__index = TreasureFamMonsterTipsView


function TreasureFamMonsterTipsView:create()
	local view = TreasureFamMonsterTipsView.new()
	Drequire("game.TreasureFam.TreasureFamMonsterTipsView_ui"):create(view)
	if view:initView() == false then
		return nil
	end
	return view
end

function TreasureFamMonsterTipsView:initView(  )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
	if eventType == "began" then
		return self:onTouchBegan(x, y) 
	else  
		return self:onTouchEnded(x, y)  
	end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	local des = getLang("4512053").."\n"
	local xmlData = CCCommonUtilsForLua:getGroupByKey("fam_diggings")
	dump(xmlData, "dsfsdfa")
	MyPrint("42432432", #xmlData)
	local minId = 0
	local maxId = 0
	for k,v in pairs(xmlData) do
		if minId == 0 then
			minId = tonumber(k)
		else 
			minId = math.min(minId, tonumber(k))
		end
		if maxId == 0 then
			maxId = tonumber(k)
		else
			maxId = math.max(maxId, tonumber(k))
		end
	end
	for i=minId, maxId do
		local kill_number = CCCommonUtilsForLua:getPropById(tostring(i), "kill_number")
		local fam_level = CCCommonUtilsForLua:getPropById(tostring(i), "fam_level")
		des = des .. getLang("4512052", kill_number, fam_level) .. "\n"
	end
	-- for k,v in pairs(xmlData) do
	-- 	des = des .. getLang("4512052", v.kill_number, v.fam_level) .. "\n"
	-- end
	self.ui.m_desLabel:setString(des)
end




function TreasureFamMonsterTipsView:onCloseButtonClick(  )
	self:call("closeSelf")
end

function TreasureFamMonsterTipsView:onTouchBegan( x,y )
	return true
end

function TreasureFamMonsterTipsView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x, y) then 
		self:call("closeSelf")
	end
end



function TreasureFamMonsterTipsView:onEnter(  )


end

function TreasureFamMonsterTipsView:onExit(  )

end

return TreasureFamMonsterTipsView
