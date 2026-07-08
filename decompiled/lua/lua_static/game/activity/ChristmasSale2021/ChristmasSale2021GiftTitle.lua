
--圣诞特惠 礼包cell
local ChristmasSale2021GiftTitle = class("ChristmasSale2021GiftTitle", function()
    return CCTableViewCell:new() 
end)
function ChristmasSale2021GiftTitle:initCell()
    self.ctrl = require("game.activity.ChristmasSale2021.ChristmasSale2021Ctl").getInstance()
   
end
function ChristmasSale2021GiftTitle:create()
    local view = ChristmasSale2021GiftTitle.new()
    Drequire("game.activity.ChristmasSale2021.ChristmasSale2021GiftTitle_ui"):create(view, 0)
    view:initCell()
    return view
end


function ChristmasSale2021GiftTitle:refreshCell( info ,idx)
    local isUnLock = self.ctrl.totalPoints >= tonumber(info.unlockPoints) 
    self.ui.m_sprRed:setVisible(not isUnLock)
    self.ui.m_sprGreen:setVisible( isUnLock)
    self.ui.m_sprLock:setVisible( not isUnLock)

    local color = isUnLock == true and ccc3(236,220,170) or ccc3(222,222,222)
    local txt = isUnLock == true and getLang("350071") or info.unlockPoints..getLang("133114")
    
    self.ui.m_lbTitle:setString(txt)
    self.ui.m_lbTitle:setColor(color)
    self:setSelect(info.isSelect )
   -- self.ui.m_nodeRedP:setVisible(info.redP > 0)
   self.ui.m_sprLine:setVisible(idx ~=0)
end
function ChristmasSale2021GiftTitle:setSelect(is)
    self.ui.m_sprSelect:setVisible(is)
end
function ChristmasSale2021GiftTitle:onEnter()
    
end

function ChristmasSale2021GiftTitle:onExit()
   
end



return ChristmasSale2021GiftTitle
