local DragonFireRewardRateCell = class("DragonFireRewardRateCell", function()
    return CCTableViewCell:new()
end)

function DragonFireRewardRateCell:create()
	local view = DragonFireRewardRateCell.new()
    Drequire("game.anniversary11.DragonFire.DragonFireRewardRateCell_ui"):create(view)
    view:initView()
	return view
end

function DragonFireRewardRateCell:initView()
    self.ctrl = require("game.anniversary11.DragonFire.DragonFireController").getInstance()
end

function DragonFireRewardRateCell:refreshCell(info)
    self.m_info = info or {}

    self.ui.m_nodeItem:removeAllChildren()
    local goodsId = tostring(self.m_info.goodsId or "")
    local itemData = {
        type = getRewardType(goodsId),
        value = {
            id = goodsId,
            num = self.m_info.goodsCount,
        },
    }
    local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
    item:refreshCell(itemData)
    item:setAnchorPoint(ccp(0.5, 0.5))
    item:setScale(1.1)
    self.ui.m_nodeItem:addChild(item)

    local nameKey = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", goodsId, "name")
    self.ui.m_lblName:setString(getLang(nameKey))

    self.ui.m_nodeX:removeAllChildren()
    if self.m_info.multiple > 1 then
        local multipleNode = self.ctrl:createMultipleNode(self.m_info.multiple, "left")
        if multipleNode then
            self.ui.m_nodeX:addChild(multipleNode)
        end
    end

    local rate = (tonumber(self.m_info.rate) or 0) * 100
    self.ui.m_lblRate:setString(string.format("%.3f%%", rate))
end

return DragonFireRewardRateCell
