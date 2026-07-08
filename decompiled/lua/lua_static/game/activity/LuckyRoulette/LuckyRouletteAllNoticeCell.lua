-- @Author:fenghaibin 
-- @Date: 2020-10-27
-- @Description: 幸运轮盘获奖信息列表cell

local LuckyRouletteAllNoticeCell = class("LuckyRouletteAllNoticeCell", cc.TableViewCell)
function LuckyRouletteAllNoticeCell:create(cellSize)
    local cell = LuckyRouletteAllNoticeCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"LuckyRouletteAllNoticeCell.ccbi",0,cellSize,true)
    return cell
end

function LuckyRouletteAllNoticeCell:refreshCell( info, idx )
    local escMap = {}
    escMap.name = info.uname
    escMap.item = info.item_name
    local nameTxt = '<s 18><c DD6D0AFF><$ name><s 18><c FFFFFFFF>'
    local itemTxt = '<s 18><c FFDA58FF><$ item><s 18><c FFFFFFFF>'
    local noticeTxt =  table.concat({'<s 18><c FFFFFFFF>', getLang(info.dialog_id, nameTxt, itemTxt)})
    local dateLabel = IFHyperlinkText:call("create1",noticeTxt,cc.size(435,0), escMap, false, false)
    dateLabel:setAnchorPoint(cc.p(0, 0.5))
    self.ui.m_txtNode:removeAllChildren()
    self.ui.m_txtNode:addChild(dateLabel)
    self.ui.m_itemDes:setString(getLang(info.time_txt))
end

return LuckyRouletteAllNoticeCell