--选择手机号区域Node
local AssociationChoosePhoneZoneNode = class("AssociationChoosePhoneZoneNode", cc.Node)

function AssociationChoosePhoneZoneNode:create(param)
    local node = AssociationChoosePhoneZoneNode.new()
    if node:initView(param) then
		return node
	else
		return nil
	end 
end

function AssociationChoosePhoneZoneNode:initView(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.ancCtrl = require("game.association.AssociationNewController").getInstance()
    self.m_phoneZoneArray = self.ancCtrl:getCountryPhoneConfig()
    self.contentLayer = cc.Layer:create()
    self:addChild(self.contentLayer) 

    self.contentLayer:setContentSize(param)
    self.contentLayer:setPosition(cc.p(-param.width/2, -param.height))
    self._bg = CCLoadSprite:call("createScale9Sprite", "BG_danse01.png")
    self._bg:setContentSize(param)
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
function AssociationChoosePhoneZoneNode:cellSizeForTable(table, idx)
    return 120, 24
end

function AssociationChoosePhoneZoneNode:tableCellAtIndex(table, idx)
    if idx >= #self.m_phoneZoneArray then
        return nil
    end
    
    local cell = table:dequeueCell()
    if idx < #self.m_phoneZoneArray then
        local data = self.m_phoneZoneArray[idx+1]

        if cell then
            cell:setData(data, idx)
            cell:setTag(idx)
        else
            cell = Drequire("game.association.AssociationPhoneZoneCell"):create(data, idx)
            cell:setTag(idx)
        end
    end
    return cell
end

function AssociationChoosePhoneZoneNode:tableCellTouched(table, cell)
    if cell ~= nil then
        cell:cellTouchEnded()
    end
end

function AssociationChoosePhoneZoneNode:numberOfCellsInTableView(table)
    return #self.m_phoneZoneArray
end

function AssociationChoosePhoneZoneNode:onTouchBegan(x, y)
	if not isTouchInside(self._bg, x, y) and self:getParent() and self:getParent():isVisible() then
		self.m_tp = ccp(x, y)
		return true
	end

	return false
end

function AssociationChoosePhoneZoneNode:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
    postNotification("MsgHideChoosePhoneNode")
end

function AssociationChoosePhoneZoneNode:reloadView(dict)
    local tbl = dictToLuaTable(dict)
    local idx = atoi(tbl.idx) + 1
    for k=1, #self.m_phoneZoneArray do
        self.m_phoneZoneArray[k].choose = (k==idx and 1 or 0)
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

function AssociationChoosePhoneZoneNode:onEnter()
    registerScriptObserver(self, self.reloadView, "MsgChoosePhoneZoonCell")
end

function AssociationChoosePhoneZoneNode:onExit()
    unregisterScriptObserver(self, "MsgChoosePhoneZoonCell")
end


return AssociationChoosePhoneZoneNode