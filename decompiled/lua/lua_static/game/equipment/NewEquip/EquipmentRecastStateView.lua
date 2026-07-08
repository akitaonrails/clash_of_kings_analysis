local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local EquipmentRecastStateView = class("EquipmentRecastStateView", PopupBaseView)

function EquipmentRecastStateView:create(list, cell)
    local view = EquipmentRecastStateView.new()
    Drequire("game.equipment.NewEquip.EquipmentRecastStateView_ui"):create(view)
    if view:initView(list, cell) then
        return view
    end
    return view
end

function EquipmentRecastStateView:initView(list, cell)
	self.m_parentCell = cell
	self.m_selectId = cell.m_data.dialog1
	self.m_curProp = list
	
	local function _createCell(index)
		local cellData = self.m_curProp[index + 1]
        local cell = Drequire("game.equipment.NewEquip.EquipmentRecastStateCell"):create(cellData, index, self)
        return cell
    end

	local function _refreshFunc(cell, index)
        local cellData = self.m_curProp[index + 1]
        cell:refreshCell(cellData, index)
    end

	local function _cellSizeFunc(cell, index)
        return cell:getContentSize()
    end

	self.m_tableView = require("game.utility.TableViewExt").new({
		size        = self.ui.m_contentNode1:getContentSize(),
		direction   = kCCScrollViewDirectionVertical,
		createFunc  = _createCell,
		refreshFunc = _refreshFunc,
		cellNum     = #self.m_curProp,
		cellSize = cc.size(506.0, 58)
	})
	self.ui.m_contentNode1:addChild(self.m_tableView)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setSwallowsTouches(true)
end	

function EquipmentRecastStateView:onSelect(id, isSelect)
	if isSelect then
        self.m_selectId = id
    else
        if id == "random" then
            return
        end
		self.m_selectId = "random"
    end
    for i=1,#self.m_curProp do
        local cell = self.m_tableView:cellAtIndex(i-1)
        if cell then
            cell:refreshCell(self.m_curProp[i], i-1)
        end
    end
end

function EquipmentRecastStateView:onConfirmBtnClick()
    self.m_parentCell:setSelect(self.m_selectId)
    self:onCloseButtonClick()
end

function EquipmentRecastStateView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function EquipmentRecastStateView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchLayer, x, y) then
        self.touchType = 1
    end
    return true
end

function EquipmentRecastStateView:onTouchMoved(x, y)

end

function EquipmentRecastStateView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchLayer, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

return EquipmentRecastStateView