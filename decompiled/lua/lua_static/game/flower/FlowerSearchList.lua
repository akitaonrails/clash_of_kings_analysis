local FlowerSearchList = class("FlowerSearchList", Drequire("game.Spy.PlayerSearchListView"))

function FlowerSearchList:initText()
    --42600013=送出礼物
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("42600013"))
end

function FlowerSearchList:onOkBtnClick()
    if nil == self.select_uid then return end

    local uid = self.select_uid
    local name = self.select_name
    local beauty = 0
    local pic = ""
    local picVer = 1
    local picfraId = ""

    for _, user in ipairs(self.m_data) do
        if user.uid == uid then
            name = user.name
            beauty = user.beautyValue
            pic = user.pic
            picVer = user.picVer
            picfraId = user.picfraId
            break
        end
    end

    self:call("closeSelf")

    local view = Drequire("game.flower.FlowerSendView"):create(uid, name, beauty, pic, picVer, picfraId)
    PopupViewController:addPopupInView(view)
end

return FlowerSearchList