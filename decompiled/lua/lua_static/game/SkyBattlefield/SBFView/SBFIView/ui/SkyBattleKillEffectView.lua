--点信息

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController"):getInstance()

local SkyBattleKillEffectView = class("SkyBattleKillEffectView", cc.Layer)
function SkyBattleKillEffectView:create()
	local view = SkyBattleKillEffectView.new()
	Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyBattleKillEffectView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
	return view
end

function SkyBattleKillEffectView:ctor()
end

function SkyBattleKillEffectView:initView()
	self.isOpenInfo = false

	self.ui.m_pNodeInfo:setVisible(false)
	self.sceneId = SCENE_ID_MAIN

	self:initTouchLayer()
	return true
end

function SkyBattleKillEffectView:initTouchLayer()
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end

	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
end

function SkyBattleKillEffectView:onSceneChanged(sceneId)
	self.sceneId = sceneId
	if sceneId == SCENE_ID_WORLD then
		--self:updateData()
		skyController:requestkillBuffData()
	else
		self:setVisible(false)
	end
end

function SkyBattleKillEffectView:updateData()
	if self.sceneId ~= SCENE_ID_WORLD then
		return
	end

	self.m_data = skyController.killEffectInfo

	self:setVisible(false)

	if tonumber(self.m_data.buffLevel) == 0 then --当前没有杀敌数
		return
	end

	local level = math.max(tonumber(self.m_data.buffLevel), 1)
	self.m_config = skyController:getSkyKillEnemyEffectData(tonumber(level))

	if self.m_config then
		local frameIcon1 = CCLoadSprite:call("getSF", self.m_config.icon .. ".png")
		local frameIcon2 = CCLoadSprite:call("getSF", self.m_config.icon .. ".png")

		if frameIcon1 then
			self.ui.m_pSpriteIcon:setSpriteFrame(frameIcon1)
		end

		if frameIcon2 then
			self.ui.m_pSpriteIcon1:setSpriteFrame(frameIcon2)
		end
		self.ui.m_pLabelName:setString(getLang(self.m_config.name) .. "Lv." .. self.m_data.buffLevel)

		--local desc = getLang(self.m_config.desc,self:getEffectString())

		-- local desc = getLang("52903596",self:getEffectString())
		local desc = getLang(self.m_config.des)
		self:createRichContent(self.ui.m_pNodeText, desc, cc.size(450, 0))

		self:updateProgress()
		self:onOpenSchedule()
	end
end

function SkyBattleKillEffectView:onOpenSchedule()
	-- body
	self:closeSchedule()
	self.endTime = tonumber(self.m_data.startTime) / 1000 + tonumber(self.m_config.cd) + 3
	self.maxTime = tonumber(self.m_config.cd)
	if not self.v_scheduleId and self.endTime > getTimeStamp() then
		self.m_leftTime = self.endTime - getTimeStamp()
		self.v_scheduleId =
			self:getScheduler():scheduleScriptFunc(
			function(dt)
				self:updateTime(dt)
			end,
			1,
			false
		)
		self:setVisible(true)
		self:updateTime(1)
	else
		self:setVisible(false)
	end
end

function SkyBattleKillEffectView:updateTime(dt)
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.m_pLabelCD:setString(CC_SECTOA(self.m_leftTime))
		--self:updateProgress()

		local scale = self.m_leftTime / self.maxTime

		scale = math.max(scale, 0)
		scale = math.min(scale, 1)

		self.ui.m_stamineBar1:setScaleX(scale)
		self.ui.m_stamineBar:setScaleX(scale)
	end

	if self.m_leftTime <= 0 then
		self:closeSchedule()
		self.ui.m_pLabelCD:setString("")
		self.ui.m_stamineBar1:setScaleX(0)
		self.ui.m_stamineBar:setScaleX(0)
		self.isOpenInfo = false
		self:setVisible(false)
		-- self.ui.m_pNodeInfo:setVisible(self.isOpenInfo)
		skyController:requestkillBuffData()
	end
end

function SkyBattleKillEffectView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end
function SkyBattleKillEffectView:createRichContent(rootNode, desc, size)
	-- 富文本
	rootNode:removeAllChildren()
	local richText = IFHyperlinkText:call("create", desc, size, true)
	richText:setAnchorPoint(ccp(0.5, 0.5))
	rootNode:addChild(richText)
	--richText:setPosition(self.ui.m_lbl:getPosition())
end

--刷新进度
function SkyBattleKillEffectView:getEffectString()
	local arr = string.split(self.m_config.effect, ":")
	local effect = arr[1]
	local value = arr[2]

	local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(effect))
	local value = DataController.LuaEffectController:getEffectFormatStr(effect, value)
	Dprint(des)
	return desc .. value
end

function SkyBattleKillEffectView:updateProgress()
	local proMax = tonumber(self.m_config.max) - tonumber(self.m_config.min) + 1
	local currNum = tonumber(self.m_data.killNum)

	self.ui.m_pLabelProText:setString(currNum .. "/" .. proMax)
	self.ui.m_pLabelProText:setVisible(tonumber(self.m_data.buffLevel) ~= 3)
end

function SkyBattleKillEffectView:onButtonOpenDes()
	self.isOpenInfo = not self.isOpenInfo
	self.ui.m_pNodeInfo:setVisible(self.isOpenInfo)

	-- if self.isOpenInfo then
	-- 	self:onOpenSchedule()
	-- else
	-- 	self:closeSchedule()
	-- end
end

function SkyBattleKillEffectView:onEnter()
	gNotifierCenter:listen("SkyBattleKillEffectView_update", self.updateData, self)
end

function SkyBattleKillEffectView:onExit()
	gNotifierCenter:ignore("SkyBattleKillEffectView_update", self.updateData, self)
	self:closeSchedule()
end

function SkyBattleKillEffectView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_pControlButton16, x, y) then
		self.isOpenInfo = false
		self.ui.m_pNodeInfo:setVisible(self.isOpenInfo)
	-- self:closeSchedule()
	end

	return false
	--Dprint("@@ ActivityArmamentGameView:onTouchBegan")
end

function SkyBattleKillEffectView:onTouchMoved(x, y)
end

function SkyBattleKillEffectView:onTouchEnded(x, y)
end

return SkyBattleKillEffectView
