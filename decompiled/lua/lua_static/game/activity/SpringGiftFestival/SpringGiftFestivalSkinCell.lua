-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 外显返场cell

local SpringGiftFestivalSkinCell = class("SpringGiftFestivalSkinCell", cc.TableViewCell)

local NODE_NUM = 2
function SpringGiftFestivalSkinCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SpringGiftFestivalSkinCell.ccbi",0,nil,true)
    self:initCell()
end

function SpringGiftFestivalSkinCell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SpringGiftFestival.SpringGiftFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SpringGiftFestivalSkinCell:initCell()
    self.m_nodeTbl = {}
    for i = 1, NODE_NUM do
        local node = Drequire('game.activity.SpringGiftFestival.SpringGiftFestivalSkinNode'):create()
        local nodeName = 'm_itemNode' .. i
        self.ui[nodeName]:removeAllChildren()
        self.ui[nodeName]:addChild(node)
        table.insert(self.m_nodeTbl, node)
    end
end

function SpringGiftFestivalSkinCell:refreshCell( info, idx )
    for i = 1, NODE_NUM do
        if table.isNilOrEmpty(info[i]) then
            self.m_nodeTbl[i]:setVisible(false)
        else
            self.m_nodeTbl[i]:setVisible(true)
            self.m_nodeTbl[i]:refreshNode(info[i], idx, i)
        end
    end
end

return SpringGiftFestivalSkinCell