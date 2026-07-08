local ArmsDrillRewardLogViewCell = class("ArmsDrillRewardLogViewCell", function()
    return cc.Layer:create()
end)

function ArmsDrillRewardLogViewCell:create()
	local view = ArmsDrillRewardLogViewCell.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillRewardLogViewCell_ui"):create(view)
    view:initView()
	return view
end

function ArmsDrillRewardLogViewCell:ctor()
    
end

function ArmsDrillRewardLogViewCell:initView()
    self.ctrl = require("game.anniversary11.ArmsDrill.ArmsDrillController").getInstance()
end

function ArmsDrillRewardLogViewCell:refreshCell(info)
    self.m_info = info

    self.ui.m_nodeItemIcon:removeAllChildren()
    local itemData = info
    local itemId = info.itemId
    if itemData.itemId then
        itemData = {
            quiz = 1 ,
            itemId = info.itemId,
            type = 0,
            num = info.itemCount
        }
    else
        itemId = info.value.id
    end
    local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
    item:refreshCell(itemData)
    item:setAnchorPoint(ccp(0.5, 0.5))
    item:setScale(1.1)
    self.ui.m_nodeItemIcon:addChild(item)

    local _name = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", itemId, "name")
    if _name == "" then
        _name = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", itemId, "name")
    end
    self.ui.m_labelName:setString(getLang(_name))
end

return ArmsDrillRewardLogViewCell