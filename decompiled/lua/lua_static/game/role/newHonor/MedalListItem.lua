-- @Author: yanwei
-- @Date: 2021-01-06 10:35:38
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-06 10:35:38
-- 印记Item
local MedalListItem = class('MedalListItem', cc.Node)
local MEDAL_RED = 0
local MEDAL_BULE = 1
local MEDAL_PURPLE = 2
function MedalListItem:create( ... )
	-- body
	local view = MedalListItem.new()
	CCBLoadFile('Honor_MedalListItem', view)
	if view:initView() then
		return view
	end
end

function MedalListItem:initView()
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
	self:registerScriptHandler(onNodeEvent)
	self.control = Drequire('game.role.newHonor.AchievementController'):getInstance()
	local medalInfos = AchievementController:call("getInstance"):toTable("m_myMedalInfos")
	self.m_medalInfos = medalInfos["m_myMedalInfos"]
	self.m_btnSelf:setSwallowsTouches(false)
	self.m_particles = {}
    return true
end

function MedalListItem:refreshItem(info, idx)
	-- body
	self.m_isEquip = false
	self.m_medalId = info
	local medalInfos = self.m_medalInfos
	local medalId = info
	if (medalInfos[medalId]) then
		self.m_medalInfo = medalInfos[medalId]
		--check
		self:checkEquip()
		-- icon
		local frameName = self.m_medalInfo:getProperty("icon_main")
		if (CCLoadSprite:call("getSF", frameName) == nil) then
			frameName = "medal_1.png"
		end
		local frame = CCLoadSprite:call("loadResource", frameName)
		self.m_medalIcon:setSpriteFrame(frame)

		--get
		local hasGet = self.m_medalInfo:getProperty("hasGet")
		-- self.m_nodeParticle:removeAllChildren()
		self.m_nodeParticle:setVisible(hasGet)
		self.m_nodeGet:setVisible(hasGet)
		if (hasGet) then
			CCCommonUtilsForLua:setSpriteGray(self.m_medalIcon, false)
			self.m_lblName:setString(self.m_medalInfo:getProperty("name"))
			self:addParticle()
		else
			CCCommonUtilsForLua:setSpriteGray(self.m_medalIcon, true)
			self.m_lblName:setString(getLang("137406"))
		end

		--star
		local level = self.m_medalInfo:getProperty("level")
		self.m_lblStarNum:setString('X'..level)

	end
end

function MedalListItem:checkEquip()
	-- 是否被装备
	self.m_sprCheck:setVisible(false)
	self.m_nodeCheck:setVisible(false)
	local _, wearMap = self.control:getEquipmentMedalWear()
	local medalId1 = self.m_medalInfo:getProperty("medalId")
	local color = cc.c3b(135, 135, 135)
	if (wearMap[tostring(medalId1)] ~= nil) then
		--选中
		self.m_nodeCheck:setVisible(true)
		self.m_sprCheck:setVisible(true)
		self.m_isEquip = true
		color = cc.c3b(208, 124, 68)
	end
	self.m_lblName:setColor(color)
end

function MedalListItem:getMedalIconColor()
	local colorMap = {}

	local medal = self.m_medalInfo
	local color1 = ""
	local color2 = ""

	local icon_color = medal:getProperty("icon_color")
	if (icon_color == MEDAL_RED) then
		color1 = "255,100,0,100,0,0,0,0"
        color2 = "200,50,0,100,5,0,10,0"
    elseif (icon_color == MEDAL_BULE) then
    	color1 = "0,150,255,100,0,0,5,0"
        color2 = "0,150,255,100,0,0,5,0"
    elseif (icon_color == MEDAL_PURPLE) then
    	color1 = "100,50,255,100,0,0,0,0"
        color2 = "55,35,255,100,0,0,10,0"
    else
    	color1 = "255,100,0,100,0,0,0,0"
        color2 = "200,50,0,100,5,0,10,0"
    end

    local strVec = string.split(color1, ",")
    local floVec = {}
    for i = 0, #strVec - 1, 1 do
    	floVec[#floVec + 1] = tonumber(strVec[i + 1]) / 255
    end

    colorMap[1] = floVec

    local strVec = string.split(color2, ",")
    local floVec2 = {}
    for i = 0, #strVec - 1, 1 do
    	floVec2[#floVec2 + 1] = tonumber(strVec[i + 1]) / 255
    end

    colorMap[2] = floVec2

    return colorMap
end

function MedalListItem:addParticle()
	-- self.m_nodeParticle:removeAllChildren()

	if (not self.m_medalInfo) then return end
	local hasGet = self.m_medalInfo:getProperty("hasGet")
	if (not hasGet) then return end

	local colorMap = self:getMedalIconColor()
	for i = 1, 2, 1 do
		local pname = string.format("Achievement_%d", i)
		local particle = self.m_particles[i]
		if not particle then
			particle = ParticleController:call("createParticle", pname)
			self.m_particles[i] = particle
			self.m_nodeParticle:addChild(particle)
		end
		particle:setAnchorPoint(ccp(0.5, 0.5))
		local v = colorMap[i]
		if (#v ~= 8) then return end

		local sColor = cc.c4f(v[1], v[2], v[3], v[4])
		particle:setStartColor(sColor)

		local eColor = cc.c4f(v[5], v[6], v[7], v[8])
		particle:setEndColor(eColor)
		particle:setLife(3)
		particle:setScale(1.3)
		
	end
end

function MedalListItem:onClickSelf()
	-- 点击自己
	local info = ""
	if (self.m_medalInfo and self.m_medalInfo:getProperty("hasGet")) then
		local name = self.m_medalInfo:getProperty("name")
		info = getLang("137407", name)
		local medalId = self.m_medalInfo:getProperty("medalId")
		if self.m_isEquip then
			-- 已穿戴
			return
		end
		local canShow, index = self.control:canShowChangeView()
		if not canShow then
			--请求
			self.control:reqMedalSave(tostring(medalId), index)
			postNotification(MessageType.MSG_MEDAL_TOUCH)
			-- CCCommonUtilsForLua:call("flyHint", "", "", info)
		else
			-- >1个
			local view = Drequire('game.role.newHonor.MedalChangeView'):create(tostring(medalId))
			PopupViewController:addPopupView(view)
		end
	else
		local achievement = self.m_medalInfo and self.m_medalInfo:getProperty("achievement") or ""
		--683133=成就{0}达{1}星可以获得此印记
		local langKey = CCCommonUtilsForLua:getPropById(achievement, "type")
		local star = CCCommonUtilsForLua:getPropById(achievement, "level")
		info = getLang("683133", getLang(langKey), star)
		YesNoDialog:call("show", info)--108730=说明
	end
	

end

function MedalListItem:onEnter()
	registerScriptObserver(self, self.checkEquip, MessageType.MSG_MEDAL_TOUCH)
	
end

function MedalListItem:onExit()
	unregisterScriptObserver(self, MessageType.MSG_MEDAL_TOUCH)
	
end

return MedalListItem