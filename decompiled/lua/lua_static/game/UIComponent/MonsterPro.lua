MonsterPro = class("MonsterPro", function() return cc.Node:create() end)

function MonsterPro:ctor(  )
	MyPrint("onsterPro:ctor")
	CCLoadSprite:call("doResourceByCommonIndex", 305, true)
	self.isRequesting = false
	self.isTouched = false
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "MonsterPro"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	self:setContentSize(cc.size(800, 50))
    	self:setPositionY(-350)
		self.m_mainNode:setScale(2)
    else
    	self:setContentSize(cc.size(280, 25))
    	self:setPositionY(-196)
		self.m_mainNode:setScale(0.7)
    end

    local winsize = cc.Director:getInstance():getIFWinSize()
    node:setPosition(cc.p(self:getContentSize().width * 0.5, self:getContentSize().height * 0.5))
    self:setAnchorPoint(cc.p(0.5, 0.5))
    self:setPositionX(winsize.width * 0.5)


    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	local size = self.m_node:getContentSize()
	self.clipNode = CCClipNode:call("create1", self.m_node:getContentSize())
	tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0, 0))
    self.m_node:addChild(self.clipNode)
	self.clipNode:setPosition(cc.p(0, 0))
    self.m_spr:removeFromParent()
    self.m_spr:setAnchorPoint(cc.p(0, 0))
    self.clipNode:addChild(self.m_spr)
    self.m_spr:setPosition(cc.p(0, 0))

    self:refreshSelf()

end

function MonsterPro:onEnter(  )
	MyPrint("MonsterPro:onEnter")
	local function onGetProChangeMsg( ref )
		MyPrint("onGetProChangeMsg")
		self:refreshSelf()
	end
	local handler1 = self:registerHandler(onGetProChangeMsg)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_act_value_pro_change")

	local function onGetSceneChange( ref )
		MyPrint("onGetSceneChange")

		local t = LuaActivityController.getInstance().actProType
		local sceneid = SceneController:call("getCurrentSceneId")
		if t == 1 or t == 2 then
			if sceneid == 11 then
				self:getRequestBossInfo()
			end
		end
		self:refreshSelf()
	end
	local handler2 = self:registerHandler(onGetSceneChange)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler2, "scene_changed")



	local function onGetMsgWorldBossActDetailInfoBack( ref )
		MyPrint("onGetMsgWorldBossActDetailInfoBack")
		if nil == ref then
			return
		end

		ref = tolua.cast(ref, "CCInteger")
		local t = ref:getValue()
		MyPrint("t", t)

		local proType = LuaActivityController.getInstance().actProType
		if proType == 1 then
			if t ~= 3 and t ~= 11 and t ~= 12 and t ~= 13 then
				return
			end
		end
		if proType == 2 and t ~= 4 then
			return
		end

		MyPrint("self.isRequesting", self.isRequesting)
		if self.isRequesting ~= true then
			return
		end

		self.isRequesting = false

		local bossstate = 0
		local bossindex = 0
		if nil ~= WorldBossController then
			local snowinfo = WorldBossController:call("getBossInfoByType", t)
			if nil ~= snowinfo then
				snowinfo = tolua.cast(snowinfo, "WorldBossBaseInfo")
				local bossinfo = snowinfo:getProperty("m_bossInfo")
				if nil ~= bossinfo then
					bossstate = bossinfo:getProperty("m_BossState")
					bossindex = bossinfo:getProperty("m_BossIndex")
					MyPrint("bossstate", bossstate)
					MyPrint("bossindex", bossindex)
				end
			end
		end
		
		MyPrint("self.isTouched", self.isTouched)
		if self.isTouched == true then
			self.isTouched = false
			local viewcnt = PopupViewController:call("getCurrViewCount")
			if viewcnt > 0 then
				return
			end
			local sceneid = SceneController:call("getCurrentSceneId")
			MyPrint("sceneid", sceneid)
			local scene = WorldMapView:call("instance")
			MyPrint("scene", scene)
			-- if t == 3 then
			-- 	ActivityController.getInstance():shouActUIById("57170")
			-- 	return
			-- end
			if bossstate > 0 and sceneid == 11 and scene ~= nil then
				-- 跳转
				WorldController:call("getInstance"):setProperty("openTargetIndex", bossindex)
				local point = WorldController:call("getPointByIndex", tonumber(bossindex))
                scene:call("gotoTilePoint", point)
			else
				-- 打开世界boss界面
				if t == 3 then
					ActivityController.getInstance():shouActUIById("57170")
				elseif t == 11 then
					ActivityController.getInstance():shouActUIById("57183")
				elseif t == 12 then
					ActivityController.getInstance():shouActUIById("57184")
				elseif t == 13 then
					ActivityController.getInstance():shouActUIById("57185")
				elseif t == 4 then
					ActivityController.getInstance():shouActUIById("57128")
				end
			end
		else
			self:refreshSelf()
		end
	end
	local handler3 = self:registerHandler(onGetMsgWorldBossActDetailInfoBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler3, "MSG_WORLD_BOSS_TIME_GET")

	local function onGetMarchChange( ref )
		MyPrint("onGetMarchChange")
		self:refreshSelf()
	end
	local handler4 = self:registerHandler(onGetMarchChange)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler4, "msg_queue_remove")
end

function MonsterPro:onExit(  )
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_act_value_pro_change")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "scene_changed")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MSG_WORLD_BOSS_TIME_GET")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_queue_remove")
end

