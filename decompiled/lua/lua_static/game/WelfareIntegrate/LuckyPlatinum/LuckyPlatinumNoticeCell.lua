-- @Author: yanwei
-- @Date: 2021-01-15 11:33:35
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-10 11:04:41
-- 主页弹幕
local LuckyPlatinumNoticeCell = class("LuckyPlatinumNoticeCell", function()
    return CCTableViewCell:new()
end)

function LuckyPlatinumNoticeCell:create(param)
    local cell = LuckyPlatinumNoticeCell.new()
    CCBLoadFile('LuckyPlatinumNoticeCell', cell)
    cell:refreshCell(param)
    return cell
end

function LuckyPlatinumNoticeCell:refreshCell(info)
    if table.isNilOrEmpty(info) then
        self.m_txtNode:removeAllChildren()
        self.m_itemDes:setString('')
        return
    end
    local escMap = {}
    local cross_str = (not info.sid or info.sid == "-1") and "" or "#"..info.sid
    escMap.cross = cross_str
    escMap.name = info.uname
    escMap.item = info.item_name
    local nameTxt = '<s 22><c DD6D0AFF><$ cross> <$ name><s 22><c FFFFFFFF>'
    local itemTxt = '<s 22><c FFDA58FF><$ item><s 22><c FFFFFFFF>'
    local noticeTxt =  table.concat({'<s 22><c FFFFFFFF>', getLang(info.dialog_id, nameTxt, itemTxt)})
    local dateLabel = IFHyperlinkText:call("create1",noticeTxt,cc.size(3000,0), escMap, false, false)
    dateLabel:setAnchorPoint(cc.p(0, 0))

	local scrollView = cc.ScrollView:create()
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:setViewSize(cc.size(500,35))
	scrollView:addChild(dateLabel)

    self.m_txtNode:removeAllChildren()
    self.m_txtNode:addChild(scrollView)

    self.m_itemDes:setString(getLang(info.time_txt))
end

return LuckyPlatinumNoticeCell