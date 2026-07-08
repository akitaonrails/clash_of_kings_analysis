-- @Author: yanwei
-- @Date: 2022-02-28 10:53:27
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-28 10:53:27
-- 圣器套装
local RelicSuitView = class('RelicSuitView', cc.Node)
local RelicSuitCell = class('RelicSuitCell', CCTableViewCell)
local RelicSuitItem = class('RelicSuitItem', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
local RelicBase = Drequire('game.NightCity.relic.RelicBase')

function RelicSuitView:create(conSize)
    local view = RelicSuitView.new()
    CCBLoadFile('RelicSuitView', view, conSize)
    view:initView()
    return view
end

function RelicSuitView:initView()
    -- body
    registerNodeEventHandler(self)
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})
end

function RelicSuitView:updateView()
    -- body
    self.m_dataList = self.relicModel:getRelicSuitList()
    Utils.reloadData(self.m_tableView)
end

function RelicSuitView:cellSizeForTable(tab, idx)
    -- body
    return 640, 230
end

function RelicSuitView:tableCellAtIndex(tab, idx)
    if idx+1 > #self.m_dataList then
        return nil
    end
    local cell = tab:dequeueCell()
    if not cell then
        cell = RelicSuitCell:create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)

    return cell
end

function RelicSuitView:numberOfCellsInTableView(tab)
    return #self.m_dataList
end

function RelicSuitView:onEnter()
    -- body
end

function RelicSuitView:onExit()
    -- body
end

-----------------RelicSuitCell-----------

function RelicSuitCell:create()
    local view = RelicSuitCell.new()
    CCBLoadFile('RelicSuitCell', view)
    view:initView()
    return view
end

function RelicSuitCell:initView()
    self.m_items = {}
    local width = 420
    local cellWidth = 120
    local space = (width-cellWidth*4)/3
    local startX = cellWidth/2
    for i = 1, 4 do
        local item = RelicSuitItem:create()
        self.m_nodeItems:addChild(item)
        item:setPositionX(startX)
        startX = startX+cellWidth+space
        table.insert(self.m_items, item)
    end
    --52376394 套装效果
    CCCommonUtilsForLua:setButtonTitle(self.m_btnDetail, getLang('52376394'))
    self.m_btnDetail:setSwallowsTouches(false)
end

function RelicSuitCell:refreshCell(info, idx)
    -- body
    self.m_info = info
    self.m_lblTitle:setString(getLang(info.name))
    local relics = info.relics
    for i = 1, 4 do
        local item = self.m_items[i]
        local data = relics[i]
        item:setVisible(not not data)
        if data then
            item:refreshItem(data, i)
        end
    end
    -- 激活
    local isActive = info.active
    local color = cc.c3b(255,42,42)
    local dialog = '52376396'--52376396=未激活
    if isActive then
        color = cc.c3b(86,250,59)
        dialog = '52376395'--52376395=已激活
    end
    self.m_lblActive:setColor(color)
    self.m_lblActive:setString(getLang(dialog))
end

function RelicSuitCell:onClickDetail()
    -- 效果
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local RelicSuitDetailView = Drequire('game.NightCity.relic.view.RelicSuitDetailView')
    local view = RelicSuitDetailView:create(self.m_info)
    PopupViewController:addPopupView(view)
end

-----------RelicSuitItem---------
function RelicSuitItem:create()
    local view = RelicSuitItem.new()
    CCBLoadFile('RelicSuitItem', view)
    view:initView()
    return view
end

function RelicSuitItem:initView()
    -- body
    self.m_btnRelic:setSwallowsTouches(false)
end

function RelicSuitItem:refreshItem(info, idx)
    -- body
    self.m_info = info
    local baseConfig = info.baseConfig
    local relicObj = info.relicObj
    self.m_mask:setVisible(not relicObj)
    self.m_nodeStar:setVisible(not not relicObj)
    if relicObj then
        --获得
        RelicBase:setRelicUI({
            color = self.m_sprColor,
            icon = self.m_sprIcon,
            star = {node=self.m_nodeStar}
        }, relicObj)
    else
        RelicBase:setRelicBaseUI({
            color = self.m_sprColor,
            icon = self.m_sprIcon,
        }, baseConfig)
    end
end

function RelicSuitItem:onClickRelic()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.relic.view.RelicDetailView'):create(self.m_info.relicId)
    PopupViewController:addPopupView(view)
    view:updateBottom({state = 'upStar'})
end

return RelicSuitView