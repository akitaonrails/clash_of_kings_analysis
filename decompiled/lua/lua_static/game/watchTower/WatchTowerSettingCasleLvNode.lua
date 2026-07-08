--警报设置选择城堡等级node
local WatchTowerSettingCasleLvNode = class("WatchTowerSettingCasleLvNode", cc.Node)

function WatchTowerSettingCasleLvNode:create(param, config)
    local node = WatchTowerSettingCasleLvNode.new()
    if node:initView(param, config) then
		return node
	else
		return nil
	end 
end

function WatchTowerSettingCasleLvNode:initView(param, config)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_lvArray = config
    self.contentLayer = cc.Layer:create()
    self:addChild(self.contentLayer) 

    self.contentLayer:setContentSize(param)
    self.contentLayer:setPosition(cc.p(-param.width/2, -param.height))
    self._bg = CCLoadSprite:call("createScale9Sprite", "BG_danse01.png")
    self._bg:setContentSize(CCSize(param.width, param.height + 15))
    self._bg:setPosition(cc.p(param.width/2, param.height/2))
    self.contentLayer:addChild(self._bg)

    local list_size = param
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

-- TableView
function WatchTowerSettingCasleLvNode:cellSizeForTable(table, idx)
    return 120, 32
end

function WatchTowerSettingCasleLvNode:tableCellAtIndex(table, idx)
    if idx >= #self.m_lvArray then
        return nil
    end
    
    local cell = table:dequeueCell()
    if idx < #self.m_lvArray then
        local data = self.m_lvArray[idx+1]

        if cell then
            cell:setData(data, idx)
            cell:setTag(idx)
        else
            cell = Drequire("game.watchTower.WatchTowerSettingCasleLvCell"):create(data, idx)
            cell:setTag(idx)
        end
    end
    return cell
end

function WatchTowerSettingCasleLvNode:tableCellTouched(table, cell)
    if cell ~= nil then
        cell:cellTouchEnded()
    end
end

function WatchTowerSettingCasleLvNode:numberOfCellsInTableView(table)
    return #self.m_lvArray
end

function WatchTowerSettingCasleLvNode:onTouchBegan(x, y)
	if not isTouchInside(self._bg, x, y) and self:getParent() and self:getParent():isVisible() then
		self.m_tp = ccp(x, y)
		return true
	end

	return false
end

function WatchTowerSettingCasleLvNode:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
    postNotification("MsgHideWatchTowerSettingCasleLvNode")
end

function WatchTowerSettingCasleLvNode:reloadView(dict)
    local tbl = dictToLuaTable(dict)
    local idx = atoi(tbl.idx)
    for k=1, #self.m_lvArray do
        self.m_lvArray[k].isChoose = (k==idx and 1 or 0)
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

function WatchTowerSettingCasleLvNode:onEnter()
    registerScriptObserver(self, self.reloadView, "MsgChooseWatchTowerSettingCasleLvCell")
end

function WatchTowerSettingCasleLvNode:onExit()
    unregisterScriptObserver(self, "MsgChooseWatchTowerSettingCasleLvCell")
end

return WatchTowerSettingCasleLvNode