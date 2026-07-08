

local AbyssWarArmysView = class("AbyssWarArmysView",cc.Layer)


local AbyssWarArmsCell = class("AbyssWarArmsCell",cc.Layer)
---------------------AbyssWarArmysView-----------------------

function AbyssWarArmysView:create(params)
	  
    local view = AbyssWarArmysView:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarArmysView.ccbi",0,nil,true,nil)
	if view:initView(params) then
		return  view
	end 
	
	return nil 
end  

function AbyssWarArmysView:loadResource()

	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_body")
	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_head")
end

function AbyssWarArmysView:initView(params)
    self:loadResource()
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	self.arms = params
	self:initArmsTable()
	return true 
end 

function AbyssWarArmysView:onTouchBegan( x, y )
	-- if isTouchInside(self.ui.m_pNodeRoot, x, y) then
	-- 	return false
	-- end
	return true
end

function AbyssWarArmysView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_pNodeRoot, x, y) then
		return
	end
	self:removeFromParentAndCleanup()
end


function AbyssWarArmysView:initArmsTable()

    if not self.m_tableArms then 
        self.m_tableArms = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableArms:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableArms:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableArms:setDelegate()
        self.m_tableArms:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableArms:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableArms:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeList:addChild(self.m_tableArms)
    end 
	self.m_tableArms:reloadData()
end 


function AbyssWarArmysView:cellSizeForTable(tab, idx)

	return 100,120
end 

function AbyssWarArmysView:tableCellAtIndex(tab, idx)

	if idx >= #self.arms then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.arms[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = AbyssWarArmsCell:create() --默认为0
	end

	cell:refreshCell(itemData)

	return cell

end 

function AbyssWarArmysView:numberOfCellsInTableView()
    return #self.arms
end 



function AbyssWarArmsCell:create()
	  
    local view = AbyssWarArmsCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarArmsCell.ccbi",0,nil,true,nil)
	if view:initView() then
		return  view
	end 
	
	return nil 
end  

function AbyssWarArmsCell:initView()

	return true     
end 

function AbyssWarArmsCell:refreshCell(data)
    self.data = data
	self.m_soldierId = data.soldier 
	--local name = CCCommonUtilsForLua:call("getNameById", self.m_soldierId)
    local picName = ArmyController:call("getInstance"):call("getArmyIconById", self.m_soldierId)
    
    self.ui.m_picNode:removeAllChildren()
    
    self.m_iconPath = picName

    local star = ArmyController:call("getInstance"):call("getStarlvById", self.m_soldierId)
    local pic = SoldierIconCell:call("create", picName, 110, self.m_soldierId, true, star)

    self.ui.m_picNode:addChild(pic)
    pic:setPositionY(-10)

    self.ui.m_levelNode:removeAllChildren()
    local num1 = CCCommonUtilsForLua:getPropByIdGroup("arms", self.m_soldierId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))
    self.ui.m_levelNode:addChild(pic1)
    
	self.ui.m_pLabelPer:setString(string.format("%.2f%%", self.data.weight * 100))   
	
end 
return AbyssWarArmysView