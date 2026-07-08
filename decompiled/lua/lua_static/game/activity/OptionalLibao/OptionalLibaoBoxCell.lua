-- @Author:fenghaibin 
-- @Date: 2020-12-17
-- @Description: 自选礼包活动 选择Cell

local superClass = require("game.activity.OptionalLibao.OptionalLibaoCell")
local OptionalLibaoBoxCell = class("OptionalLibaoBoxCell", superClass)
function OptionalLibaoBoxCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"OptionalLibaoBoxCell.ccbi",0,nil,true)
    self:initCell()
end

function OptionalLibaoBoxCell:refreshCell( info, idx )
    self.idx = idx
    if not self.selectCb or not self.selectEvent then
        self.selectCb = info.selectCb
        self.selectEvent = info.selectEvent
        self.selectEvent:remove(self.onSelect ,self)
        self.selectEvent:add(self.onSelect ,self)
    end

    local goods_icon = utils.makeGoodsIcon(info[1],info[2],nil,{"icon_kuang.png",
    70,1,{cc.c3b(255, 255, 255),20} })
    goods_icon.m_nameTxt:setVisible(false)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(goods_icon)
    self.ui.m_itemDes:setString('x' .. info[2])

    self:onSelect( )
end

function OptionalLibaoBoxCell:onSelect( )
    if self.selectCb and self.selectCb(self.idx) then
        self.ui.m_nodeLight:setVisible( true )
    else
        self.ui.m_nodeLight:setVisible( false )
    end
end

return OptionalLibaoBoxCell