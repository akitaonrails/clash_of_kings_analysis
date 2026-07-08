-- @Author: haoyanwei
-- @Date:   2021-01-04 15:31:55
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-04 15:34:27
--背包套装中展开的Item
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTListItem = Drequire('game.formationTrain.new.FTListItemBase')
local FTNewSuitItem = class('FTNewSuitItem', FTListItem)

function FTNewSuitItem:create(  )
	local node = FTNewSuitItem.new()
	CCBLoadFile('FTListItemBase', node)
	node:initView()
	return node
end

function FTNewSuitItem:refreshItem(data, idx, parentIdx, onClick)
	--刷新数据
	self.idx = idx
	self.parentIdx = parentIdx
	self.data = data
	self.onClick = onClick
	if not data then
		self:setVisible(false)
		return
	end
	self:setVisible(true)
	self:setNormalPros({
		icon = self.m_icon, 
		bg = self.m_kuang_bg, 
		name_pos = self.m_name,
		lock = self.m_sprLock,
		wear = self.m_sprWear,
		pros = self.m_prosNode,
	}, data)
	local baseConfig = data.baseConfig
	local quality = baseConfig.quality -- 品质
	self:setNameColor(self.m_name, quality)
	--最高的标志
	-- local haveMax = self.bagModel:checkHaveMaxExtEffect(data)
	self.m_sprMax:setVisible(false)
	
	self:updateIcon()
end

function FTNewSuitItem:onClickSelf(  )
	if self.onClick then
		self.onClick(self.idx, self.parentIdx)
	end
end
function FTNewSuitItem:onEnter(  )
	gNotifierCenter:listen(Events.FormationTrainLock, self.onLock, self)--锁定
end

function FTNewSuitItem:onExit(  )
	gNotifierCenter:ignore(Events.FormationTrainLock, self.onLock, self)--锁定
end
return FTNewSuitItem