-- @Author:fenghaibin 
-- @Date: 2021-02-05
-- @Description: 幸运抽奖 通知cell

local LuckyDrawSkinNoticeCell = class("LuckyDrawSkinNoticeCell", function()
    return CCTableViewCell:new()
end)

function LuckyDrawSkinNoticeCell:create(param)
    local cell = LuckyDrawSkinNoticeCell.new(param)
    utils.getExtendClass( "Template_ui" ):create(cell,"LuckyDrawSkinNoticeCell.ccbi",0,viewSize,true,nil)
    cell:refreshCell(param)
    return cell
end

function LuckyDrawSkinNoticeCell:refreshCell(param)
    local escMap = {}
    escMap.keyNum = param.lottery_num
    escMap.item = param.item_name
    local nameTxt = '<s 18><c edbd18ff><$ keyNum><s 18><c dededeff>'
    local itemTxt = '<s 18><c edbd18ff><$ item><s 18><c dededeff>'
    local noticeTxt =  table.concat({'<s 18><c dededeff>', getLang('9461503', nameTxt, itemTxt)})
    local dateLabel = IFHyperlinkText:call("create1",noticeTxt,cc.size(640,30), escMap, true, false)
    dateLabel:setAnchorPoint(ccp(0.5, 0))

	local scrollView = cc.ScrollView:create()
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:setViewSize(cc.size(640,35))
	scrollView:addChild(dateLabel)

    self.ui.m_txtNode:removeAllChildren()
    self.ui.m_txtNode:addChild(scrollView)
end

return LuckyDrawSkinNoticeCell