local InviteFriendsListNode2 = class("InviteFriendsListNode2",cc.Layer)

function InviteFriendsListNode2:create()
    local cell = InviteFriendsListNode2.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"InviteFriendsListNode2.ccbi",0,viewSize,true,{"onClickSelectBtn","onClickPicBtn"})
    cell.m_controller = require("game.callFriends_v2.inviteFriends.InviteFriendsController"):getInstance()
    return cell
end

function InviteFriendsListNode2:refreshCell(info , idx)
    self.m_info = info
    self.m_parent = info.parent
    if info.name and info.name ~= "" then
        self.ui.m_pNameLabel:setString(info.name)
    end
    if atoi(info.haveCall) == 1 then
        self.ui.m_callTipTxt:setString(getLang("45005621"))
        self.ui.m_callTipTxt:setVisible(true)
        self.ui.m_selectNode:setVisible(false)
    elseif nil ~= info._state then
        self.ui.m_callTipTxt:setString(info._state == 1 and getLang("45005675") or getLang("45005621"))
        self.ui.m_callTipTxt:setVisible(true)
        self.ui.m_selectNode:setVisible(false)
    else
        self.ui.m_selectSpr:setVisible(info.beSelect)
        self.ui.m_callTipTxt:setVisible(false)
        self.ui.m_selectNode:setVisible(true)
    end    
    self.ui.m_headNode:removeAllChildren()
    local pic = info.pic
    if not pic or pic == "0" or pic == "" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    local picfraId = info.picfraId
    if not picfraId then 
        picfraId = 0
    end

    local head = CCLoadSprite:call("createSprite", pic)
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",uid, pic, picfraId, 0, 130)
    head:setScale(0.45)

    if info.offTime then
        local offStr = formatOffLineTime(atoi(info.offTime),1)..getLang("105593")
        self.ui.m_sNumLabel:setString(offStr)
    end
    self.ui.m_headNode:addChild(head)
end

function InviteFriendsListNode2:onClickSelectBtn()    
    local checkIsMax = self.m_parent.hasCalledNum + self.m_parent.hasSelectedNum >= self.m_controller:getCallMaxNum()
    if not self.m_info.beSelect and checkIsMax then
        LuaController:flyHint("", "", getLang("45005671"))   --45005671=本日邀请人数已达上限
    else
        self.m_info.beSelect = not self.m_info.beSelect
        if self.m_info.beSelect then
            self.m_parent.hasSelectedNum = self.m_parent.hasSelectedNum + 1
        else
            self.m_parent.hasSelectedNum = self.m_parent.hasSelectedNum - 1
        end
        self.ui.m_selectSpr:setVisible(self.m_info.beSelect)
    end    
end

function InviteFriendsListNode2:onClickPicBtn( )   
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    dict:setObject(CCString:create(self.m_info.uid), "uid")
    LuaController:call("openPopViewInLua", dict)  
end

return InviteFriendsListNode2