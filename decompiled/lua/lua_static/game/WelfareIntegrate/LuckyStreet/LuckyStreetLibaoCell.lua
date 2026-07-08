-- @Author:fenghaibin 
-- @Date: 2021-07-01
-- @Description: 好运街 礼包cell

local LuckyStreetLibaoCell = class("LuckyStreetLibaoCell", cc.TableViewCell)

function LuckyStreetLibaoCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyStreetLibaoCell.ccbi",0,nil,true,
    {})
end

function LuckyStreetLibaoCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.LuckyStreet.LuckyStreetMgr").getInstance()
    end
    return self.m_mgrIns
end

function LuckyStreetLibaoCell:refreshCell( info, idx )
    self.m_data = info

    local itemData = {
        type = 0,
        itemId = info[1],
        num = info[2],
    }
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 70, self.ui.m_itemName, self.ui.m_numTxt, nil, true)
    local description = getLang(luaXmlController:getPropByIdGroup("goods", tostring(info[1]), "description"))
    self.ui.m_descriptionTxt:setString(description)
end

return LuckyStreetLibaoCell