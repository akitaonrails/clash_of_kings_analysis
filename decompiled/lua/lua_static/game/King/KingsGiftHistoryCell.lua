local KingsGiftHistoryCell = class("KingsGiftHistoryCell", function()
    return CCTableViewCell:new()
end)

function KingsGiftHistoryCell:create() --view|void
    local view = KingsGiftHistoryCell.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function KingsGiftHistoryCell:initView()
    CCBLoadFile('ccbi/FightInfoCellCCBLua.ccbi',self)
    self.m_node2:setVisible(false)
    return true
end

function KingsGiftHistoryCell:setData(content,timeStr)
    self.m_contents =content
    self.m_timeStr =timeStr
    self:refresh()
end

function KingsGiftHistoryCell:refresh()
    self.m_contentTxt:setString(tostring(self.m_contents))
    self.m_timeTxt:setString(self.m_timeStr)
    local msgHeight =self.m_contentTxt:getContentSize().height*self.m_contentTxt:getScaleY()+6
    msgHeight=math.max(msgHeight,40)
    self.m_cellBg:setContentSize(CCSizeMake(534,msgHeight))
    self.m_cellBg:setAnchorPoint(ccp(0.5,0))
    self.m_cellBg:setVisible(false)
end

function KingsGiftHistoryCell:onEnter()
    cc.Node:onEnter()
end

function KingsGiftHistoryCell:onExit()
    cc.Node:onExit()
end

return KingsGiftHistoryCell