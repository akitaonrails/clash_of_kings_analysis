local MagicIndexView = class("MagicIndexView", 
    function()
        return PopupBaseView:create()            
    end
)

function MagicIndexView:create()
	MyPrint("MagicIndexView:create")
    local view = MagicIndexView.new()
    Drequire("game.magic.index.MagicIndexView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function MagicIndexView:initView(  )
	CCLoadSprite:call("loadDynamicResourceByName", "magic_face")
	MyPrint("MagicIndexView:initView")
	self.m_touchedCellIdx = 0
	self.m_touchedCellHeight = math.max(120, 25+(25*self:getPropCountByIndex(0)))
	-- self.m_touchedCellIdx = -1
	-- self.m_touchedCellHeight = 250
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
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
	self:refreshView()
end

function MagicIndexView:refreshView()
	for k,v in pairs(MagicManager.m_atlasXmlTbl) do
		v.touchedIndex = self.m_touchedCellIdx
	end
	self.ui:setTableViewDataSource("m_atlasList", MagicManager.m_atlasXmlTbl)
	self.ui:setTableViewDataSource("m_allPropList", MagicManager.m_atlasPropTbl)

end

function MagicIndexView:cellSizeForTable(tab, idx)
	if tab == self.ui.m_atlasList then 
		if idx == self.m_touchedCellIdx then
			local height = math.max(370, 295+(25 * self:getPropCountByIndex(idx)))
			return 640,height
		else
		    return 640,250
		end
	else
		return 600,25
	end 
end

function MagicIndexView:getPropCountByIndex(idx)
	local starStr = MagicManager.m_atlasXmlTbl[idx+1].star
	local starVec = string.split(starStr, "|")
	return #starVec
end

function MagicIndexView:getCellTouchedBack( dict )
	local tbl = dictToLuaTable(dict)
	if tbl.touchedCellIndex then
		local oldTouchedCellIdx = self.m_touchedCellIdx
		self.m_touchedCellIdx = tonumber(tbl.touchedCellIndex)
		local oldTouchedCellHeight = self.m_touchedCellHeight

		local propCount = tonumber(tbl.propCount)
		self.m_touchedCellHeight = math.max(120, 45+(25*propCount))
		for k,v in pairs(MagicManager.m_atlasXmlTbl) do
			v.touchedIndex = self.m_touchedCellIdx
		end
		local offset = self.ui.m_atlasList:getContentOffset()
		if oldTouchedCellIdx == -1 then
		    if self.m_touchedCellIdx ~= -1 then
		        offset.y = offset.y - oldTouchedCellHeight
		    else
		        offset.y = offset.y + self.m_touchedCellHeight
		    end
		else
			if self.m_touchedCellIdx == -1 then
		        offset.y = offset.y + self.m_touchedCellHeight
		    else
		    	offset.y = offset.y + self.m_touchedCellHeight - oldTouchedCellHeight
		    end
		end

		self.ui:setTableViewDataSource("m_atlasList", MagicManager.m_atlasXmlTbl)
		self.ui.m_atlasList:setContentOffset(offset)
	end
end

function MagicIndexView:onEnter()
	self:setTitleName(getLang("176477"))
	self:call("showCloseBtn", true)
	registerScriptObserver(self, self.getCellTouchedBack, "MagicIndex_Cell_Touched")

end

function MagicIndexView:onExit(  )
	self:call("showCloseBtn", false)
	unregisterScriptObserver(self, "MagicIndex_Cell_Touched")
end

function MagicIndexView:onTouchBegan( x,y )
	return true
end
function MagicIndexView:onTouchMoved( x,y )
	
end

function MagicIndexView:onTouchEnded( x,y )

end

return MagicIndexView