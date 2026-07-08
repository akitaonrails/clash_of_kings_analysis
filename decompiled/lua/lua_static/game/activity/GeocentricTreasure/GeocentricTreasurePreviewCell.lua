-- @Author:fenghaibin 
-- @Date: 2020-07-31
-- @Description: 地心探宝-抽奖池奖励预览Cell

local superClass = require("game.activity.GoldDigTreasure.GoldDigTreasurePreviewCell")
local GeocentricTreasurePreviewCell = class("GeocentricTreasurePreviewCell", superClass)
local cellWidth = 540
local cellHeight = 150
local iconCellWidth = 80
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function GeocentricTreasurePreviewCell:create(idx, viewSize)
    local ret = GeocentricTreasurePreviewCell.new()
    Drequire("game.activity.GoldDigTreasure.GoldDigTreasurePreviewCell_ui"):create(ret, 0, viewSize)
    ret.ctl = require("game.activity.GeocentricTreasure.GeocentricTreasureMgr").getInstance()
    ret.viewSize = viewSize
    ret:initSize()
    ret:initOffset()
    return ret
end

function GeocentricTreasurePreviewCell:refreshCell(info , idx)
    self.info = info
    local rwdData = self.ctl:getRewards(self.info.lotteryReward)
    local rewardNum = #rwdData
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end
    self.ui.m_bg1:setContentSize(cc.size(self.bg1Size.width, self.bg1Size.height + offset))
    self.ui.m_LvPreviewDes:setPositionY(self.namePosY + offset)

    -- 奖励物品
    self.ui.m_iconNode:removeAllChildren()
    local cellOffset = 20

    for i, reward in pairs(rwdData.data) do
        local itemNode = self:createItemNode(reward)
        local x = iconCellWidth * 0.5 + (i-1) % lineNums * (iconCellWidth + cellOffset)
        local y = self.itemNodeSize.height * 0.5 + offset - math.floor((i - 1)/lineNums) * (iconCellWidth + cellOffset)
        itemNode:setPosition(cc.p(x, y))
        self.ui.m_iconNode:addChild(itemNode)
    end

    self.ui.m_LvPreviewDes:setString(getLang("9461201", math.tonumber(self.info.level) + 1))
end

return GeocentricTreasurePreviewCell