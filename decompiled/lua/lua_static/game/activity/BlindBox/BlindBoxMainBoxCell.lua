
--盲盒活动 盒子

local BlindBoxMainBoxCell = class("BlindBoxMainBoxCell", cc.Node)
function BlindBoxMainBoxCell:initCell(index)
    self.index = index
end
function BlindBoxMainBoxCell:create(index)
    local view = BlindBoxMainBoxCell.new()
   
    Drequire("game.activity.BlindBox.BlindBoxMainBoxCell_ui"):create(view, 0)
    view:initCell(index)
    return view
end
function BlindBoxMainBoxCell:refreshCell( info,idx )
    self.ui.m_sprNum:setSpriteFrame("mangheshuzi"..idx..".png")
    self.ui.m_nodeOpen:setVisible(info.isOpen )
    self.ui.m_btnBox:setEnabled(not info.isOpen)
end
--点击盒子
function BlindBoxMainBoxCell:onClickBox()
    --跳转到抽单盒界面
    local view = Drequire('game.activity.BlindBox.BlindBoxOpenView'):create( self.index)
    PopupViewController:addPopupInView(view)

end
function BlindBoxMainBoxCell:getSize()
    local size = self:getContentSize()
    if self.index <= 3 then
        return cc.size(size.width,size.height+20)
    else
        return size
    end
end
function BlindBoxMainBoxCell:onEnter()
    
end

function BlindBoxMainBoxCell:onExit()
   
end



return BlindBoxMainBoxCell
