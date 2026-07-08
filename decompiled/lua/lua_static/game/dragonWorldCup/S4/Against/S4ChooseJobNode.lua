--禁选职业区域Node
local S4ChooseJobNode = class("S4ChooseJobNode", cc.Node)

function S4ChooseJobNode:create(param)
    local node = S4ChooseJobNode.new()
    if node:initView(param) then
		return node
	else
		return nil
	end 
end

function S4ChooseJobNode:initView(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.showData = param.data
    self.contentLayer = cc.Layer:create()
    self:addChild(self.contentLayer) 
    self.contentLayer:setContentSize(param.size)
    self.contentLayer:setPosition(cc.p(-param.size.width/2, -param.size.height))
    self._bg = CCLoadSprite:call("createScale9Sprite", "BG_danse01.png")
    self._bg:setContentSize(cc.size(param.size.width, param.size.height-5))
    self._bg:setPosition(cc.p(param.size.width/2, param.size.height/2))
    self.contentLayer:addChild(self._bg)

    local list_size = cc.size(param.size.width, param.size.height)
    self.m_tabView = cc.TableView:create(list_size)
    self.m_tabView:setTag(1234)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(function(table, cell) self:tableCellTouched(table, cell)           end, cc.TABLECELL_TOUCHED)
    self.m_tabView:registerScriptHandler(function(table, idx)  return self:cellSizeForTable(table, idx)     end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(function(table)       return self:numberOfCellsInTableView(table)  end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(function(table, idx)  return self:tableCellAtIndex(table, idx)     end, cc.TABLECELL_SIZE_AT_INDEX)
    self.contentLayer:addChild(self.m_tabView, 1)

    local touchLayer = cc.Layer:create()
	self.contentLayer:addChild(touchLayer)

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

    self.m_tabView:reloadData()
    self.offset = self.m_tabView:getContentOffset()
    return true
end

function S4ChooseJobNode:refreshView(param)
    self.showData = param.data
    self.m_tabView:reloadData()
    self.offset = self.m_tabView:getContentOffset()
end

-- TableView
function S4ChooseJobNode:cellSizeForTable(table, idx)
    return 200, 35
end

function S4ChooseJobNode:tableCellAtIndex(table, idx)
    if idx >= #self.showData then
        return nil
    end
    
    local cell = table:dequeueCell()
    if idx < #self.showData then
        local data = self.showData[idx+1]

        if cell then
            cell:setData(data, idx)
            cell:setTag(idx)
        else
            cell = Drequire("game.dragonWorldCup.S4.Against.S4ChooseJobCell"):create(data, idx)
            cell:setTag(idx)
        end
    end
    return cell
end

function S4ChooseJobNode:tableCellTouched(table, cell)
    if cell ~= nil then
        cell:cellTouchEnded()
    end
end

function S4ChooseJobNode:numberOfCellsInTableView(table)
    return #self.showData
end

function S4ChooseJobNode:onTouchBegan(x, y)
	if not isTouchInside(self._bg, x, y) and self:getParent() and self:getParent():isVisible() then
		self.m_tp = ccp(x, y)
		return true
	end

	return false
end

function S4ChooseJobNode:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
    postNotification("MsgHideChooseJobNode")
end

function S4ChooseJobNode:reloadView(dict)
    local tbl = dictToLuaTable(dict)
    local idx = atoi(tbl.idx)
    for k=1, #self.showData do
        self.showData[k].isChoose = (k==idx)
    end

    if self.m_tabView and self.offset then
        self.offset = self.m_tabView:getContentOffset()
    end
    self.m_tabView:reloadData()
    if self.offset then
        self.m_tabView:setContentOffset(self.offset)
    else
        self.offset = self.m_tabView:getContentOffset()
    end
end

function S4ChooseJobNode:onEnter()
    registerScriptObserver(self, self.reloadView, "MsgChooseJobCell")
end

function S4ChooseJobNode:onExit()
    unregisterScriptObserver(self, "MsgChooseJobCell")
end


return S4ChooseJobNode