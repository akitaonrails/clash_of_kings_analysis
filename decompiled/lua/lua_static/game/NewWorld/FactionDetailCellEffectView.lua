
local FactionDetailCellEffectView = class('FactionDetailCellEffectView', function()
    return PopupBaseView:create()
end)

function FactionDetailCellEffectView:create(params, name)
    local view = FactionDetailCellEffectView.new()
    Drequire("game.NewWorld.FactionDetailCellEffectView_ui"):create(view, 0)
    if view:initView(params, name) == false then
        return nil
    end
    return view
end

function FactionDetailCellEffectView:initView(param, name)
    registerTouchHandler(self)
    self.ui.m_titleName:setString(name)   
    -- param = {buff = "1010;100|1030;100"}
    local array = {
        {
            type = 1,
            str = getLang("52660590"),
        }
    }
    local array_buff = string.split(param.buff, "|")
    for i, v in ipairs(array_buff) do
        local value_buff = string.split(v, ";")
        table.insert(array, {type = 2, buff = value_buff[1], value = value_buff[2]})
    end
    self.ui:setTableViewDataSource("m_effectList", array)
    return true
end

function FactionDetailCellEffectView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_spBg, x, y) then
        self.touchType = 1
    end
    return true
end

function FactionDetailCellEffectView:onTouchMoved(x, y)

end

function FactionDetailCellEffectView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_spBg, x, y)==false then
        self:closeSelf()
    end
end

function FactionDetailCellEffectView:onClickCloseBtn( ... )
    self:closeSelf()
end

function FactionDetailCellEffectView:cellSizeForTable(tab, index)
	if index == 0 then
		return 540, 80
	else
		return 540, 30
	end
end

return FactionDetailCellEffectView