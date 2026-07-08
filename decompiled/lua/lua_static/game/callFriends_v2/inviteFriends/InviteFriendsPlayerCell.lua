--@Description: 邀请好友列表Cell
--@Author: HanXiaoQiang
--@Date: 2020-04-22 14:53:03
--@LastEditTime: 2020-04-22 14:53:55
--@LastEditors: HanXiaoQiang

local InviteFriendsPlayerCell = class("InviteFriendsPlayerCell", function()
    return cc.TableViewCell:create()
end)

function InviteFriendsPlayerCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"InviteFriendsPlayerCell.ccbi",0,viewSize,true,{"onClickPicBtn","onClickGift"})
    self.controller = require("game.callFriends_v2.inviteFriends.InviteFriendsController"):getInstance()
end

function InviteFriendsPlayerCell:refreshCell(info , idx)
    self.m_info = info
    if info.name and info.name ~= "" then
        self.ui.m_pNameLabel:setString(info.name)
    end
    self.ui.m_sNumLabel:setString(info.score)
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
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, pic, picfraId, 0, 130)
    head:setScale(0.45)
    self.ui.m_headNode:addChild(head)
    self.ui.m_giftBtn:setEnabled(info.gifted=="0")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_giftBtn, info.gifted=="0" and getLang("45005610") or getLang("45005611"))    
end

--点击玩家头像
function InviteFriendsPlayerCell:onClickPicBtn()    
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    dict:setObject(CCString:create(self.m_info.uid), "uid")
    LuaController:call("openPopViewInLua", dict)    
end

--点击赠送礼物
function InviteFriendsPlayerCell:onClickGift()
    self.ui.m_giftBtn:setEnabled(false)
    self.controller:reqGift(self.m_info.uid)
end


return InviteFriendsPlayerCell