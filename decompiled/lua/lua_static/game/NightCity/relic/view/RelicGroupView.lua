-- @Author: yanwei
-- @Date: 2022-02-28 10:53:04
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-28 10:53:04
-- 圣器图鉴
local RelicGroupView = class('RelicGroupView', cc.Node)
local RelicGroupCell = class('RelicGroupCell', CCTableViewCell)
local RelicGroupItem = class('RelicGroupItem', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
local RelicBase = Drequire('game.NightCity.relic.RelicBase')

function RelicGroupView:create(conSize)
    local view = RelicGroupView.new()
    CCBLoadFile('RelicGroupView', view, conSize)
    view:initView()
    return view
end

function RelicGroupView:initView()
    registerNodeEventHandler(self)
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})
end

function RelicGroupView:updateView()
    -- 刷新界面
    self.m_dataList = self.relicModel:getRelicGroupList()
    Utils.reloadData(self.m_tableView)
end

function RelicGroupView:cellSizeForTable(tab, idx)
    -- body
    local data = self.m_dataList[idx+1]
    if data.title then
        return 640, 72
    else
        return 640, 126
    end
end

function RelicGroupView:tableCellAtIndex(tab, idx)
    if idx+1 > #self.m_dataList then
        return nil
    end
    local cell = tab:dequeueCell()
    if not cell then
        cell = RelicGroupCell:create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)

    return cell
end

function RelicGroupView:numberOfCellsInTableView(tab)
    return #self.m_dataList
end

function RelicGroupView:onChangeRelic()
    -- 圣器被修改
    self:updateView()
end

function RelicGroupView:onEnter()
    -- body
    gNotifierCenter:listen(Events.RelicChangeRelic, self.onChangeRelic, self)
end

function RelicGroupView:onExit()
    -- body
    gNotifierCenter:ignoreScope(self)
end

--------RelicGroupCell--------

function RelicGroupCell:create()
    local view = RelicGroupCell.new()
    CCBLoadFile('RelicGroupCell', view)
    view:initView()
    return view
end

function RelicGroupCell:initView()
    self.m_items = {}
    local startX = 80
    local cellWidth = 120
    local space = (640-startX*2-cellWidth*4)/3

    local x = startX+cellWidth/2
    for i = 1, 4 do
        local item = RelicGroupItem:create()
        self.m_nodeItems:addChild(item)
        item:setPosition(cc.p(x, 60))
        table.insert(self.m_items, item)
        x = x+space+cellWidth
    end
end

function RelicGroupCell:refreshCell(info, idx)
    -- body
    local title = info.title
    self.m_nodeTitle:setVisible(title)
    self.m_nodeItems:setVisible(not title)
    local unlock = info.unlock
    if title then
        local dialog = getLang(info.groupConfig.name)
        local color = cc.WHITE
        if not unlock then
            local task = info.task
            --52145738=未解锁
            dialog = table.concat({getLang('52145738'), '(', task.dialog, ')'}, '')
            color = cc.c3b(141, 208, 255)
        end
        
        self.m_lblTitle:setString(dialog)
        self.m_lblTitle:setColor(color)
    else
        local maxLen = 4
        local list = info.list
        for i = 1, maxLen do
            local item = self.m_items[i]
            local data = list[i]
            item:setVisible(not not data)
            if data then
                item:refreshItem(data, i)
            end
        end
    end
end

--------------RelicGroupItem-----------
function RelicGroupItem:create()
    local view = RelicGroupItem.new()
    CCBLoadFile('RelicGroupItem', view)
    view:initView()
    return view
end

function RelicGroupItem:initView()
    self.m_btnRelic:setSwallowsTouches(false)
end

function RelicGroupItem:refreshItem(info, idx)
    -- body
    self.m_info = info
    local baseConfig = info.baseConfig
    self.m_relicId = baseConfig.id
    local relicObj = info.relicObj
    local unlock = info.unlock
    self.m_mask:setVisible(true)
    if unlock then
        --解锁
        if relicObj then
            --拥有
            self.m_mask:setVisible(false)
        else
            --未拥有
        end
    else
        --未解锁
    end
    if relicObj then
        --未获得
        self.m_nodeStar:setVisible(true)
        RelicBase:setRelicUI({
            color = self.m_sprColor,
            icon = self.m_sprIcon,
            star = {node = self.m_nodeStar}
        }, relicObj)
    else
        self.m_nodeStar:setVisible(false)
        RelicBase:setRelicBaseUI({
            color = self.m_sprColor,
            icon = self.m_sprIcon,
        }, baseConfig)
    end
end

function RelicGroupItem:onClickRelic()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.relic.view.RelicDetailView'):create(self.m_relicId)
    PopupViewController:addPopupView(view)
    view:updateBottom({state = 'upStar'})
end

return RelicGroupView