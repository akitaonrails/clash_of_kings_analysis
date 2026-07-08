
local KnightTeamInvitePlayerCell = class("KnightTeamInvitePlayerCell",cc.Node)

function KnightTeamInvitePlayerCell:create(info)
    local cell = KnightTeamInvitePlayerCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"KnightTeamInvitePlayerCell.ccbi",0,nil,true,{"onClickMessageBtn","onClickInviteBtn"})
    if cell:initCell(info) then
        return cell
    end
end

function KnightTeamInvitePlayerCell:initCell(info)
    self.controller = info.controller
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_inviteBtn, getLang("138665"))    
    -- dump(info,"hxq KnightTeamInvitePlayerCell:initCell is ")
    -- self.ui.m_titleLbl:setString(info.title)
    self.ui.m_stateLbl:setString(getLang("138663"))--138663=在线
    local headImgNode = HFHeadImgNode:call("create")
    local url = ""
    if info.picVer and CCCommonUtilsForLua:call("isUseCustomPic", info.picVer) then
        url = CCCommonUtilsForLua:call("getCustomPicUrl", info.uid, info.picVer)
    end

    if url ~= "" then
        headImgNode:call("initHeadImgUrl2", self.ui.m_headNode,url , 1.0, 55, true)
    else
        local pic = string.isNilOrEmpty(info.pic) and "g044.png"  or info.pic..".png"
        local image = CCLoadSprite:call("createSprite",pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", image, 55, true)
        self.ui.m_headNode:addChild(image)
    end
    self.ui.m_nameLbl:setString(info.name)
    self.m_uid = info.uid
    self.m_name = info.name
    return true
end

function KnightTeamInvitePlayerCell:onClickMessageBtn( )
    --打开1V1聊天
    CCSafeNotificationCenter:postNotification("msg.TeamInvitePlayerListView.closeView")                
    MailController:call("getInstance"):call("openMailDialogViewFirst", self.m_name, self.m_uid)
end

function KnightTeamInvitePlayerCell:onClickInviteBtn( )
    --发送邀请
    self.controller:sendInviteMessageToChat(self.controller:getObjId(),{channelType=2,channelId=self.m_uid})
    LuaController:flyHint("", "", getLang("138664"))
end

return KnightTeamInvitePlayerCell