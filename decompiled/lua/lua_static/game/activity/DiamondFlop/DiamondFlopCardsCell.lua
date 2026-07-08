--钻石翻牌活动  卡集cell

local DiamondFlopCardsCell = class("DiamondFlopCardsCell", function()
    return CCTableViewCell:new() 
end
)

function DiamondFlopCardsCell:create()
    local view = DiamondFlopCardsCell.new()
  
    Drequire("game.activity.DiamondFlop.DiamondFlopCardsCell_ui"):create(view, 0)
  
    return view
end


function DiamondFlopCardsCell:refreshCell( info, idx )
    
     local sf =  CCLoadSprite:call("getSF", info.pic..".png")
     if sf then
        self.ui.m_sprCards:setSpriteFrame(sf)
     end
     self.ui.m_lbName:setString(getLang(info.name))
     self.ui.m_sprSelect:setVisible(info.isSelect)
end


function DiamondFlopCardsCell:onEnter()
    --registerScriptObserver(self, self.getRewardBack, "DiamondFlopCardsCell_touch")
end

function DiamondFlopCardsCell:onExit()
    --unregisterScriptObserver(self, "DiamondFlopCardsCell_touch")
end



return DiamondFlopCardsCell
