local FourthAnniversaryIcon = class("FourthAnniversaryIcon",
	function() return cc.Node:create() end
)

function FourthAnniversaryIcon.create(nodeSize, contentSize)
	local view = FourthAnniversaryIcon.new()
	CCLoadSprite:call("loadDynamicResourceByName", "FourthAnniversary_face")
	if view:initView(nodeSize, contentSize) then
		return view
	end
	return false
end

function FourthAnniversaryIcon:initView(nodeSize, contentSize)
	self:setContentSize(nodeSize)

	local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
	self:addChild(bg)

	local icon = CCLoadSprite:createSprite("BTN_4year_huiyi.png")
	icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
	self:addChild(icon)

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local plistPath = rootPath .. "skinparticle/"
	local tblParticle = {
		{"4zhounian_1.plist", nodeSize.width*0.5, nodeSize.height*0.5-10},
		{"4zhounian_2.plist", nodeSize.width*0.5, nodeSize.height*0.5},
		{"4zhounian_3.plist", nodeSize.width*0.5, nodeSize.height*0.5},
		{"4zhounian_4.plist", nodeSize.width*0.5, nodeSize.height*0.5}
	}
	for k, v in pairs(tblParticle) do
		local particle = ParticleController:call("createParticleForLua", plistPath .. v[1])
		if particle then
			particle:setPosition(v[2], v[3])
			self:addChild(particle)
		end
	end

	self:refresh()

	return true
end

function FourthAnniversaryIcon:onEnter()
	local function callback() self:refresh() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.activity.init")
end

function FourthAnniversaryIcon:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.activity.init")
end

function FourthAnniversaryIcon:refresh()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
	-- 签到
	local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
	if FourthAnniversaryData:isRegisterActive() then
		self:setVisible(true)
		return
	end
	-- 做蛋糕
	local isActOpen = require("game.activity.FourthAnniversary.Cake.CakeController").getInstance():isActivityOpen()
	if isActOpen then
		self:setVisible(true)
		return
	end
	-- 许愿池
	local FourthAnniversaryBlessData = require("game.activity.FourthAnniversary.FourthAnniversaryBlessData").getInstance()
	if FourthAnniversaryBlessData:isActiveOpen() then
		self:setVisible(true)
		return
	end
	-- default
	self:setVisible(false)
	local leftTime = FourthAnniversaryData:getActiveLeftTime()
	if leftTime > 0 then
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
		end
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:refresh()
		end, leftTime, false))
	end
	return
end

function FourthAnniversaryIcon:touchEvent()

	-- 签到
	local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
	if FourthAnniversaryData:isRegisterActive() then
		local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryView"):create(1)
		PopupViewController:addPopupView(view)
		return
	end

	-- 做蛋糕
	local isActOpen = require("game.activity.FourthAnniversary.Cake.CakeController").getInstance():isActivityOpen()
	if isActOpen then
		local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryView"):create(2)
		PopupViewController:addPopupView(view)
		return
	end

	-- 许愿池
	local FourthAnniversaryBlessData = require("game.activity.FourthAnniversary.FourthAnniversaryBlessData").getInstance()
	if FourthAnniversaryBlessData:isActiveOpen() then
		local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryView"):create(3)
		PopupViewController:addPopupView(view)
		return
	end

	-- default
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
	self:refresh()
	return
end

return FourthAnniversaryIcon
