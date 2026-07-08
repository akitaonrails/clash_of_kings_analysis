-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 自选礼包 cell

local SpringGiftFestivalOptionCell = class("SpringGiftFestivalOptionCell", cc.TableViewCell)

local NODE_NUM = 4
function SpringGiftFestivalOptionCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SpringGiftFestivalOptionCell.ccbi",0,nil,true,
    {})
    self:initCell()
end

function SpringGiftFestivalOptionCell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SpringGiftFestival.SpringGiftFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SpringGiftFestivalOptionCell:initCell()
    self.m_nodeTbl = {}
    for i = 1, NODE_NUM do
        local node = Drequire('game.activity.SpringGiftFestival.SpringGiftFestivalOptionNode'):create()
        local nodeName = 'm_itemNode' .. i
        self.ui[nodeName]:removeAllChildren()
        self.ui[nodeName]:addChild(node)
        table.insert(self.m_nodeTbl, node)
    end
end

function SpringGiftFestivalOptionCell:refreshCell( info, idx )
    for i = 1, NODE_NUM do
        if table.isNilOrEmpty(info[i]) then
            self.m_nodeTbl[i]:setVisible(false)
        else
            self.m_nodeTbl[i]:setVisible(true)
            self.m_nodeTbl[i]:refreshNode(info[i], idx, i)
        end
    end
end

return SpringGiftFestivalOptionCell