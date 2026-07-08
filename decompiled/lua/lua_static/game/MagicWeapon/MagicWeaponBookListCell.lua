local MagicWeaponBookListCell = class("MagicWeaponBookListCell", function()
    return CCTableViewCell:new()
end)

local MagicWeaponController = require("game.MagicWeapon.MagicWeaponController").getInstance()

function MagicWeaponBookListCell:create()
    local view = MagicWeaponBookListCell.new()
    Drequire("game.MagicWeapon.MagicWeaponBookListCell_ui"):create(view)
    view:initView()
    return view
end

function MagicWeaponBookListCell:initView(data, parent)
    -- self.m_data = data 
    -- self.m_parent = parent

    -- self:refreshView()

    return true
end

function MagicWeaponBookListCell:refreshCell(data, idx)
    self.m_data = data

    self:updateTitle()
    self:refreshBookCells()
end

function MagicWeaponBookListCell:updateTitle()
    local title = self.m_data.name 
    self.ui.m_titleLabel:setString(getLang(title))
    local color = MagicWeaponController:getWeaponLabelColor(self.m_data.color)
    self.ui.m_titleLabel:setColor(color)
end

function MagicWeaponBookListCell:refreshBookCells()
    --self.ui.m_cellList:removeAllChildren()
    local arr = string.split(self.m_data.magic_weapon, ";")

    if not self.m_cellMap then
        self.m_cellMap = {}
        local columns = 3
        local startX = 125
        local startY = 193

        for i, data in ipairs(arr) do
            local cell = Drequire("game.MagicWeapon.MagicWeaponBookCell"):create()
            cell:setData(data, self.m_data.parent)
            cell:showEffect()
            local idx = i - 1
            local row = math.floor(idx / columns)     -- 第几行，从0开始
            local col = (idx % columns) + 1           -- 第几列，1..columns
            local x = startX + (col - 1) * 140
            local y = startY - row * 125
            cell:setPosition(cc.p(x, y))
            self.ui.m_cellList:addChild(cell)
            self.m_cellMap[i] = cell
        end
    else
        for i, data in ipairs(arr) do
            local cell = self.m_cellMap[i]
            cell:setData(data, self.m_data.parent)
            cell:showEffect()
        end
    end
end

return MagicWeaponBookListCell
