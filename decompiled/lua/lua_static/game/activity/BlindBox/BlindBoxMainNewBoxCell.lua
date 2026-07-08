
--盲盒活动 盒子

local BlindBoxMainNewBoxCell = class("BlindBoxMainNewBoxCell", cc.Node)
function BlindBoxMainNewBoxCell:initCell(index)
    self.index = index
end
function BlindBoxMainNewBoxCell:create(index)
    local view = BlindBoxMainNewBoxCell.new()
   
    Drequire("game.activity.BlindBox.BlindBoxMainNewBoxCell_ui"):create(view, 0)
    view:initCell(index)
    return view
end
function BlindBoxMainNewBoxCell:refreshCell(info,idx, data)
    if data then
        self.m_info = data
    end
    if self.m_isStyle then
        self.ui.m_sprNum:setSpriteFrame("tiyumangheshuzi"..idx..".png")
    else
        self.ui.m_sprNum:setSpriteFrame("mangheshuzi"..idx..".png")
    end
    self.ui.m_nodeOpen:setVisible(info.isOpen )
    self.ui.m_btnBox:setEnabled(not info.isOpen)
end
--点击盒子
function BlindBoxMainNewBoxCell:onClickBox()
    --跳转到抽单盒界面
    local view = nil
    if self.m_info.boxData then
        view = Drequire('game.activity.BlindBox.BlindBoxOpenNewView'):create(self.m_info, self.index)
    else
        view = Drequire('game.activity.BlindBox.BlindBoxOpenView'):createWithTheme(self.m_info.name, self.index)
    end
    PopupViewController:addPopupInView(view)

end
function BlindBoxMainNewBoxCell:getSize()
    local size = self:getContentSize()
    if self.index <= 3 then
        return cc.size(size.width,size.height+20)
    else
        return size
    end
end
function BlindBoxMainNewBoxCell:onEnter()
    
end

function BlindBoxMainNewBoxCell:onExit()
   
end

function BlindBoxMainNewBoxCell:setStyle(info)
    self.m_info = info
    self.m_isStyle = false
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("BlindBox_main_box_close_"..info.name..".png")
	if not frame  then
		return
	end
    self.m_isStyle = true
    self.ui.m_sprBox:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_box_close_"..info.name..".png"))
    self.ui.m_spBoxOpen:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_box_open_"..info.name..".png"))
    self.ui.m_spTip:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_box_tip_"..info.name..".png"))
end

return BlindBoxMainNewBoxCell
