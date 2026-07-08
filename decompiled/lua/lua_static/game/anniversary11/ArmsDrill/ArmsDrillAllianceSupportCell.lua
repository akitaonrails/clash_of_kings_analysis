local ArmsDrillAllianceSupportCell = class("ArmsDrillAllianceSupportCell", function()
    return cc.Layer:create()
end)

function ArmsDrillAllianceSupportCell:create()
	local view = ArmsDrillAllianceSupportCell.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillAllianceSupportCell_ui"):create(view)
    view:initView()
	return view
end

function ArmsDrillAllianceSupportCell:ctor()
    
end

function ArmsDrillAllianceSupportCell:initView()
    self.ctrl = require("game.anniversary11.ArmsDrill.ArmsDrillController").getInstance()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("101313"))
end

function ArmsDrillAllianceSupportCell:refreshCell(info)
    self.m_info = info

    self.ui.m_nodeItem:removeAllChildren()
    local itemData = {
        quiz = 1 ,
        itemId = info.itemId,
        type = 0,
        num = info.itemCount
    }
    local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
    item:refreshCell( itemData)
    item:setAnchorPoint(ccp(0.5, 0.5))
    item:setScale(1.1)
    self.ui.m_nodeItem:addChild(item)

    self.ui.m_nodeHead:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_nodeHead:addChild(head)

    local allname = ""
    local name = info.name or ""
    if info.sid then
        allname = "#"..info.sid
    end
    if not string.isNilOrEmpty(info.abbrName) then
        allname = allname.."("..info.abbrName..")"
    end
    self.ui.m_text1:setString(name)
    self.ui.m_text2:setString(allname)

    self.ui.m_btn:setEnabled(self.ctrl:isCanGetAllianceHelp())
    if self.ui.m_btn:isEnabled() then
        self.ui.m_btn:setEnabled(info.isReceive == "0")
    end
end

function ArmsDrillAllianceSupportCell:onClickBtn()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctrl:reqGetAllianceSupport(self.m_info.uid)
end

return ArmsDrillAllianceSupportCell