-- @Author:fenghaibin 
-- @Date: 2019-11-29
-- @Description: 黄金探宝-抽奖池奖励预览

local GoldDigTreasurePreview = class("GoldDigTreasurePreview", PopupBaseView)

function GoldDigTreasurePreview:create(data)
    local view = GoldDigTreasurePreview.new()
    Drequire("game.activity.GoldDigTreasure.GoldDigTreasurePreview_ui"):create(view, 0)
    view.ctl = require("game.activity.GoldDigTreasure.GoldDigTreasureController").getInstance()
    if view:initView(data) then 
    	return view 
    end
end

function GoldDigTreasurePreview:initView(data)
    self.m_data = data
    self:registerTouchFuncs()
    local tv = tolua.cast(self.ui.m_contentTable, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(view, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    if self.m_data then 
        self.ui:setTableViewDataSource("m_contentTable", self.m_data.levelConfigArray)
    end    
    return true
end

function GoldDigTreasurePreview:onClickBtnClose( )
    PopupViewController:call("removePopupView", self)
end

function GoldDigTreasurePreview:cellSizeForTable(tab, idx)
    local index = idx + 1
    if not self.m_data.levelConfigArray[index] then return end
    local width, height = 535, 150
    local rwdData = self.ctl:getRewards(self.m_data.levelConfigArray[index].lotteryReward)
    local rewardNum = #rwdData.data
    local raw_num = math.ceil( rewardNum / 5 - 1 )

    height = height + 100 * raw_num
    return width, height
    -- return 535, 250
end

function GoldDigTreasurePreview:tableCellAtIndex(tab, idx)
    local index = idx + 1
    if not self.m_data.levelConfigArray[index] then return end
    local width, height = 535, 150
    local rwdData = self.ctl:getRewards(self.m_data.levelConfigArray[index].lotteryReward)
    local rewardNum = #rwdData.data
    local raw_num = math.ceil( rewardNum / 5 - 1 )

    height = height + 100 * raw_num
    local cell = Drequire("game.activity.GoldDigTreasure.GoldDigTreasurePreviewCell"):create(index,{width=width, height=height})
    cell:refreshCell(self.m_data.levelConfigArray[index], index)
    return cell
end

function GoldDigTreasurePreview:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function GoldDigTreasurePreview:onTouchMoved(x, y)

end

function GoldDigTreasurePreview:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        PopupViewController:call("removePopupView", self)
    end
end

return GoldDigTreasurePreview