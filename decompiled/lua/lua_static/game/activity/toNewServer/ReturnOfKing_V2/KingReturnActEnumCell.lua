local KingReturnActEnumCell = class("KingReturnActEnumCell", cc.TableViewCell)

local enum2pic = {
    ["4250139"] = "BG_Guozhan_ad_hfbl",
    ["4250140"] = "BG_Guozhan_ad_jsjs",
    ["4250141"] = "BG_Guozhan_ad_xgn",
}

function KingReturnActEnumCell:create()
    local cell = KingReturnActEnumCell.new()
    Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnActEnumCell_ui"):create(cell)
    return cell
end

function KingReturnActEnumCell:onEnter()
    registerScriptObserver(self, self.cellTouched, "KingReturnActEnumCell:cellTouched")
end

function KingReturnActEnumCell:onExit()
    unregisterScriptObserver(self, "KingReturnActEnumCell:cellTouched")
end

function KingReturnActEnumCell:cellTouched()
    if self.m_info.selectCb(self) then
        self.ui.m_selectSp:setVisible(true)
    else
        self.ui.m_selectSp:setVisible(false)
    end
end

function KingReturnActEnumCell:refreshCell(info, idx)
    self.m_info = info
    self.ui.m_mainTitle:setString(getLang(info.enum))
    local icon = CCLoadSprite:createSprite(enum2pic[info.enum] .. ".png")
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon)
    self:cellTouched()
end

function KingReturnActEnumCell:getEnum()
    return self.m_info.enum
end

return KingReturnActEnumCell