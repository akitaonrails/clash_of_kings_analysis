-- @Author: yanwei
-- @Date: 2022-02-23 16:55:37
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-23 16:55:37
-- 更换兵种
local DungeonSoldierSelect = class('DungeonSoldierSelect', PopupBaseView)
local DungeonSoldierCell = class('DungeonSoldier', cc.TableViewCell)

function DungeonSoldierSelect:create(tpe)
    local view = DungeonSoldierSelect.new()
    utils.getExtendClass( "Template_ui" ):create(view,"DungeonSoldierSelect.ccbi",1,nil,true,
        {})
    if view:initView(tpe) then
        return view
    end
end

function DungeonSoldierSelect:initView(tpe)
    registerTouchHandler(self)
    self.control = DungeonController:getInstance()
    self.dungeonModel = self.control:getDungeonModel()
    self.m_selectIdx = tpe
    self.m_dataList = self.dungeonModel:getSoldierList()
    self.m_cells = nil
    self:updateView()

    self.ui.m_labelTitle:setString(getLang('52441238'))
    return true
end

function DungeonSoldierSelect:initCells()
    local startX = 0
    self.m_cells = {}
    for i,v in ipairs(self.m_dataList) do
        local cell = DungeonSoldierCell:create()
        self.ui.m_nodeList:addChild(cell)
        cell:setPositionX(startX)
        cell:setParentView(self)
        startX = startX + cell:getContentSize().width
        table.insert(self.m_cells, cell)
    end
end

function DungeonSoldierSelect:updateView()
    -- body
    if not self.m_cells then
        self:initCells()
    end
    for i,v in ipairs(self.m_dataList) do
        local cell = self.m_cells[i]
        cell:refreshCell(v, i, self.m_selectIdx)
    end
end

function DungeonSoldierSelect:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function DungeonSoldierSelect:onTouchMoved(x, y)
end

function DungeonSoldierSelect:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self:onClickClose()
    end
end

function DungeonSoldierSelect:onClickCell(idx)
    -- 点击cell
    self:onClickClose() 
end

function DungeonSoldierSelect:onClickClose()
    self:call('closeSelf')
end

function DungeonSoldierSelect:onEnter()
    gNotifierCenter:listen(Events.DungeonSoldierSelect, self.onClickCell, self)
end

function DungeonSoldierSelect:onExit()
    gNotifierCenter:ignore(Events.DungeonSoldierSelect, self.onClickCell, self)
end



--------------DungeonSoldierCell-------------

function DungeonSoldierCell:create()
    local cell = DungeonSoldierCell.new()
    CCBLoadFile('DungeonSoldierCell', cell)
    cell:initCell()
    return cell
end

function DungeonSoldierCell:initCell()
    self.m_lblSelect:setString(getLang('52226949'))--52226949=当前选择
end

function DungeonSoldierCell:setParentView(view)
    -- body
    self.m_parentView = view
end

function DungeonSoldierCell:refreshCell(info, idx, selIdx)
    -- body
    self.m_info = info
    self.m_selectIdx = selIdx
    local isSel = info.type == selIdx
    self.m_btnSelect:setEnabled(not isSel)
    self.m_nodeSel:setVisible(isSel)
    self.m_sprSoldier:setSpriteFrame(CCLoadSprite:call("loadResource", info.icon..".png"))
    self.m_lblSoldier:setString(getLang(info.name))
end

function DungeonSoldierCell:onClickSelect()
    gNotifierCenter:trigger(Events.DungeonSoldierSelect, self.m_info.type)
end

return DungeonSoldierSelect