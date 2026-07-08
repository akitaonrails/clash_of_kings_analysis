local Utils = Drequire('game.formationTrain.utils.Utils')
local MailExtraManager = require('game.Mail.extra.MailExtraManager')

local MailBattleReportDetailView = Drequire("game.Mail.detail.MailBattleReportDetailView")
local NewMailBattleReportDetailView = class("NewMailBattleReportDetailView", MailBattleReportDetailView)

function NewMailBattleReportDetailView.create(mailInfo, isAtk)
    local view = NewMailBattleReportDetailView.new()
    Drequire("game.NewBattleReport.NewMailBattleReportDetailView_ui"):create(view, 0)
    if view:initView(mailInfo, isAtk) == false then
        return nil
    end
    return view
end

function NewMailBattleReportDetailView:initView(mailInfo, isAtk)
    self.super.initView(self, mailInfo)
    self.isAtk = isAtk
    self:initExtraArmys(mailInfo, isAtk, 1)
    self:onLeftClick()
    self:onSwitch1Click()
    self:addGraphicNode(mailInfo)
    return true
end

function NewMailBattleReportDetailView:addGraphicNode(mailInfo)
    local extraManager = MailExtraManager:getInstance()
    if extraManager:isMailOpen(mailInfo) or  CCCommonUtilsForLua:isFunOpenByKey("Green_VisualBattleReport_Test") then
        local atkMVP = mailInfo:getProperty('atkMvp')
        local defMVP = mailInfo:getProperty('defMvp')
        if atkMVP or defMVP then 
            local node = Drequire('game.Mail.extra.MailExtraGraphic'):create(self.mailInfo, self.isAtk)
            self.ui.m_nodeGraphic:addChild(node)
            return
        end
    end
    self.ui.m_lbNoGraphic:setVisible(true)
end

function NewMailBattleReportDetailView:refreshState2(showIndex)
    self.m_curShowIndex = showIndex
    self.ui.m_btnLeft:setEnabled(self.m_curShowIndex == 2)
    self.ui.m_btnRight:setEnabled(self.m_curShowIndex == 1)
    self.ui.m_nodeContent1:setVisible(self.m_curShowIndex == 1)
    self.ui.m_nodeContent2:setVisible(self.m_curShowIndex == 2)
    self.ui.m_lbLeft:setColor(self.m_curShowIndex == 1 and cc.c3b(251, 235, 187) or cc.c3b(166, 171, 176))
    self.ui.m_lbRight:setColor(self.m_curShowIndex == 2 and cc.c3b(251, 235, 187) or cc.c3b(166, 171, 176))
end

function NewMailBattleReportDetailView:onLeftClick()
    self:switchGroup(1)
end

function NewMailBattleReportDetailView:onRightClick()
    self:switchGroup(2)
end

function NewMailBattleReportDetailView:switchGroup(showIndex)
    if self.m_curShowIndex ~= nil and self.m_curShowIndex == showIndex then 
        return
    end
    self:refreshState2(showIndex)
end

function NewMailBattleReportDetailView:initExtraArmys(mailInfo, isAtk, index)
    local node = Drequire('game.NewBattleReport.NewMailExtraArmysNode'):create(self.mailInfo, self.isAtk, self)
    self.ui.m_nodeExtraArmys:addChild(node)
    self.m_extraArmysNode = node
end

function NewMailBattleReportDetailView:onSwitch1Click()
    self:refreshExtraArmysState(1)
    self.m_extraArmysNode:showTap(-1)
end

function NewMailBattleReportDetailView:onSwitch2Click()
    self:refreshExtraArmysState(2)
    self.m_extraArmysNode:showTap(1)
end

function NewMailBattleReportDetailView:onSwitch3Click()
    self:refreshExtraArmysState(3)
    self.m_extraArmysNode:showTap(2)
end

function NewMailBattleReportDetailView:switchTable(showIndex)
    if self.m_curArmysIndex ~= nil and self.m_curArmysIndex == showIndex then 
        return
    end
    self:refreshExtraArmysState(showIndex)
end

function NewMailBattleReportDetailView:refreshExtraArmysState(showIndex)
    self.m_curArmysIndex = showIndex
    for i = 1, 3 do
        self.ui['m_btn'..i]:setEnabled(self.m_curArmysIndex ~= i)
        self.ui['m_lbSceond'..i]:setColor(self.m_curArmysIndex == i and cc.c3b(251, 235, 187) or cc.c3b(166, 171, 176))
    end
    self.ui.m_nodeGraphic:setVisible(self.m_curArmysIndex == 1)
    self.ui.m_nodeExtraArmys:setVisible(self.m_curArmysIndex ~= 1)
end

return NewMailBattleReportDetailView