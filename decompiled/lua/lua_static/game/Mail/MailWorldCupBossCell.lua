--[[ 
	世界杯boss战报领主头像
    @author: Awen
    @date: 2022-04-08
 ]]
local MailWorldCupBossCell = class("MailWorldCupBossCell", function() return cc.Layer:create() end)

function MailWorldCupBossCell:create()
    local view = MailWorldCupBossCell.new()
    Drequire("game.Mail.MailWorldCupBossCell_ui"):create(view)
    view:initCell()
    return view
end

function MailWorldCupBossCell:initCell()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function MailWorldCupBossCell:refreshCell(info, idx)
    self.data = info

    self.ui.m_nodeHead:removeAllChildren()
    local head = info.pic or "g044"
    local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, head, info.picfraId, info.picVer, 75)
    self.ui.m_nodeHead:addChild(picSpr)
end

function MailWorldCupBossCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function MailWorldCupBossCell:onTouchMoved(x, y)
end

function MailWorldCupBossCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then 
        return
    end

    local view = Drequire("game.Mail.MailWorldCupArmyDialog").create(self.data)
    PopupViewController:addPopupView(view)
end

return MailWorldCupBossCell