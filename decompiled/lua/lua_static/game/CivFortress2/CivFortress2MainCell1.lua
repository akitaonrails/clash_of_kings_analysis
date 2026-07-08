--[[
    文明堡垒分城建造界面标题单元格
    2018.9.12   Awen
]] 
local CivFortress2MainCell1 = class("CivFortress2MainCell1", function()
    return cc.Layer:create()
end)

function CivFortress2MainCell1:create(data)
    local ret = CivFortress2MainCell1.new()
    Drequire("game.CivFortress2.CivFortress2MainCell1_ui"):create(ret)
    if ret:initView(data) then
        return ret
    end
    return nil
end

function CivFortress2MainCell1:initView(data)
    Dprint("CivFortress2MainCell1:initView")
    self:setData(data)
    return true
end

function CivFortress2MainCell1:setData( data )
    dump(data, "CivFortress2MainCell1:setData")
    self.ui.m_bgNode:setPositionY(math.ceil((#data.buildings) / 3) * 300)
    self.ui.m_labelTitle:setString(data.title)
    self.ui.m_nodeItems:removeAllChildren()
    local _buildingSize = #data.buildings
    for i,v in ipairs(data.buildings) do
        local _item = Drequire("game.CivFortress2.CivFortress2MainCell2"):create(v)
        local _size = _item:getContentSize()
        local _index = i - 1
        if _buildingSize == 1 then
            _item:setPosition(cc.p(_size.width + 10, -_size.height))
        elseif _buildingSize == 2 then
            _item:setPosition(cc.p((_index % 3 + 0.5) * (_size.width + 10), -_size.height))
        else
            _item:setPosition(cc.p(_index % 3 * (_size.width + 10), (math.floor(_index / 3) - 1) * _size.height))
        end
        self.ui.m_nodeItems:addChild(_item)
    end
end

return CivFortress2MainCell1