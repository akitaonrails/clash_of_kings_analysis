-- @Author: haoyanwei
-- @Date:   2020-02-11 15:22:32
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-02-11 15:40:59
local ItemBase = Drequire('game.formationTrain.new.FTListItemBase')
local FTBagItem = class('FTBagItem', ItemBase)

function FTBagItem:create(  )
	local node = FTBagItem.new()
	CCBLoadFile('FTListItemBase', node)
	node.ClickEvent = Events.FTBagItemSelect
	node:initView()
	return node
end

function FTBagItem:refreshItem( dataPos , data)
	ItemBase.refreshItem(self, dataPos, data)
	if self.data then
		self:setFTNew(self.m_stateNew, self.data.new)
		self:updateCollect()
	end
end

function FTBagItem:updateCollect()
	local collect = self.data.collect
	collect = tonumber(collect) or 0
	self.m_stateCollect:setVisible(collect == 1)
end

function FTBagItem:onClickSelf(  )
	ItemBase.onClickSelf(self)
	self.bagModel:setNewState(self.data, false)
	self:setFTNew(self.m_stateNew, self.data.new)
end

function FTBagItem:onCollect(uuid)
	if self.data and self.data.uuid == uuid then
		self:updateCollect()
	end
end

function FTBagItem:onEnter(  )
	ItemBase.onEnter(self)
	gNotifierCenter:listen(Events.FormationTrainCollect, self.onCollect, self)--收藏
end

return FTBagItem