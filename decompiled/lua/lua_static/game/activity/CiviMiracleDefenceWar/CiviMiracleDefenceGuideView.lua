--@Description: 引导界面
--@Author: HanXiaoQiang
--@Date: 2019-12-26 20:35:43
--@LastEditTime: 2019-12-26 20:35:52
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceGuideView = class("CiviMiracleDefenceGuideView",PopupBaseView)

function CiviMiracleDefenceGuideView:create()
    local view = CiviMiracleDefenceGuideView.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceGuideView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function CiviMiracleDefenceGuideView:initView()
    local meleeTipView = Drequire("commonView.commonTouchTipsView").new({
        showName = getLang("10300073"),
        showContent = getLang("10300075"),
        iconNode = self.ui.m_meleeInfo,
        touchSize = self.ui.m_meleeInfo:getContentSize(),
    })
    self.ui.m_meleeInfo:addChild(meleeTipView)
    
    local remoteTipView = Drequire("commonView.commonTouchTipsView").new({
        showName = getLang("10300074"),
        showContent = getLang("10300076"),
        iconNode = self.ui.m_remoteInfo,
        touchSize = self.ui.m_remoteInfo:getContentSize(),
    })
    self.ui.m_remoteInfo:addChild(remoteTipView)
    return true
end

function CiviMiracleDefenceGuideView:onEnter()

end

function CiviMiracleDefenceGuideView:onExit()
    DataController.CiviMiracleDefenceController:sendReqServerCmd(CiviMiracleConstData.MESSAGE_TYPE[3])
end

function CiviMiracleDefenceGuideView:onClickBack(  )
    self:call("closeSelf")
end

return CiviMiracleDefenceGuideView

