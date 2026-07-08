-- @Author: yanwei
-- @Date:   2020-01-08 16:48:44
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-06-15 17:41:15
-- 阵法传承或者替换的一个详细描述
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTChangeNode = class('FTChangeNode', CCNode, FTIconBase)
function FTChangeNode:create(  )
	local node = FTChangeNode.new()
	CCBLoadFile('FTChangeNode', node)
	node:initView()
	return node
end

function FTChangeNode:initView(  )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
	return true
end

function FTChangeNode:refresh( ftObj )
	-- 刷新数据
	self.ftObj = ftObj
	self:setVisible(true)
	local quality = ftObj.baseConfig.quality
	local bgPath = 'ft_list_panel'..tonumber(quality-1)..'.png'
	self.m_sprBg:setSpriteFrame(CCLoadSprite:loadResource(bgPath))
	self.m_sprBg:setOpacity(130)
	local titlePath = 'ft_list_tbg'..tonumber(quality-1)..'.png'
	self.m_sprTbg1:setSpriteFrame(CCLoadSprite:loadResource(titlePath))
	self:setNormalPros({icon = self.m_icon, 
					bg = self.m_kuang_bg, 
					name_pos = self.m_lblTitle, 
					lv = self.m_nowLevel,
					ftDes = self.m_fightDes,
					ft = self.m_fight,
					lock = self.m_sprLock}, self.ftObj)
	self:setNameColor(self.m_lblTitle, quality)
	self.m_sprWear:setVisible(tonumber(ftObj.page)~=0)
	self.m_nodePro:removeAllChildren()
	local nodePro = self:createFTPros(ftObj, {delay = 10, posx2 = 160,font=18,wrap = true, marquee = true, mqWith = 260})
	self.m_nodePro:addChild(nodePro)
	nodePro:setPositionY(-nodePro:getContentSize().height)
end

function FTChangeNode:showArrow( isShow )
	self.m_sprArrow:setVisible(isShow)
end

function FTChangeNode:onClickLock(  )
	--点击锁定解锁
	local control = FormationTrainCtr:getInstance()
	local cmdManager = control:getCmdManager()
	local lock = tonumber(self.ftObj.lock)
	lock = (lock+1)%2
	cmdManager:reqFormationTrainLock(self.ftObj.uuid, lock)
end

function FTChangeNode:onLock( uuid )
	-- 锁定或上锁
	if not self.ftObj then
		return
	end
	if uuid == self.ftObj.uuid then
		self:setFTLock(self.m_sprLock, self.ftObj.lock)
	end
end

function FTChangeNode:onEnter(  )
	gNotifierCenter:listen(Events.FormationTrainLock, self.onLock, self)--锁定
end

function FTChangeNode:onExit(  )
	gNotifierCenter:ignore(Events.FormationTrainLock, self.onLock, self)--锁定
end

return FTChangeNode