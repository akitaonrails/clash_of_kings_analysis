-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 商店 cell

local SpringGiftFestivalShopCell = class("SpringGiftFestivalShopCell", cc.TableViewCell)

local NODE_NUM = 3
function SpringGiftFestivalShopCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SpringGiftFestivalShopCell.ccbi",0,nil,true,
    {})
    self:initCell()
end

function SpringGiftFestivalShopCell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SpringGiftFestival.SpringGiftFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SpringGiftFestivalShopCell:initCell()
    self.m_nodeTbl = {}
    for i = 1, NODE_NUM do
        local node = Drequire('game.activity.SpringGiftFestival.SpringGiftFestivalShopNode'):create()
        local nodeName = 'm_itemNode' .. i
        self.ui[nodeName]:removeAllChildren()
        self.ui[nodeName]:addChild(node)
        table.insert(self.m_nodeTbl, node)
    end
end

function SpringGiftFestivalShopCell:refreshCell( info, idx )
    for i = 1, NODE_NUM do
        if table.isNilOrEmpty(info[i]) then
            self.m_nodeTbl[i]:setVisible(false)
        else
            self.m_nodeTbl[i]:setVisible(true)
            self.m_nodeTbl[i]:refreshNode(info[i], idx, i)
        end
    end
end

return SpringGiftFestivalShopCell