-- @Author: yanwei
-- @Date: 2021-01-20 11:12:57
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-20 11:12:57
-- 电视墙更多cell
local LuckyPlatinumAllNoticeCell = class("LuckyPlatinumAllNoticeCell", cc.TableViewCell)
function LuckyPlatinumAllNoticeCell:create(cellSize)
    local cell = LuckyPlatinumAllNoticeCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"LuckyPlatinumAllNoticeCell.ccbi",0,cellSize,true)
    return cell
end

function LuckyPlatinumAllNoticeCell:refreshCell( info, idx )
    local escMap = {}
    local cross_str = (not info.sid or info.sid == "-1") and "" or "#"..info.sid
    escMap.cross = cross_str
    escMap.name = info.uname
    escMap.item = info.item_name
    local nameTxt = '<s 18><c DD6D0AFF><$ cross> <$ name><s 18><c FFFFFFFF>'
    local itemTxt = '<s 18><c FFDA58FF><$ item><s 18><c FFFFFFFF>'
    local noticeTxt =  table.concat({'<s 18><c FFFFFFFF>', getLang(info.dialog_id, nameTxt, itemTxt)})
    local dateLabel = IFHyperlinkText:call("create1",noticeTxt,cc.size(435,0), escMap, false, false)
    dateLabel:setAnchorPoint(cc.p(0, 0.5))
    self.ui.m_txtNode:removeAllChildren()
    self.ui.m_txtNode:addChild(dateLabel)
    self.ui.m_itemDes:setString(getLang(info.time_txt))
end

return LuckyPlatinumAllNoticeCell