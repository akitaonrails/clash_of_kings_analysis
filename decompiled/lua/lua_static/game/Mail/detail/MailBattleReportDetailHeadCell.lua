--[[ 
    战报详情：领主头像单元格
    @author: Awen
    @date: 2020-05-21
 ]]
local MailBattleReportDetailHeadCell = class("MailBattleReportDetailHeadCell", function() return cc.Layer:create() end)

function MailBattleReportDetailHeadCell:create()
    local view = MailBattleReportDetailHeadCell.new()
    Drequire("game.Mail.detail.MailBattleReportDetailHeadCell_ui"):create(view)
    view:initCell()
    return view
end

function MailBattleReportDetailHeadCell:initCell()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function MailBattleReportDetailHeadCell:refreshCell(info, idx)
    self.data = info

    local head = info.pic or "g044"
    local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, head, info.picfraId, info.picVer, 75)
    self.ui.m_nodeHead:removeAllChildren()

    -- 庇护所图像
    if self.data.allianceLord == "1" then
        picSpr = CCLoadSprite:call("createSprite","AT_build_shelter.png")
        picSpr:setScale(0.15)
    end
    self.ui.m_nodeHead:addChild(picSpr)
end

function MailBattleReportDetailHeadCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function MailBattleReportDetailHeadCell:onTouchMoved(x, y)
end

function MailBattleReportDetailHeadCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then 
        return
    end

    if self.data then
        CCSafeNotificationCenter:postNotification("MailBattleReportDetailView:scrollView", CCString:create(self.data.name))
    end
end

return MailBattleReportDetailHeadCell