function MonsterPro:refreshSelf(  )
	-- MyPrint("MonsterPro:refreshSelf")
	local max = LuaActivityController.getInstance().actMaxValue
	local now = LuaActivityController.getInstance().actValue
	local t = LuaActivityController.getInstance().actProType
	
	
	-- MyPrint("max, now", max, now)
	self:setVisible(false)
	if max == nil or max == 0 or nil == now or t == 0 then
		return
	end
	now = math.floor(now + 0.5)
	max = math.floor(max + 0.5)

	local pro = now / max
	pro = math.min(1, pro)
	pro = math.max(0, pro)
	self.clipNode:setContentSize(cc.size(self.m_node:getContentSize().width * pro, self.m_node:getContentSize().height))

	if t == 1 then
		-- 152321    寒冰骨龙
		self.m_label:setString(getLang("152321") .. " " .. tostring(now) .. "/" .. tostring(max))
	elseif t == 2 then
		-- 151919=吹号角唤年兽
		self.m_label:setString(getLang("151919") .. " " .. tostring(now) .. "/" .. tostring(max))
	end

	local sceneid = SceneController:call("getCurrentSceneId")
	-- MyPrint("sceneid", sceneid)
	-- 世界 
	if sceneid == 11 then
		local show = false

		-- MyPrint("self.isRequesting", self.isRequesting)
		-- MyPrint("WorldBossController", WorldBossController)
		if self.isRequesting == true then
			show = false
		else
			show = self:checkBShowInWorld()
		end

		if show == true then
			self:setVisible(true)

			local winsize = cc.Director:getInstance():getIFWinSize()
			local cnt = WorldController:call("getCurrentMarchCount")
			if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
				if cnt > 0 then
					self:setPositionX(winsize.width * 0.6)
				else
					self:setPositionX(winsize.width * 0.5)
				end
			else
				if cnt > 1 then
					self:setPositionX(winsize.width * 0.62)
				else
					self:setPositionX(winsize.width * 0.5)
				end
			end
		end

		local ctManager = require("game.crossThrone.CrossThroneManager")
		-- Dprint("ctManager:isDespotServer", ctManager:isDespotServer())
		if ctManager:isDespotServer() or ctManager:isEmpireServer() then
			self:setVisible(false)
		end
	end
end

-- 11    57183 930010
-- 12    57184 930011
-- 13    57185 930012

function MonsterPro:checkBShowInWorld( )
	-- MyPrint("checkBShowInWorld")
	local t = LuaActivityController.getInstance().actProType
	if t == 1 or t == 2 then
		if nil ~= WorldBossController then
			local bosstype = -1
			local actId = ""
			if t == 1 then
				local obj0 = ActivityController:call("getActObj", "57170")
				local obj1 = ActivityController:call("getActObj", "57183")
				local obj2 = ActivityController:call("getActObj", "57184")
				local obj3 = ActivityController:call("getActObj", "57185")
				if obj0 then
					bosstype = 3
					actId = "57170"
				elseif obj1 then
					bosstype = 11
					actId = "57183"
				elseif obj2 then
					bosstype = 12
					actId = "57184"
				elseif obj3 then
					bosstype = 13
					actId = "57185"
				else
					return false
				end
			else
				actId = "57128"
				bosstype = 4
			end
			local obj = ActivityController:call("getActObj", actId)
			MyPrint("obj", obj)
			if nil == obj then
				return false
			end
			local nowvalue = LuaActivityController.getInstance().actValue
			local maxvalue = LuaActivityController.getInstance().actMaxValue
			MyPrint("nowvalue ", nowvalue)
			MyPrint("maxvalue ", maxvalue)
			if nowvalue < maxvalue then
				return true
			end
			local bossinfo = WorldBossController:call("getBossInfoByType", bosstype)
			MyPrint("bossinfo", bossinfo)
			if nil ~= bossinfo then
				bossinfo = tolua.cast(bossinfo, "WorldBossBaseInfo")
				MyPrint("bossinfo", bossinfo)
				local m_bossInfo = bossinfo:getProperty("m_bossInfo")
				MyPrint("m_bossInfo", m_bossInfo)
				if nil ~= m_bossInfo then
					local bossstate = m_bossInfo:getProperty("m_BossState")
					MyPrint("bossstate", bossstate)
					if bossstate > 0 then
						return true
					end
				end
			end
		end
	end

	return false
end

function MonsterPro:getRequestBossInfo(  )
	MyPrint("MonsterPro:getRequestBossInfo")
	local t = LuaActivityController.getInstance().actProType
	if t ~= 1 and t ~= 2 then
		return false
	end
	if self.isRequesting == true then
		return false
	end
	local actId
	local bosstype
	if t == 1 then
		local obj0 = ActivityController:call("getActObj", "57170")
		local obj1 = ActivityController:call("getActObj", "57183")
		local obj2 = ActivityController:call("getActObj", "57184")
		local obj3 = ActivityController:call("getActObj", "57185")
		if obj0 then
			bosstype = 3
			actId = "57170"
		elseif obj1 then
			bosstype = 11
			actId = "57183"
		elseif obj2 then
			bosstype = 12
			actId = "57184"
		elseif obj3 then
			bosstype = 13
			actId = "57185"
		else
			return false
		end
	elseif t == 2 then
		actId = "57128"
		bosstype = 4
	end

	local obj = ActivityController:call("getActObj", actId)
	if nil == obj then
		return false
	end

	self.isRequesting = true
	MyPrint("startGetWorldBossTime", bosstype)
	ActivityController:call("startGetWorldBossTime", bosstype)
	return true
end

function MonsterPro:onTouched(  )
	MyPrint("MonsterPro:onTouched")
	if self:isVisible() == false then
		return
	end
	if self.isTouched == true then
		return
	end

	local viewcnt = PopupViewController:call("getCurrViewCount")
	if viewcnt > 0 then
		return
	end

	local ret = self:getRequestBossInfo()
	
	if ret then
		self.isTouched = true
	end
end
