-- @Author: yanwei
-- @Date:   2020-01-02 15:08:59
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-21 17:24:02
-- 阵法每一个位置的Item

local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTPositionItem = class("FTPositionItem",cc.Node, FTIconBase)
function FTPositionItem:create(index, showAni)
    local node = FTPositionItem.new()
    Drequire("game.formationTrain.main.FTPositionItem_ui"):create(node,0)
	if node:initItem(index, showAni) then
		return node
	end
end

function FTPositionItem:initItem( index, showAni )
	self.index = index
	if showAni then
		self:addParticle()
	end
	self:setCascadeOpacity(self.ui.m_light)
	self.ui.m_light_bg:setZOrder(3)
	self:setBGLight(false)
	return true
end

function FTPositionItem:setCascadeOpacity(node)
    -- 设置node的透明度迭代
    node:setCascadeOpacityEnabled(true)
    local children = node:getChildren()
    for i,n in ipairs(children) do
        self:setCascadeOpacity(n)
    end
end

function FTPositionItem:addParticle(  )
	-- 显示选中的粒子效果
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    --粒子
    local lightSize = self.ui.m_light:getContentSize()
	for i = 2,3 do
		local plistPath = rootPath .. "skinparticle/zhefashilianchou_lizi"..i..".plist"
	    local particle = ParticleController:call("createParticleForLua", plistPath)
	    if particle then
	        self.ui.m_light:addChild(particle)
	        particle:setPosition(ccp(lightSize.width/2, lightSize.height/2))
	        self['particle'..i] = particle
	        particle:setZOrder(2)
	    end
	end
	--动画
    local skin_file = rootPath .. "sk_shilianchoutx.atlas" 
    local skin_json = rootPath .. "sk_shilianchoutx.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        local cktx = IFSkeletonAnimation:call("create", skin_json, skin_file)
        self.cktx = cktx
        if cktx then
        	-- cktx:setToSetupPose()
        	--shilianchou_tx1 shilianchou_tx2
            -- cktx:setAnimation(0, "shilianchou_tx1", false)
            self.ui.m_light:addChild(cktx)
            cktx:setPosition(ccp(lightSize.width/2, lightSize.height/2))
        end
    end
end

function FTPositionItem:refreshItem( info )
	self.info = info

	if info then
		self.ui.m_nContent:setVisible(true)
		self:setNormalPros({icon = self.ui.m_icon, bg = self.ui.m_kuang_bg, name_level = self.ui.m_name, pros = self.ui.m_prosNode,}, info)
	else
		self.ui.m_nContent:setVisible(false)
		self:setFTPos(self.ui.m_sprPos, self.index)
	end

	self:setBGLight(false)
end

function FTPositionItem:setBGLight( state )
	--true 选中 false未选中
	if state then
		self.ui.m_light:setVisible(true)
		for i = 2,3 do
			local particle = self['particle'..i]
			if particle then
				particle:setScale(0)
				particle:runAction(cc.Sequence:create(cc.DelayTime:create(0.1), cc.CallFunc:create(function (  )
					particle:setScale(1)
				end)))
			end
		end
		if self.cktx then
			self.cktx:setToSetupPose()
	        self.cktx:setAnimation(0, "shilianchou_tx2", false)
	    end
	else
		self.ui.m_light:setVisible(false)
	end
end

function FTPositionItem:setBtnEnabled( state )
	-- 设置触摸
	self.ui.m_btn:setEnabled(state)
end

function FTPositionItem:showItem(  )
	-- 生效位置
	self.ui.m_light:setVisible(true)
	self.ui.m_light:setOpacity(0)
	self.ui.m_light:runAction(cc.Sequence:create(cc.FadeIn:create(0.5), cc.FadeOut:create(0.5), cc.CallFunc:create(function (  )
		self.ui.m_light:setOpacity(255)
		self.ui.m_light:setVisible(false)
	end)))
end

function FTPositionItem:setNamePos( pos )
	-- 设置名字的位置
	self.ui.m_nodeName:setPosition(pos)
end

function FTPositionItem:onClickSelf(  )
	--点击自己
	self:setBGLight(true)
	gNotifierCenter:trigger(Events.FTPositionItemSelect, self.index)
end
function FTPositionItem:onUpgrage( ball )
	-- 升级
	if not self.info then
		return
	end
	if not ball then
		return
	end
	if ball.uuid == self.info.uuid then
		self:setNormalPros({name_level = self.ui.m_name}, self.info)
	end
end
function FTPositionItem:onReset( goods, ball )
	-- 重置
	self:onUpgrage(ball)
end
function FTPositionItem:onEnter()
	gNotifierCenter:listen(Events.FormationTrainUpgrage, self.onUpgrage, self)
	gNotifierCenter:listen(Events.FormationTrainReset, self.onReset, self)--重置
end

function FTPositionItem:onExit()
	gNotifierCenter:ignore(Events.FormationTrainUpgrage, self.onUpgrage, self)
	gNotifierCenter:ignore(Events.FormationTrainReset, self.onReset, self)--重置
end

--淡出动画
function FTPositionItem:fadeOut(time)
	time = time == nil and 1 or time
	local function fade_out(spr)
		local _out = cc.FadeOut:create(time)
		spr:runAction(_out)
	end
	fade_out(self.ui.m_kuang_bg)
	fade_out(self.ui.m_icon)
	fade_out(self.ui.m_sprBG)
	self.ui.m_nodeName:setVisible(false)
end

return FTPositionItem