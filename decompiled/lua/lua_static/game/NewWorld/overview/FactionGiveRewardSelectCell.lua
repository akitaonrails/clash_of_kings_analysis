-- @Description: 纷争战场 封赏页面选择cell
-- 参考DispatchMemberCell
local FactionGiveRewardSelectCell = class("FactionGiveRewardSelectCell", function()
    return cc.Layer:create()
end)

function FactionGiveRewardSelectCell:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionGiveRewardSelectCell.ccbi",0,nil,true,{
        'onClickDispatch'
    })
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.ui.m_dispatchBtn:setSwallowsTouches(false)
end

function FactionGiveRewardSelectCell:refreshCell(info , idx, extraParam)
    self.m_info = info
    self.m_rwdData = extraParam.rwdData
    self.m_rewardBoxId = extraParam.boxItemid
    self.groupId = extraParam.groupId
    local name = string.join('', '#',info.sid, ' ',info.name)
    self.ui.m_nameTxt:setString(name)
    self.ui.m_powerValue:setString(CC_CMDITOA(info.power))

    self.ui.m_headIcon:removeAllChildren()

    local path = info.pic .. "_middle.png"
    local head = CCLoadSprite:createSprite(path, CCLoadSpriteType_HEAD_ICON_MIDDLE)
    head:setScale(0.8)
    self.ui.m_headIcon:addChild(head) 
end

function FactionGiveRewardSelectCell:onClickDispatch()
    local function doReq()
        self.m_ctrl:reqSendPresent(self.m_rwdData.presentId,self.m_info.uid,self.groupId)
    end
    local param = {
        callback = doReq,
        userData = self.m_info,
        boxItemid = self.m_rewardBoxId
    }
    local view = Drequire("game.NewWorld.overview.FactionGiveRewardConfirm"):create(param)
    PopupViewController:addPopupView(view)
end

return FactionGiveRewardSelectCell