-- @Author:fenghaibin 
-- @Date: 2021-03-25
-- @Description: 点石成金 回收

local GoldenTouchRecycle = class("GoldenTouchRecycle", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local nodePosTbl = {
    {-210, 75}, {-105, 75}, {0, 75}, {105, 75}, {210, 75},
    {-210, -50}, {-105, -50}, {0, -50}, {105, -50}, {210, -50},
}
local nodeRecyclePosTbl = {
    {-100, 50}, {0, 50}, {100, 50}, {-150, -50}, {-50, -50},
    {50, -50}, {150, -50}, {-50, 150}, {50, 150}, {0, 250},
}
function GoldenTouchRecycle:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenTouchRecycle.ccbi",0,viewSize,true,
    {'onBtnOneKey','onBtnCancel','onBtnRecycle'})
    self.m_parentIns = params.parentIns
    self:initView()
end

function GoldenTouchRecycle:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.GoldenTouch.GoldenTouchMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function GoldenTouchRecycle:initView()
    registerTouchHandler(self)
    self:getMgrIns():getEvent('refreshRecycleView'):add(self.updateView, self)
    self.m_useEvent = utils.getEventClass():create()
    self.m_useEvent:add(self.onUseItem, self)
    self.m_isSelect = true
    self.ui.m_recycleDes:setString(getLang('52145676'))
	local btns = {
		{self.ui.m_btnCancel, getLang('108532') },      --108532=取消
        {self.ui.m_btnRecycle, getLang('52145673') },   --52145673=获取积分
        {self.ui.m_btnOneKey, getLang('52145677') },    --52145677=一键放入
	}
	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
    self:getMgrIns():reqRecycleInfo()
end

function GoldenTouchRecycle:onCleanup()
    self:getMgrIns():getEvent('refreshRecycleView'):remove(self.updateView,self)
    self.m_useEvent:remove(self.onUseItem, self)
end

function GoldenTouchRecycle:updateView(data)
    if table.isNilOrEmpty(data) then
        return 
    end
    self.m_data = data
    self.m_curGrade = 0
    self.m_maxGrade = atoi(self.m_data.maxGrade) - atoi(self.m_data.nowGrade)
    local allItemData = string.splitNSep(data.goodsGrade, '|;')
    self.m_allItemData = allItemData
    self:refreshTableData(allItemData)
    self:updateGrade()
    self:onBtnCancel()
end

function GoldenTouchRecycle:updateGrade()
    -- local _score = table.concat({self.m_curGrade, '/', self.m_maxGrade})
    -- self.ui.m_scoreTxt:setString(_score)
    self.ui.m_scoreTxt:setString(getLang('52145675', self.m_curGrade, self.m_maxGrade))
end

function GoldenTouchRecycle:refreshTableData(itemDatas)
    self.ui.m_contentTable:removeAllChildren()
    if table.isNilOrEmpty(itemDatas) then
        self.ui.m_contentTable:setVisible(false)
    end
    local cellListData = {}
    local cellTbl = {}
    local itemGradeTbl = self.m_itemGradeTbl or {}
    local cellIdx = 1
    for k,v in ipairs(itemDatas) do
        local id = v[1]
        local grade = v[2]
        local num = self:getMgrIns():getItemCount(v[1]) 
        -- local num = 0
        if cellIdx > #nodePosTbl then
            break
        end
        -- if num > 0 then
            local nodeData = {
                cellIndex = cellIdx,
                itemId = id,
                itemNum = num,
                oneGrade = tonumber(grade),
                inRecycleNum = 0,
                parentIns = self,
            }
            local _cell = Drequire('game.activity.GoldenTouch.GoldenTouchRecycleCell'):create()
            local pos = nodePosTbl[cellIdx]
            _cell:setPosition(ccp(pos[1],pos[2]))
            _cell:refreshCell(nodeData, k)
            self.ui.m_contentTable:addChild(_cell)
            table.insert(cellTbl, _cell)
            cellListData[id] = nodeData
            itemGradeTbl[id] = grade
            cellIdx = cellIdx + 1
        -- end
    end
    self.m_cellListData = cellListData
    self.m_cellTbl = cellTbl
    self.m_itemGradeTbl = itemGradeTbl
end

function GoldenTouchRecycle:onSwitchChanged(isSelect)
    self.m_isSelect = isSelect
    if not isSelect then
        return
    end
end

function GoldenTouchRecycle:refreshRecycleData(itemDatas)
    if table.isNilOrEmpty(itemDatas) then
        self.ui.m_contentTable:setVisible(false)
    end
end

function GoldenTouchRecycle:onTouchBegan(x, y)
    return true
end

function GoldenTouchRecycle:onTouchMoved(x, y)
    if self.m_beginMove then
        local pos = self.ui.m_baseNode:convertToNodeSpace(cc.p(x, y))
        self.ui.m_moveNode:setPosition(pos)
    end
end

function GoldenTouchRecycle:onTouchEnded(x, y)
    if self.m_beginMove then
        self.m_beginMove = false
        self.ui.m_moveNode:removeAllChildren()
        self.ui.m_moveNode:setPosition(ccp(0,0))
    end
end

