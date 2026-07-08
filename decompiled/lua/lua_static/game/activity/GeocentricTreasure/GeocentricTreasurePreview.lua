-- @Author:fenghaibin 
-- @Date: 2020-07-31
-- @Description: 地心探宝-抽奖池奖励预览

local superClass = require("game.activity.GoldDigTreasure.GoldDigTreasurePreview")
local GeocentricTreasurePreview = class("GeocentricTreasurePreview", superClass)

function GeocentricTreasurePreview:create(data)
    local view = GeocentricTreasurePreview.new()
    Drequire("game.activity.GeocentricTreasure.GeocentricTreasurePreview_ui"):create(view, 0)
    view.ctl = require("game.activity.GeocentricTreasure.GeocentricTreasureMgr").getInstance()
    if view:initView(data) then 
    	return view 
    end
end

function GeocentricTreasurePreview:tableCellAtIndex(tab, idx)
    local index = idx + 1
    if not self.m_data.levelConfigArray[index] then return end
    local width, height = 535, 150
    local rwdData = self.ctl:getRewards(self.m_data.levelConfigArray[index].lotteryReward)
    local rewardNum = #rwdData.data
    local raw_num = math.ceil( rewardNum / 5 - 1 )

    height = height + 100 * raw_num
    local cell = Drequire("game.activity.GeocentricTreasure.GeocentricTreasurePreviewCell"):create(index,{width=width, height=height})
    cell:refreshCell(self.m_data.levelConfigArray[index], index)
    return cell
end

return GeocentricTreasurePreview