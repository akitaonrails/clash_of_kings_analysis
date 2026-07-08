-------------------------------------------- FactionInfoViewCell Start --------------------------------------------
local PicDesTableView = Drequire("game.common.PicDesTableView")

local FactionInfoViewCell = class("FactionInfoViewCell", function()
    return cc.Layer:create()
end)

function FactionInfoViewCell:create(idx)
    local ret = FactionInfoViewCell.new()
    Drequire("game.NewWorld.FactionInfoViewCell_ui"):create(ret)
    return ret
end
function FactionInfoViewCell:ctor()
    self.open = false

end

function FactionInfoViewCell:refreshCell(info , idx)

    self.info = info
    self.idx = idx

    self.ui.m_contentNode:removeAllChildren()

    if not self.info.isLong then
        self.ui.m_contentNode:setVisible(false)
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_arrowSp:setVisible(true)
        self.ui.m_bg1:setVisible(false)
        self.ui.m_bg2:setVisible(true)
        self.ui.m_titleLabel1:setVisible(true)
        local name = getLang(self.info.title)
        self.ui.m_titleLabel1:setString(name)
    else 
        self.ui.m_contentNode:setVisible(true)
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_arrowSp:setVisible(false)
        self.ui.m_bg1:setVisible(false)
        self.ui.m_bg2:setVisible(false)
        self.ui.m_titleLabel1:setVisible(false)
        -- local group = {
        --     data = info.pic,
        --     size = cc.size(self:getContentSize().width, 1000),
        --     cellSize = self:getContentSize()
        -- }
        -- local tableViewSize = PicDesTableView:new(group, info.rewardData)
        -- local size = tableViewSize:getContentSize()
        local size = info.cellSize
        local group = {
            data = info.pic,
            size = size,
            cellSize = self:getContentSize()
        }
        local tableView = PicDesTableView:new(group, info.rewardData)
        self.ui.m_contentNode:setContentSize(size)
        self.ui.m_contentNode:addChild(tableView)
        self.ui.m_contentNode:setPositionY(size.height / 2)
    end
    

    if self.info.open ==1 then
        self.ui.m_arrowSp:setRotation(90)
    else
        self.ui.m_arrowSp:setRotation(0)
    end

end

function FactionInfoViewCell:onEnter()
end

function FactionInfoViewCell:onExit()
end

return FactionInfoViewCell
-------------------------------------------- FactionInfoViewCell End --------------------------------------------

