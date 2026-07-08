--[[ 
	视频广告入口
	2019.7.24	Awen
 ]]
local AdVideoIcon = class("AdVideoIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local LuaAdController = require("game.controller.LuaAdController").getInstance()

function AdVideoIcon.create(iconSize, contentSize)
	local view = AdVideoIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function AdVideoIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)
	self:setVisible(false)
	return true
end

function AdVideoIcon:onEnter()
	registerScriptObserver(self, self.startAd, "LuaAdController:refreshData")
	registerScriptObserver(self, self.startAd, "LuaAdController:adsFinishPreload")
end

function AdVideoIcon:onExit()
	unregisterScriptObserver(self, "LuaAdController:refreshData")
	unregisterScriptObserver(self, "LuaAdController:adsFinishPreload")
	-- if self.m_adSchedule then
	-- 	self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
	-- end
	unscheduleLuaScriptFunc(self.m_adSchedule)
    self.m_adSchedule = nil
end

function AdVideoIcon:onCleanup()
	self:unscheduleUpdate()
end

function AdVideoIcon:updateUI()
	self:removeAllChildrenExceptTouchLayer()
	self:setVisible(false)

	if self.v_isOpen then
		CCLoadSprite:call("doResourceByCommonIndex", 500, true)
		local iconSize = self:getContentSize()
		local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    	bg:setPosition(iconSize.width*0.5, iconSize.height*0.5)
    	self:addChild(bg)
		local _spr = CCLoadSprite:createSprite("item607.png")
		if _spr then
			local _posIcon = cc.p(iconSize.width*0.5, iconSize.height*0.5 + 10)
			_spr:setPosition(_posIcon)
			self:addChild(_spr)

			local _posText = cc.p(iconSize.width*0.5, iconSize.height*0.5 - 25)
			local _sprBg = CCLoadSprite:createSprite("frame_02png.png")
			_sprBg:setPosition(_posText)
			_sprBg:setScale(0.4)
			self:addChild(_sprBg)

			self.m_labelTime = CCLabel:create()
			self.m_labelTime:setAnchorPoint(cc.p(0.5, 0.5))
			self.m_labelTime:setSystemFontSize(16)
			self.m_labelTime:setColor(cc.c3b(255, 255, 255))
			self.m_labelTime:setPosition(_posText)
			self:addChild(self.m_labelTime)

			local parPos = cc.p(iconSize.width*0.5, iconSize.height*0.5)
			for i = 0, 2 do
				local particle = ParticleController:call("createParticle", "England_"..i)
				if particle then
					particle:setPosition(parPos)
					self:addChild(particle)
				end
			end
		end
	end
end

function AdVideoIcon:touchEvent()
	-- Dprint('AdVideoIcon:touchEvent', LuaAdController:isCanPlay())
	-- 点击广告
	-- LuaAdController:playVideo(AD_TYPE.MAIN_CITY_LD)
	local adInfo = LuaAdController:getDataByTypes(AD_TYPE.MAIN_CITY_LD)
	local info = { 
		type = AD_TYPE.MAIN_CITY_LD,
		rewardId = LuaAdController:getCurRewardId(adInfo), 
		curTime = adInfo.cur, 
		maxTime = adInfo.max,
		multiTimesAndNums = adInfo.multiTimesAndNums,
		nextAdStamp = LuaAdController:getNextAdStamp()
	}
    local view = Drequire("game.CommonPopup.ADRwdShowView"):create(info)
    PopupViewController:addPopupView(view)
end

function AdVideoIcon:onSceneChanged(sceneId)
	self.v_isOpen = self:isOpen()
	if self.v_isOpen and self:isVisible() == false and not self.m_hadReqAd then
		self.m_hadReqAd = true
		self:updateUI()
		LuaAdController:getData({AD_TYPE.MAIN_CITY_LD})
	end
end

-- 开始广告
function AdVideoIcon:startAd()
	-- Dprint('AdVideoIcon:startAd')
	if self.m_adSchedule then
		--self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		unscheduleLuaScriptFunc(self.m_adSchedule)
        self.m_adSchedule = nil
	end
	self.v_isOpen = self:isOpen()
	if self.v_isOpen then
		self.m_adSchedule = scheduleLuaScriptFunc(self, self.updateAd)
		-- self.m_adSchedule = self:getScheduler():scheduleScriptFunc(function(dt) 
		-- 	if not tolua.isnull(self) then
		-- 		self:updateAd() 
		-- 	end
		-- end, 1, false)
	end
end

--【Awen】刷新广告
function AdVideoIcon:updateAd()
	local _offset = LuaAdController:getNextAdStamp() - getTimeStamp()
	
	local _adData, _ = LuaAdController:getDataByTypes(AD_TYPE.MAIN_CITY_LD)
	-- Dprint('AdVideoIcon:updateAd', _adData.open, _adData.cur, _adData.max)
	if _adData and _adData.open > 0 and _adData.cur < _adData.max then
		if self.m_labelTime and (_adData.flag or LuaAdController:isCanPlay(AD_TYPE.MAIN_CITY_LD)) then
			self:setVisible(true)
			_adData.flag = true
			if _offset > 0 then
				self.m_labelTime:setString(format_time(_offset))
			else
				self.m_labelTime:setString(string.format('%d/%d', _adData.max - _adData.cur, _adData.max))
			end
		end
	else
		self:removeAllChildrenExceptTouchLayer()
		self:setVisible(false)
		if self.m_adSchedule then
			--self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
			unscheduleLuaScriptFunc(self.m_adSchedule)
			self.m_adSchedule = nil
		end
	end
end

function AdVideoIcon:isOpen()
	return FunOpenController:isShow("ui_advideo")
	and LuaAdController:isOpen()
end

return AdVideoIcon