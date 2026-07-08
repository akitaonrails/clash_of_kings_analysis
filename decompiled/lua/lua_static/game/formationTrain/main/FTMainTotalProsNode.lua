-- @Author: yanwei
-- @Date:   2020-01-02 16:37:04
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-06-11 12:28:17
-- 阵法主界面底部 属性总览 阵法组合
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTMainTotalProsNode = class("FTMainTotalProsNode",cc.Node)
function FTMainTotalProsNode:create(bottomSize)
    local node = FTMainTotalProsNode.new()
    Drequire("game.formationTrain.main.FTMainTotalProsNode_ui"):create(node,0, bottomSize)
	if node:initView() then
		return node
	end
end

function FTMainTotalProsNode:initView(  )
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self._idx = 1 --标记选中哪一个标签

	local tv = tolua.cast(self.ui.m_pTableView2, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_FOR_INDEX)
    tv:registerScriptHandler(function(tab, idx) 
        return self:tableCellAtIndex(view, idx) end, 
        cc.TABLECELL_SIZE_AT_INDEX)  
    tv:registerScriptHandler(function(tab, idx) 
        return self:view2CellSizeForTable(view, idx) end, 
        cc.TABLECELL_SIZE_FOR_INDEX)  

	return true
end

function FTMainTotalProsNode:view2CellSizeForTable(tab, idx)
    local index = idx + 1
    local width, height = 640, 112
	local suitList = self.suitDatas[index]
    if not table.isNilOrEmpty( suitList ) then
        height = height + 56 * (#suitList - 1)
    end
    return width, height
end

function FTMainTotalProsNode:tableCellAtIndex(tab, idx)
    local index = idx + 1
    local width, height = self:view2CellSizeForTable(tab, idx)
    local cell = Drequire("game.formationTrain.main.FTMainTotalProsSCell"):create({width=width, height=height})
    cell:refreshCell(self.suitDatas[index], idx)
    return cell
end

function FTMainTotalProsNode:refreshView( pageData )
	self.pageData = pageData
	self.totalDatas = self.bagModel:getPageEffects(pageData)
	self.suitDatas = self.bagModel:getPageCombEffect(pageData)
	-- dump(self.suitDatas, "suitData---");

	self:updateUI()
end

function FTMainTotalProsNode:updateUI(  )
	if self._idx == 1 then
		self:updateTotal()
		self.ui.m_btnTotal:setEnabled(false)
		self.ui.m_btnSuit:setEnabled(true)
		self.ui.m_nodeTotal:setVisible(true)
		self.ui.m_nodeSuit:setVisible(false)
	else
		self:updateSuit()
		self.ui.m_btnTotal:setEnabled(true)
		self.ui.m_btnSuit:setEnabled(false)
		self.ui.m_nodeTotal:setVisible(false)
		self.ui.m_nodeSuit:setVisible(true)
	end
end

function FTMainTotalProsNode:updateTotal(  )
	--刷新属性总览
	self.ui:setTableViewDataSource('m_pTableView1', self.totalDatas)
end

function FTMainTotalProsNode:updateSuit(  )
	--刷新套装属性
	self.ui:setTableViewDataSource('m_pTableView2', self.suitDatas)
end

function FTMainTotalProsNode:onClickTotal(  )
	--点击属性总览
	self._idx = 1
	self:updateUI()
end

function FTMainTotalProsNode:onClickSuit(  )
	--点击阵法组合
	self._idx = 2
	self:updateUI()
end
	

function FTMainTotalProsNode:onEnter()
end

function FTMainTotalProsNode:onExit()
end

return FTMainTotalProsNode