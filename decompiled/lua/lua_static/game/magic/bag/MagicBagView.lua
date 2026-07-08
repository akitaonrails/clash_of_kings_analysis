local MagicBagView = class("MagicBagView", 
    function()
        return PopupBaseView:create()            
    end
)

function MagicBagView:create()
    local view = MagicBagView.new()
    Drequire("game.magic.bag.MagicBagView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function MagicBagView:initView(  )
	self.m_touchedCellIndex = -1
	self.m_touchedItemIndex = -1
    self.m_curList = {}
    self.m_data = {}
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
end

function MagicBagView:refreshView()
	self.m_curList = {}
	self.m_data = {}
    local dataList = ToolController:call("getInstance"):getProperty("m_allTools")
    table.sort(dataList,function ( a,b )
    	return tonumber(a) < tonumber(b)
    end)
    for i=1, #dataList do
        local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(dataList[i]))
        if tinfo then
	        if tinfo:call("getCNT") > 0 and tinfo:getProperty("type") == 65 then
	        	self.m_curList[#self.m_curList+1] = dataList[i]
	        end
	    end
    end
    local str = ""
    for i=1, #self.m_curList do
    	local listObj = {}
    	if (i%4==1 or i%4==2 or i%4==3) and i~=#self.m_curList then 
    		str = str .. self.m_curList[i] .. "|"
    	else
    		str = str .. self.m_curList[i]
    		listObj.itemIdStr = str
    		listObj.touchedCellIndex = self.m_touchedCellIndex
    		listObj.touchedItemIndex = self.m_touchedItemIndex
    		self.m_data[#self.m_data+1] = listObj
    		str = ""
    	end
    end    

    self.ui:setTableViewDataSource("m_itemList", self.m_data)
end

function MagicBagView:cellSizeForTable(tab, idx)
	if idx == self.m_touchedCellIndex then
		return 640,350
	else
	    return 640,120
	end
end

function MagicBagView:getCellTouchedBack( dict )
	local tbl = dictToLuaTable(dict)
	if tbl.touchedCellIndex then
		local oldTouchedCellIndex = self.m_touchedCellIndex
		local oldTouchedItemIndex = self.m_touchedItemIndex
		if oldTouchedItemIndex == tonumber(tbl.touchedItemIndex) and oldTouchedCellIndex == tonumber(tbl.touchedCellIndex) then 
			self.m_touchedCellIndex = -1
			self.m_touchedItemIndex = -1 
		else
			self.m_touchedCellIndex = tonumber(tbl.touchedCellIndex)
			self.m_touchedItemIndex = tonumber(tbl.touchedItemIndex)
		end
		for k,v in pairs(self.m_data) do
			v.touchedCellIndex = self.m_touchedCellIndex
			v.touchedItemIndex = self.m_touchedItemIndex
		end
		local offset = self.ui.m_itemList:getContentOffset()
		if oldTouchedCellIndex == -1 then
		    if self.m_touchedCellIndex ~= -1 then
		        offset.y = offset.y - 230
		    else
		        offset.y = offset.y + 230
		    end
		else
			if self.m_touchedCellIndex == -1 then
		        offset.y = offset.y + 230
		    end
		end

		self.ui:setTableViewDataSource("m_itemList", self.m_data)
		self.ui.m_itemList:setContentOffset(offset)
	end
end

function MagicBagView:onEnter()
	self:setTitleName(getLang("176519"))
	self:call("showCloseBtn", true)
	registerScriptObserver(self, self.getCellTouchedBack, "MagicBag_Cell_Touched")
	registerScriptObserver(self, self.refreshView, "MagicBag_View_Refresh")
	--刷新数量
	self:refreshView()
end

function MagicBagView:onExit(  )
	self:call("showCloseBtn", false)
	unregisterScriptObserver(self, "MagicBag_Cell_Touched")
	unregisterScriptObserver(self, "MagicBag_View_Refresh")
end

function MagicBagView:onTouchBegan( x,y )
	return true
end
function MagicBagView:onTouchMoved( x,y )
	
end

function MagicBagView:onTouchEnded( x,y )

end

function MagicBagView:getGuideNode(key)
    if key == "Magic_Bag_first" then -- 第一个道具
        return self.ui.m_guideNode1
    elseif key == "Magic_Bag_use" then -- 使用
        return self.ui.m_guideNode2    
    end
end

return MagicBagView