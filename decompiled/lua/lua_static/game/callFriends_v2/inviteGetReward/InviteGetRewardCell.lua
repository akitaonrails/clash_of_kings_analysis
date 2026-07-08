--@Description: 兑换奖励列表cell
--@Author: HanXiaoQiang
--@Date: 2020-04-26 10:51:49
--@LastEditTime: 2020-04-26 10:51:59
--@LastEditors: HanXiaoQiang

local InviteGetRewardCell = class("InviteGetRewardCell",function(  )
    return CCTableViewCell:new()
end)

function InviteGetRewardCell:create(  )
    local cell = InviteGetRewardCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"InviteGetRewardCell.ccbi",0,viewSize,true,{"onClickPicBtn","onClickCallBtn"})
    CCCommonUtilsForLua:setButtonTitle(cell.ui.m_callBtn, getLang("45005630"))
    return cell
end

function InviteGetRewardCell:refreshCell(info, idx)
    self.m_info = info
    if info.name and info.name ~= "" then
        self.ui.m_pNameLabel:setString(info.name)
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
    self.ui.m_headNode:addChild(head)
    self.ui.m_rewardNode:removeAllChildren()
    -- 进度宝箱
    local _precessData = self.m_info.progressData
	if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 400)
        if _view then            
            _view:setScale(0.8)
            self.ui.m_rewardNode:removeAllChildren()
            self.ui.m_rewardNode:addChild(_view)
        end
    end
end

function InviteGetRewardCell:onClickPicBtn( )    
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    dict:setObject(CCString:create(self.m_info.uid), "uid")
    LuaController:call("openPopViewInLua", dict)
end

function InviteGetRewardCell:onClickCallBtn( )
    MailController:call("getInstance"):call("openMailDialogViewFirst", self.m_info.name, self.m_info.uid)
end

return InviteGetRewardCell

