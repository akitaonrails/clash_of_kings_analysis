local TalentExchangeCell = class("TalentExchangeCell", cc.TableViewCell)

function TalentExchangeCell:create()
    local cell = TalentExchangeCell.new()
    utils.getExtendClass("Template_ui"):create(cell, "TalentExchangeCell.ccbi", 0, nil,true,
    {'onClickUse'})
    cell.ui.m_useBtn:setSwallowsTouches(false)
    return cell
end

function TalentExchangeCell:ctor()
    self.mgr = require("game.general.talentExchange.TalentExchangeMgr").getInstance()
end

function TalentExchangeCell:refreshCell(info, idx)
    self.info = info
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("108590"))

    local itemData = {type = 0, itemId = info.itemId, num = info.count}
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_itemNode, 78, nil, self.ui.m_numText, nil, false)

    self.ui.m_text1:setString(info.name)
    self.ui.m_text2:setString(getLang("80000057"))
    self.ui.m_useBtn:setEnabled(true)
end

function TalentExchangeCell:onClickUse()
    self.info.cb(self.info.itemId)
end 

return TalentExchangeCell