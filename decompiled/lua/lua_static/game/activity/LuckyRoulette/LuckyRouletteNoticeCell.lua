-- @Author:fenghaibin 
-- @Date: 2020-03-04
-- @Description: 幸运轮盘抽奖通知cell

local LuckyRouletteNoticeCell = class("LuckyRouletteNoticeCell", function()
    return CCTableViewCell:new()
end)

function LuckyRouletteNoticeCell:create(param)
    local cell = LuckyRouletteNoticeCell.new(param)
    utils.getExtendClass( "Template_ui" ):create(cell,"LuckyRouletteNoticeCell.ccbi",0,viewSize,true,nil)
    cell:refreshCell(param)
    return cell
end

function LuckyRouletteNoticeCell:refreshCell(info)
    local escMap = {}
    escMap.name = info.uname
    escMap.item = info.item_name
    local nameTxt = '<s 22><c DD6D0AFF><$ name><s 22><c FFFFFFFF>'
    local itemTxt = '<s 22><c FFDA58FF><$ item><s 22><c FFFFFFFF>'
    local noticeTxt =  table.concat({'<s 22><c FFFFFFFF>', getLang(info.dialog_id, nameTxt, itemTxt)})
    local dateLabel = IFHyperlinkText:call("create1",noticeTxt,cc.size(3000,0), escMap, false, false)
    dateLabel:setAnchorPoint(cc.p(0, 0))

	local scrollView = cc.ScrollView:create()
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:setViewSize(cc.size(500,35))
	scrollView:addChild(dateLabel)

    self.ui.m_txtNode:removeAllChildren()
    self.ui.m_txtNode:addChild(scrollView)

    self.ui.m_itemDes:setString(getLang(info.time_txt))
end

return LuckyRouletteNoticeCell