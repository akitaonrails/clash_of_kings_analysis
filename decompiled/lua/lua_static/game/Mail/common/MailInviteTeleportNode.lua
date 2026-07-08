--[[ 
    邀请迁城邮件
    @author: Awen
    @date: 2020-06-23
 ]]
local MailInviteTeleportNode = class("MailInviteTeleportNode", function() return CCLayer:create() end)

function MailInviteTeleportNode.create(mailInfo, mailType)
    local node = MailInviteTeleportNode.new()
    Drequire("game.Mail.common.MailInviteTeleportNode_ui"):create(node, 0)
    node:initView(mailInfo, mailType)
    return node
end

function MailInviteTeleportNode:initView(mailInfo, mailType)
    -- Dprint("MailInviteTeleportNode:initView")
    self.mailInfo = mailInfo
    self.mailType = mailType
    -- 留言
    local message = self.mailInfo:getProperty("message")
    local inviterName = self.mailInfo:getProperty("inviterName")
    self.ui.m_labelDesc:setString(getLang(message, inviterName))
    
    local inviteTeleDeal = self.mailInfo:getProperty("inviteTeleDeal")
    if inviteTeleDeal ~= 0 then
        self.ui.m_btnAccept:setVisible(false)
        self.ui.m_btnRefuse:setVisible(false)
    end
end

function MailInviteTeleportNode:onClickBtnRefuse()
    self.ui.m_btnAccept:setEnabled(false)
    self.ui.m_btnRefuse:setEnabled(false)

    local uid = self.mailInfo:getProperty("uid")
    MailController:call("getInstance"):call("reqChatLock", uid)

    self.mailInfo:setProperty("inviteTeleDeal", 1)
    MailController2:call("getInstance"):call("setMailDealStatus", uid)

    LuaController:flyHint("", "", getLang("115292"))    --115292=已拒绝邀请
    PopupViewController:call("goBackPopupView")
end

function MailInviteTeleportNode:onClickBtnAccept()
    MailController:call("stopReturnToChat")

    local uid = self.mailInfo:getProperty("uid")
    AllianceManager:call("setGoToWorldType", 1)
    AllianceManager:call("setTmpMailUid", uid)

    local serverType = PlayerInfoController:getServerType()
    if isCrossServerNow() and serverType == ServerType.SERVER_TERRITORIAL_WAR then
        -- 52376362=玩家正在跨服战场中，无法操作！
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52376362"))
        return
    end
    
    local targetPoint = atoi(self.mailInfo:getProperty("targetPoint"))
    WorldController:call("getInstance"):setProperty("openTargetIndex", targetPoint)
    local point = WorldController:call('getPointByIndex', targetPoint)
    local sceneid = SceneController:call("getCurrentSceneId")
    local scene = WorldMapView:call("instance")
    if sceneid == SCENE_ID_WORLD and scene ~= nil then
        scene:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, targetPoint)
    end
    PopupViewController:call("forceClearAll", true)
end

return MailInviteTeleportNode