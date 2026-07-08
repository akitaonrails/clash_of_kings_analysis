-- @Author: haoyanwei
-- @Date:   2020-02-12 11:26:13
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-21 17:01:03
--背包套装中展开的Item
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTListItem = Drequire('game.formationTrain.main.FTListItem')
local FTBagSuitItem = class('FTBagSuitItem', FTListItem)

function FTBagSuitItem:create(  )
	local node = FTBagSuitItem.new()
	CCBLoadFile('FTListItem', node)
	node:initView()
	return node
end

function FTBagSuitItem:refreshItem(data, idx, parentIdx, onClick)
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

function FTBagSuitItem:onClickSelf(  )
	if self.onClick then
		self.onClick(self.idx, self.parentIdx)
	end
end
function FTBagSuitItem:onEnter(  )
	gNotifierCenter:listen(Events.FormationTrainLock, self.onLock, self)--锁定
end

function FTBagSuitItem:onExit(  )
	gNotifierCenter:ignore(Events.FormationTrainLock, self.onLock, self)--锁定
end
return FTBagSuitItem