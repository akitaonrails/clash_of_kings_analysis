-- @Author: yanwei
-- @Date: 2021-05-07 15:44:13
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-07 15:44:13
-- 信物奖池概率
local HeroBadgeLuckyDrawRate = class('HeroBadgeLuckyDrawRate', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')

function HeroBadgeLuckyDrawRate:create(poolInfo)
    local view = HeroBadgeLuckyDrawRate.new()
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGemUI_face")
    utils.getExtendClass( "Template_ui" ):create(view,"HeroBadgeLuckyDrawRate.ccbi",0,nil,true,
        {"onClickClose"})
    if view:initView(poolInfo) then
        return view
    end
end

function HeroBadgeLuckyDrawRate:initView(poolInfo)
    registerTouchHandler(self)
    self.m_poolInfo = poolInfo
    self.control = HeroBadgeController:getInstance()
    self.badgeModel = self.control:getBadgeModel()
    self.m_selects = {}
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self, cellTouch = true})
    self.ui.m_labelTitle:setString(getLang('350405'))
    self:refreshView()
    return true
end

function HeroBadgeLuckyDrawRate:refreshView()
    local gacha_pool = self.m_poolInfo.baseConfig.gacha_pool
    self.m_rateList = self.badgeModel:getPoolRateByGachaPool(gacha_pool, self.m_selects)
    Utils.reloadData(self.m_tableView)
end

function HeroBadgeLuckyDrawRate:cellSizeForTable(tab, idx)
    return 540, 50
end

function HeroBadgeLuckyDrawRate:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.hero.badge.HeroBadgeLuckyDrawRateCell'):create()
    end
    cell:refreshCell(self.m_rateList[idx+1], idx, self.m_selects)
    return cell
end

function HeroBadgeLuckyDrawRate:numberOfCellsInTableView()
    return #self.m_rateList
end

function HeroBadgeLuckyDrawRate:tableCellTouched(tab, cell)
    -- 点击cell
    cell:cellTouched()
    self:refreshView()
end

function HeroBadgeLuckyDrawRate:onClickClose()
    self:call('closeSelf')
end

function HeroBadgeLuckyDrawRate:onTouchBegan(x, y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        return true
    end

    return false
end

function HeroBadgeLuckyDrawRate:onTouchMoved(x, y)

end

function HeroBadgeLuckyDrawRate:onTouchEnded(x, y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        self:call("closeSelf")
    end
end

return HeroBadgeLuckyDrawRate