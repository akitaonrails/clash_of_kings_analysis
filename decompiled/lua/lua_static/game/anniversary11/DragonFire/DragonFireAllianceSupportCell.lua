local DragonFireAllianceSupportCell = class("DragonFireAllianceSupportCell", function()
    return cc.Layer:create()
end)

function DragonFireAllianceSupportCell:create()
	local view = DragonFireAllianceSupportCell.new()
    Drequire("game.anniversary11.DragonFire.DragonFireAllianceSupportCell_ui"):create(view)
    view:initView()
	return view
end

function DragonFireAllianceSupportCell:initView()
    self.ctrl = require("game.anniversary11.DragonFire.DragonFireController").getInstance()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("101313"))
end

function DragonFireAllianceSupportCell:refreshCell(info)
    self.m_info = info

    self.ui.m_nodeItem:removeAllChildren()
    local itemData = {
        quiz = 1,
        itemId = info.itemId,
        type = 0,
        num = info.itemCount
    }
    local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
    item:refreshCell(itemData)
    item:setAnchorPoint(ccp(0.5, 0.5))
    item:setScale(1.1)
    self.ui.m_nodeItem:addChild(item)

    self.ui.m_nodeHead:removeAllChildren()
    if string.isNilOrEmpty(info.picfraId) then
        local headFrame = CCLoadSprite:createSprite("Common666_lingzhuzhuangbei_bai.png")
        if headFrame then
            CCCommonUtilsForLua:call("setSpriteMaxSize", headFrame, 65, true)
            self.ui.m_nodeHead:addChild(headFrame)
        end
    end
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_nodeHead:addChild(head)

    local allname = ""
    local name = info.name or ""
    if info.sid then
        allname = "#" .. info.sid
    end
    if not string.isNilOrEmpty(info.abbrName) then
        allname = allname .. "(" .. info.abbrName .. ")"
        name = "(" .. info.abbrName .. ")" .. name
    end
    self.ui.m_text1:setString(name)
    if self.ui.m_text2 then
        self.ui.m_text2:setString(allname)
    end

    local isReceived = tostring(info.isReceive or "") ~= "0"
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, isReceived and getLang("101312") or getLang("101313"))
    self.ui.m_btn:setEnabled(self.ctrl:isCanGetAllianceHelp())
    if self.ui.m_btn:isEnabled() then
        self.ui.m_btn:setEnabled(not isReceived)
    end
end

function DragonFireAllianceSupportCell:onClickBtn()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctrl:reqGetAllianceSupport(self.m_info.uid)
end

return DragonFireAllianceSupportCell