function GoldenTouchRecycle:makeMoveNode(id, num, pos)
    self.ui.m_baseNode:setPosition(pos)
    self.ui.m_contentTable:setBounceable(false)
    local goods_icon = utils.makeGoodsIcon(id,num,nil,{"icon_kuang.png",
    50,1,{cc.c3b(255, 255, 255),20} })
    goods_icon.m_nameTxt:setVisible(false)
    self.ui.m_moveNode:removeAllChildren()
    self.ui.m_moveNode:addChild(goods_icon)
end

function GoldenTouchRecycle:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.GoldenTouch.GoldenTouchRecycleCell", 
		cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 
        6, "GoldenTouchRecycleCell")
end

function GoldenTouchRecycle:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function GoldenTouchRecycle:onDragItem(tbl)
    local idx = tbl.idx
    local itemId = tbl.itemId
    local itemNum = tbl.num
    local offsetX = self.ui.m_contentTable:getContentOffset().x
    local posX = -offsetX + (idx + 1) * 100 - 30
    local posY = self.ui.m_nodeDown1:getPositionY() + 50
    self:makeMoveNode(itemId, itemNum, ccp(posX, posY))
    self.m_beginMove = true
end

function GoldenTouchRecycle:onUseItem(tbl)
    local item_id = tbl.itemId
    local item_num = tbl.num

    local grade = self.m_itemGradeTbl[item_id]
    self.m_curGrade = self.m_curGrade + item_num * grade
    self:updateGrade()
    
    local cellData = self.m_cellListData[item_id]
    local cellNode = self.m_cellTbl[cellData.cellIndex]
    cellData.inRecycleNum = cellData.inRecycleNum + item_num
    cellNode:refreshCell(cellData)

    local recycleDataTbl =  self.m_recycleDataTbl or {}
    local recycleNodeTbl =  self.m_recycleNodeTbl or {}
    local ori_data = recycleDataTbl[item_id]
    if not table.isNilOrEmpty(ori_data) then
        local _node = recycleNodeTbl[ori_data.index]
        local ori_data = recycleDataTbl[item_id]
        ori_data.num = ori_data.num + item_num
        _node:refresh(ori_data)
    else
        local node_idx = #recycleNodeTbl + 1
        local pos = nodeRecyclePosTbl[node_idx]
        local tmpData = {
            id = item_id,
            num = item_num,
            index = node_idx,
        }
        local _node = Drequire('game.activity.GoldenTouch.GoldenTouchRecycleNode'):create()
        local pos = nodeRecyclePosTbl[node_idx]
        _node:setPosition(ccp(pos[1],pos[2]))
        _node:refresh(tmpData)
        self.ui.m_iconNode:addChild(_node)
        table.insert(recycleNodeTbl, _node)
        recycleDataTbl[item_id] = tmpData
    end
    self.m_recycleDataTbl = recycleDataTbl
    self.m_recycleNodeTbl = recycleNodeTbl
end

function GoldenTouchRecycle:onBtnOneKey()
    if table.isNilOrEmpty(self.m_cellTbl) 
    or self.m_curGrade == self.m_maxGrade then
        return 
    end 
    for k, v in pairs(self.m_cellTbl) do
        local item_id = v:getItemId()
        local cell_data = self.m_cellListData[item_id]
        local grade = self.m_itemGradeTbl[item_id]
        local use_num = self:getCanUseNum( item_id, grade, cell_data.inRecycleNum )
        if use_num > 0 then
            self:onUseItem({ itemId = item_id , num = use_num})
        end
        if self.m_curGrade == self.m_maxGrade then
            break
        end
    end
end

function GoldenTouchRecycle:getCanUseNum(item_id, item_grade, in_recycle_num)
    local grade = item_grade
    local max_num = math.floor((self.m_maxGrade - self.m_curGrade) / tonumber(grade))
    local cur_num = self:getMgrIns():getItemCount(item_id) - in_recycle_num
    return max_num > cur_num and cur_num or max_num
end

function GoldenTouchRecycle:onBtnCancel()
    self.ui.m_iconNode:removeAllChildren()
    self.m_recycleDataTbl = nil
    self.m_recycleNodeTbl = nil
    self.m_curGrade = 0
    self:refreshTableData(self.m_allItemData)
    self:updateGrade()
end

function GoldenTouchRecycle:onBtnRecycle(pSender)
	if utils.delayClickBtn( pSender, 0.5, true ) then
		return
	end
    local recycle_str = self:parseRecycleToStr()
    if not string.isNilOrEmpty(recycle_str) then
        self:getMgrIns():reqRecycle(recycle_str)
    end
end

function GoldenTouchRecycle:parseRecycleToStr()
    local recycleDataTbl = self.m_recycleDataTbl
    if table.isNilOrEmpty(recycleDataTbl) then
        return
    end
    local recycle_str = ''
    for _,v in pairs(recycleDataTbl) do
        local item_id = v.id
        local item_num = v.num
        local temp_str = table.concat({item_id, ';', item_num})
        if string.isNilOrEmpty(recycle_str) then
            recycle_str = temp_str
        else
            recycle_str = table.concat({recycle_str, '|', temp_str})
        end
    end
    return recycle_str
end

return GoldenTouchRecycle