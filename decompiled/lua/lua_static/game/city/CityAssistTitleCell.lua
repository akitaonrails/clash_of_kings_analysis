--[[ 
    领地辅助标题单元格
	2019.9.19   Awen
 ]]
local CityAssistTitleCell = class("CityAssistTitleCell", function () return CCTableViewCell:new() end)
local ITEM_HEIGHT = 200

function CityAssistTitleCell:create(data)
	local cell = CityAssistTitleCell.new()
    Drequire("game.city.CityAssistTitleCell_ui"):create(cell)
    cell:setData(data)
    return cell	
end

function CityAssistTitleCell:setData(data)
    -- dump(data, 'CityAssistTitleCell:initCell')
    -- 标题
    self.ui.m_labelTitle:setString(getLang(data.title))

    local _col = 4
    local _row = math.ceil((#data.items) / _col)
    self.ui.m_nodeBg:setPositionY(_row * ITEM_HEIGHT)
    self.ui.m_nodeItems:removeAllChildren()
    for i,v in ipairs(data.items) do
        local _item = Drequire("game.city.CityAssistItemCell"):create(v)
        local _size = _item:getContentSize()
        local _index = i - 1
        _item:setPosition(cc.p(_index % _col * (_size.width + 5) + 8, (_row - math.floor(_index / _col) - 1) * _size.height))
        self.ui.m_nodeItems:addChild(_item)
    end
end


return CityAssistTitleCell