-- @Author: yanwei
-- @Date:   2020-01-07 18:32:21
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-21 17:00:19
-- 阵法列表item
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTListItem = class('FTListItem', cc.Node, FTIconBase)

function FTListItem:create(  )
	local node = FTListItem.new()
	CCBLoadFile('FTListItem', node)
	node.ClickEvent = Events.FTListItemSelect --点击自己的事件
	node:initView()
	return node
end

function FTListItem:initView(  )
	self.dataPos = nil
	self.m_btn:setSwallowsTouches(false)
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.control = FormationTrainCtr:getInstance()
    self.bagModel = self.control:getBagModel()
end

function FTListItem:refreshItem( dataPos , data)
	--刷新数据
	self.dataPos = dataPos
	self.data = data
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
	--最高的标志（暂时隐藏掉最高值）
	-- local haveMax = self.bagModel:checkHaveMaxExtEffect(data)
	self.m_sprMax:setVisible(false)
	
	self:setState()
	self:updateIcon()
end

function FTListItem:updateIcon(  )
	-- 刷新图标的位置
	local config = {
		{ui = self.m_sprLock, width = 40},
		{ui = self.m_sprWear, width = 22},
		{ui = self.m_sprMax, width = 30}
	}
	local shows = {}
	local t_width = 0
	for i,v in ipairs(config) do
		if v.ui:isVisible() then
			table.insert(shows, v)
			t_width = t_width+v.width
		end
	end
	self.m_nodeState:setVisible(#shows>0)
	local posx = -t_width/2
	for i,v in ipairs(shows) do
		v.ui:setPositionX(posx+v.width/2)
		posx = posx+v.width
	end
end

function FTListItem:setState( clickPos )
	--选中状态的判断
end

function FTListItem:onClickItem( dataPos )
	self:setState(dataPos)
end

function FTListItem:onClickSelf(  )
	gNotifierCenter:trigger(self.ClickEvent, self.dataPos)
end

function FTListItem:onLock( uuid )
	-- 锁定或上锁
	if not self.data then
		return
	end
	if uuid == self.data.uuid then
		self:setFTLock(self.m_sprLock, self.data.lock)
	end
end

function FTListItem:onEnter(  )
	gNotifierCenter:listen(self.ClickEvent, self.onClickItem, self) --选择某一个Item
	gNotifierCenter:listen(Events.FormationTrainLock, self.onLock, self)--锁定
end

function FTListItem:onExit(  )
	gNotifierCenter:ignore(self.ClickEvent, self.onClickItem, self)
	gNotifierCenter:ignore(Events.FormationTrainLock, self.onLock, self)--锁定
end
return FTListItem