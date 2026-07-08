-- @Author:fenghaibin 
-- @Date: 2021-03-03
-- @Description: 阵法狂欢特惠 积分获取cell

local FormationBuyInfoCell = class("FormationBuyInfoCell", cc.TableViewCell)
function FormationBuyInfoCell:create(cellSize)
    local cell = FormationBuyInfoCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"FormationBuyInfoCell.ccbi",0,cellSize,true)
    return cell
end

function FormationBuyInfoCell:refreshCell( info, idx )
    local noticeTxt =  table.concat({'<s 18><c FFFFFFFF>',getLang(info.dialog, info.target),
            '(<s 18><c FF2323FF>',info.total,'<s 18><c FFFFFFFF>/',info.target,')'})
    local dateLabel = IFHyperlinkText:call("create",noticeTxt,cc.size(435,0), false, false)
    dateLabel:setAnchorPoint(cc.p(0, 0.5))
    self.ui.m_txtNode:removeAllChildren()
    self.ui.m_txtNode:addChild(dateLabel)
    self.ui.m_itemDes:setString(getLang('9200250', info.grade))
end

return FormationBuyInfoCell