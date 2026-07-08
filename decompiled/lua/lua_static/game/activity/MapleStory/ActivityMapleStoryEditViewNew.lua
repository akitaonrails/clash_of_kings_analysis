local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local Utils = Drequire('game.formationTrain.utils.Utils')

local ActivityMapleStoryEditView = class("ActivityMapleStoryEditView",
	function()
		return PopupBaseView:create()
	end
)

ActivityMapleStoryEditView.__index = ActivityMapleStoryEditView

function ActivityMapleStoryEditView:create(info)
	local view = ActivityMapleStoryEditView.new()
	Drequire("game.activity.MapleStory.ActivityMapleStoryEditView_ui"):create(view, 1)
	self.actCtl = require("game.activity.MapleStory.ActivityMapleStoryCtl").getInstance()
	if view:initView(info) then
		return view
	else
		return nil
	end
end

function ActivityMapleStoryEditView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_auto")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_popup_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_liuguang")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_jingtong_enter_ani")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_upLevel")
	CCLoadSprite:call("loadDynamicResourceByName", "Common_3")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
end

function ActivityMapleStoryEditView:onEnter()
	registerScriptObserver(self, self.refreshView, "MsgActivityMapleStoryGetEditData")
	registerScriptObserver(self, self.upgradeTreasureSucc, "MsgActivityMapleStoryTreasureUp")
	registerScriptObserver(self, self.autoGoOn, "MsgActivityMapleStoryAutoGoOn")
	registerScriptObserver(self, self.autoStop, "MsgActivityMapleStoryAutoStop")
	registerScriptObserver(self, self.runFinished, "MsgActivityMapleStoryRun")
	registerScriptObserver(self, self.refreshItemNum, GOLDEXCHANGE_SHOW_COMMAND)
	registerScriptObserver(self, self.refreshItemNum, MSG_TOOL_CHANGE)
	registerScriptObserver(self, self.autoStop, "MsgActivityMapleStoryRunFaild")
	self:refreshItemNum()
	--self:refreshView()
	if self.needRequestData then
		self:sendGetEditMapData()
	else
		self.needRequestData = true
	end
end

function ActivityMapleStoryEditView:onExit()
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_COMMAND)
	unregisterScriptObserver(self, "MsgActivityMapleStoryRun")
	unregisterScriptObserver(self, "MsgActivityMapleStoryGetEditData")
	unregisterScriptObserver(self, "MsgActivityMapleStoryAutoGoOn")
	unregisterScriptObserver(self, "MsgActivityMapleStoryAutoStop")
	unregisterScriptObserver(self, "MsgActivityMapleStoryTreasureUp")
	unregisterScriptObserver(self, "MsgActivityMapleStoryRunFaild")
end

function ActivityMapleStoryEditView:initView(info)
	self.actCtl.editInfo = info
	self.isPause = false
	self.mapCfg = ActivityMapleStoryConfig:getMapConfig(self.actCtl.editInfo.configId)
	CCLoadSprite:call("loadDynamicResourceByName", string.format("ActivityMapleStory_card_%s_face", self.mapCfg.banner))
	CCLoadSprite:call("loadDynamicResourceByName", string.format("ActivityMapleStory_card_%s_icon_face", self.mapCfg.banner))
	-- 因为导出动画的时候openbox_dao_idx命名问题，无法导出.atlas文件。所以改为dao1的命名格式。
	CCLoadSprite:call("loadDynamicResourceByName", string.format("ActivityMapleStory_openbox_dao%s", info.idx))
	self.ui.m_lblTitle:setString(getLang(self.mapCfg.area_name))
	self.ui.m_lblAttTitle:setString(getLang("52792719"))
	self.ui.m_lblLevelDesc:setString(getLang("52792717"))
	self.ui.m_lblAtt:setString(getLang("52792720"))
	self.ui.m_lblBookName:setString(getLang("52792721"))
	self.ui.m_lblAutoName:setString(getLang("52792769"))
	
	self.ui.m_nodeBoardList:removeAllChildren()
	self.ui.m_lblCount:setString("0/0")
	self.ui.m_lblLevel:setPositionX(self.ui.m_lblLevelDesc:getPositionX() + self.ui.m_lblLevelDesc:getContentSize().width + 5)
	self.actCtl.isInAuto = false
	self.actCtl.exploreState = ActivityMapleStoryExploreState.EXPLORE_STATE_NOT
	self.ui.m_btnHelp:setVisible(false)
	self.ui.m_pSelectBtn:setVisible(true)
	self.isSpecialEvent = false
	self.isNormalEvent = false
	self.itemId="0"
	self.resetTime = true
	self.isFirstIn = true
	self.resetAuto = true
	self.needRequestData = false
	self.treasureNode = {}
	self.power = 0
	self.idx = self.actCtl.editInfo.idx
	self.oldLevel = "0"
    self.m_tmpLevel =  tonumber( self.actCtl.editInfo.level or 0)
	self.adventureConfig =  ActivityMapleStoryConfig:getAdventureConfig()
	self.saveKey = "maple_story_edit_" ..  self.actCtl.editInfo.idx
	local s_t = cc.UserDefault:getInstance():getIntegerForKey(self.saveKey,0)
	

	local up_timesArr = {1,50,100}
	if self.mapCfg.up_times then
		up_timesArr = string.split(self.mapCfg.up_times,"/")
	end
	self.m_selectCount = up_timesArr
	self.selectIndex = s_t > 0 and s_t or 1

	tolua.cast(self.ui.m_barAniNode, "cc.ClippingRectangleNode")
	self.ui.m_lblSelectCount:setString("X"..tostring(self.m_selectCount[self.selectIndex]))
	self:resetAutoData()

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	self.ui.m_sprAuto:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_ms_auto.png"))
	self.ui.m_sprAuto:setScale(1.0)
	
	self:showAni()
	cc.UserDefault:getInstance():setIntegerForKey("show_ani",1)
	self.m_showPowerAni = false
	self:refreshView()
	self:showJingTongEnterTipsAni(false)
	return true
end

function ActivityMapleStoryEditView:showAni()
	local s_t = cc.UserDefault:getInstance():getIntegerForKey("show_ani",0)
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "skinparticle/ActivityMapleStory_hint.json"
	local atlas = rootPath .. "sk_ActivityMapleStory_hint.atlas"
	if s_t > 0 then
		return
	end
	if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
			animationObj:setAnimation(0, "animation", true) --初始状态都是待机
            animationObj:setPosition(cc.p(47,-47))
			self.m_animationObj = animationObj
            self.ui.m_aniNode:addChild(animationObj)            
        end
    end
end

function ActivityMapleStoryEditView:autoStop()
	self:setAutoAniStatus(false)
	self.ui.m_layerPicAni:setVisible(false)
	self:resetAutoData()
end

function ActivityMapleStoryEditView:autoGoOn()
	self:setAutoAniStatus(false)
	self.resetTime = false
	self.resetAuto = false
	self:onBtnAutoClick()
end

function ActivityMapleStoryEditView:resetAutoData()
	self.autoData = {}
	self.autoData["itemcount"] = 0
	self.autoData["exp"] = 0
	self.autoData["itemid"] = ""
	self.autoData["time"] = 0
	self.autoData["costSelectNum"] = 1
end

function ActivityMapleStoryEditView:onTouchBegan(x, y)
    self.touchedInView = true
	if self.actCtl.isInAuto then
		self:showResultDlg(true)
		return false
	end
    return true
end

function ActivityMapleStoryEditView:onTouchMoved(x, y)
    self.touchedInView = false
end

function ActivityMapleStoryEditView:onTouchEnded(x, y)
    if self.touchedInView and self.ui.m_layerPicAni:isVisible() and touchInside(self.ui.m_layerPicAni, x, y) and self.actCtl.exploreState == ActivityMapleStoryExploreState.EXPLORE_STATE_END then
		self:finishAllAni()
    end
end

function ActivityMapleStoryEditView:finishAllAni()
	self.ui.m_nodeBoxAni:removeAllChildren()
	self.ui.m_layerPicAni:setVisible(false)
	self.actCtl.exploreState = ActivityMapleStoryExploreState.EXPLORE_STATE_NOT
end

function ActivityMapleStoryEditView:sendGetEditMapData()
	self.actCtl:sendCmdGetEditViewData(self.actCtl.editInfo.configId)
end

function ActivityMapleStoryEditView:refreshData()
	if next(self.actCtl.editInfo) then
		local picCfg = self.mapCfg.banner
		--探索需要的道具和数量
		local goods = self.mapCfg.action_goods
		local itemCfg = string.split(goods, ";")
		self.itemId = itemCfg[1]
		self.needNum = 0
		if itemCfg[2] ~= nil or itemCfg[2] ~= "" then
			self.needNum = tonumber(itemCfg[2])
		end
		self.autoData["itemid"]=self.itemId
		self.autoData["exp_icon"]=string.format("card_ms_%s_0_icon.png", string.split(picCfg, "_")[2])
	end
end

function ActivityMapleStoryEditView:showResultDlg(canGoOn)
	Dprint("ActivityMapleStoryEditView 2")
	if self.actCtl.isInAuto then
		self:setAutoAniStatus(false)
		local nowtime = getTimeStamp()
		local sec = nowtime - self.nowtime
		self.autoData.time = sec
		self.resetTime = true
		self.actCtl.exploreState = ActivityMapleStoryExploreState.EXPLORE_STATE_NOT
		local view = Drequire("game.activity.MapleStory.ActivityMapleStoryAutoResultDlg"):create(self.autoData)
		if view ~= nil then
			view:setGoOnBtnStatus(canGoOn)
			PopupViewController:addPopupView(view)
		end
	end
end

function ActivityMapleStoryEditView:refreshView()
	if next(self.actCtl.editInfo) then
		local picCfg = self.mapCfg.banner
		
		--探索进度
		if self.isFirstIn then
			self:setProgress()
			self.moveAniName=""
			self.boxOpenAniName=""
			self.boxLoopAniName=""
			self.barAniName="animation"
			if picCfg ~= "" then
				self.moveAniName=string.format("%s_tansuo", picCfg)
				self.boxOpenAniName=string.format("%s_box_open", picCfg)
				self.boxLoopAniName=string.format("%s_box_loop", picCfg)
	
				local cardPic1=string.format("ActivityMapleStory_popup_%s_1.png", picCfg)
				self.ui.m_sprPicAni1_1:setSpriteFrame(CCLoadSprite:call("loadResource", cardPic1))
				self.ui.m_sprPicAni1_1:setAnchorPoint(cc.p(1, 0.5))
	
				local cardPic2=string.format("ActivityMapleStory_popup_%s_2.png", picCfg)
				self.ui.m_sprPicAni1_2:setSpriteFrame(CCLoadSprite:call("loadResource", cardPic2))
				self.ui.m_sprPicAni1_2:setAnchorPoint(cc.p(0, 0.5))
				--banner
				local bannerPic = string.format("bg_ms_tansuo_%s.png", picCfg)
				self.ui.m_sprBanner:setSpriteFrame(CCLoadSprite:call("loadResource", bannerPic))
				--图标
				local icon = string.format("icon_ms_%s.png", picCfg)
				self.ui.m_sprHead:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
				--棋盘
				local boardPic = string.format("bg_ms_gezi_%s.png", picCfg)
				self.ui.m_sprBoard:setSpriteFrame(CCLoadSprite:call("loadResource", boardPic))
			end
			self.oldJTLv = self.actCtl.editInfo.card.cardLv
		end
	
		local tblEff = DataController.LuaEffectController:getMergeEffect(self.actCtl.editInfo.levelEffect)
		--等级属性
		self.arrLevelEffect = ActivityMapleStoryConfig:tblToArray(tblEff)

		--图鉴上面的红点
		self.ui.m_sprRed:setVisible(self.actCtl.editInfo.illustratedRedPoint == "1")
		
		--宝藏属性
		local tblEff1 = DataController.LuaEffectController:getMergeEffect(self.actCtl.editInfo.treasureEffect)
		self.arrTreasureEffect = ActivityMapleStoryConfig:tblToArray(tblEff1)
		-- self.ui:setTableViewDataSource("m_tableView", self.arrTreasureEffect)
	
		self:refreshData()
	
		local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.itemId))
		if toolInfo then
			self:refreshItemNum() --道具数量

			self.ui.m_nodeItem:removeAllChildren()
			self.ui.m_sprItem:setVisible(true)
			self.ui.m_sprItem:setSpriteFrame(CCLoadSprite:call("loadResource", toolInfo:getProperty("icon") .. ".png"))
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprItem, 36, true)
		end

		self.ui.m_lblJingTongLv:setString(self.actCtl.editInfo.card.cardLv)
	
		local power = 0
		for i = 1, #self.actCtl.editInfo.treasureArray do
			local cfgId = self.actCtl.editInfo.treasureArray[i].configId
			local cfgBaseId = self.actCtl.editInfo.treasureArray[i].baseConfigId
			--宝藏图标名字的配置
			local data = ActivityMapleStoryConfig:getTreasureConfig(cfgId)
			power = power + tonumber(data.power)
			data["configId"] = cfgId
			data["mapId"] = self.actCtl.editInfo.configId
			data["curValue"] = self.actCtl.editInfo.treasureArray[i].curValue or "0"
			--坐标&宽度配置
			local posXYCfg = ActivityMapleStoryConfig:getTreasurePosWHConfig(cfgBaseId)
			if next(posXYCfg) then
				local pos = string.split(posXYCfg.position,";")
				data["x"] = pos[1] or 0
				data["y"] = pos[2] or 0
				local size = string.split(posXYCfg.LW,";")
				data["w"] = size[1] or 1
				data["h"] = size[2] or 1
				data["parent"] = self.ui.m_nodeBoardList
				data["show_type"] = ActivityMapleStoryTreasureType.TREASURE_NORMAL
				if self.treasureNode[cfgBaseId] ~= nil then
					data["first_get"] = false
					self.treasureNode[cfgBaseId]:refreshView(data, ActivityMapleStoryTreasureType.TREASURE_NORMAL)
				else
					data["first_get"] = true
					local node = Drequire("game.activity.MapleStory.ActivityMapleStoryTreasureNode"):create(data, ActivityMapleStoryTreasureType.TREASURE_NORMAL)
					node:setPosition(cc.p(ActivityMapleStoryBoardUnitSize.WIDTH*tonumber(data["x"]), ActivityMapleStoryBoardUnitSize.HEIGTH*tonumber(data["y"])))
					self.ui.m_nodeBoardList:addChild(node)
					self.treasureNode[cfgBaseId] = node
				end
			end
		end
		
		--战斗力
		local lvPower = 0
		if self.actCtl.editInfo.levelPower ~= nil then
			lvPower = tonumber(self.actCtl.editInfo.levelPower)
		end
		self.curPower = power + lvPower
		if self.isFirstIn then
			self.oldPower = self.power
			self.oldLevel = self.actCtl.editInfo.level
		end
		local power = self.actCtl:getSingleMapleStoryPower(self.mapCfg.level_id, self.actCtl.editInfo.level, self.actCtl.editInfo.treasureArray)
		if power > 0 then
			if PowerCtrl:isOpenUpgradeFlyPower() then
				if self.m_showPowerAni == true then
					local subPower = power - self.curTempPower
					PowerCtrl:getInstance():showPowerAni(self, subPower)
				end
			end
			self.curPower = power
		end
		self.curTempPower = power
		
		self:refreshPower(tostring(self.curPower), "")
		--战斗力飘窗
		if self.isFirstIn == false and self.curPower > self.oldPower then 
			-- local  flyNode = self:flyNumAtBuild(tonumber(self.curPower) - tonumber(self.oldPower),cc.c3b(18,195,38),ccp(0,0),100)
			-- self.ui.m_nodePowerAni:addChild(flyNode)
			self:runEnergyScaleAction(self.ui.m_pLabelNowPower, 0)
		end
		self.oldPower = self.curPower
		self.isFirstIn = false
	end
	self.m_showPowerAni = false
end

function ActivityMapleStoryEditView:flyNumAtBuild(num,color,pos,offestY)


	local function recursiveFadeOut(node, duration)
		node:runAction(cc.FadeOut:create(duration))
		local children = node:getChildren()
		for _, child in ipairs(children) do
			recursiveFadeOut(child, duration)
		end
	end

	local function getResTextNode(num,color, pos)
	   -- body
	   local fontNode =  cc.Node:create()
	   fontNode:setPosition(ccp(pos.x,pos.y))

	   local bg = CCLoadSprite:call("createSprite","icon_ms_power_bg1.png")
	   bg:setScaleX(0.5)
	   fontNode:addChild(bg)


	   local spr = CCLoadSprite:call("createSprite","icon_mxd_power.png")
	   spr:setScale(0.35)
	   spr:setAnchorPoint(ccp(1,0.5))
	   fontNode:addChild(spr)

	 
	   local lbl = CCLabel:create()
	   lbl:setSystemFontSize(20)
	   lbl:setAnchorPoint(cc.p(0, 0.5))
	   lbl:setColor(color)
	   lbl:setString("+"..num)
	   fontNode:addChild(lbl)


	
	   local function callBack()
		   fontNode:stopAllActions()
		   fontNode:removeFromParent()
		 
	   end
   
	   local moveto = cc.MoveTo:create(1, cc.p(pos.x, pos.y + offestY))
	   local func = cc.CallFunc:create(callBack)
	  -- local fade_out = cc.FadeOut:create(0.3)
	   recursiveFadeOut(fontNode, 1.5)
	   local sequence = cc.Sequence:create(moveto,func)
	   fontNode:runAction(sequence)
	   

	   return fontNode
   end 

   return getResTextNode(num,color, pos)
	  
end 

function ActivityMapleStoryEditView:showExpAnimation()
	local aniName = string.format("maoxiandao_lizi_%s", self.mapCfg.banner)
    -- 动画
    local node = Utils.createParticle(aniName)
	local pos = ccp(self.ui.m_nodeExpAni:getContentSize().width/2, -50)
    node:setPosition(pos)
    self.ui.m_nodeExpAni:addChild(node)
    local beziercofig = {}
    -- end
    local endx = self.ui.m_nodeExpAni:getContentSize().width/2
    local endy = self.ui.m_nodeInfo:getPositionY() - 40
	beziercofig[3] = cc.p(endx,endy)
    --cc.p(endx,endy)
    -- control
    beziercofig[1] = cc.p(pos.x+50, pos.y/2)
    beziercofig[2] = beziercofig[1]
    local forward = cc.BezierTo:create(0.5, beziercofig)
    forward = tolua.cast(forward, "cc.ActionInterval")
    node:runAction(cc.Sequence:create(cc.DelayTime:create(0.1),forward, cc.CallFunc:create(function ()
		self.ui.m_nodeExpAni:removeAllChildren()
		self:showBarAni()
		--探索进度
		self:setProgress()
    end), cc.RemoveSelf:create()))
end

function ActivityMapleStoryEditView:setProgress()
	--探索进度
	local percent = self:getBarPercent()
	self.ui.m_sprProgress:setScaleX(percent)
	if tonumber(self.actCtl.editInfo.level) >= tonumber(self.mapCfg.max_level) and tonumber(self.actCtl.editInfo.card.levelExp) >= tonumber(self.actCtl.editInfo.card.maxLevelExp) then
		self.ui.m_lblProgress:setString("MAX")
	else
		self.ui.m_lblProgress:setString(string.format("%s/%s", self.actCtl.editInfo.card.levelExp, self.actCtl.editInfo.card.maxLevelExp))
	end
	--等级
	self.ui.m_lblLevel:setString(self.actCtl.editInfo.level)

	if not self.isFirstIn and tonumber(self.oldLevel) < tonumber(self.actCtl.editInfo.level) then
		self:showLevelFlyAni()
		self.oldLevel = self.actCtl.editInfo.level
	end

	if self.m_tmpLevel ~= tonumber(self.actCtl.editInfo.level) then 
		self:runEnergyScaleAction(self.ui.m_lblLevel, tonumber(self.actCtl.editInfo.level) - self.m_tmpLevel)
		self.m_tmpLevel = tonumber(self.actCtl.editInfo.level)
	end 
end

function ActivityMapleStoryEditView:showLevelFlyAni()
	local text = ""
	local index = 0
	local level = tonumber(self.oldLevel+1)
	for i = tonumber(self.oldLevel+1), tonumber(self.actCtl.editInfo.level), 1 do
		
		local function popResult()
			if level > tonumber(self.actCtl.editInfo.level) then
				return
			end
			local  data = self.adventureConfig[self.mapCfg.level_id][tostring(level)]
			if next(data) then
				for k, v in pairs(data) do
					local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(k))
					local value = DataController.LuaEffectController:getEffectFormatStr(k, v)
					text = desc..value
					local  flyNode = self:flyLvEffectBuild(text, cc.WHITE, ccp(0, -50), 200)--cc.c3b(165, 255, 59)
					self.ui.m_nodeLvAni:addChild(flyNode)
				end
			end
			level = level + 1
		end
		runTimeDelayFunc(self,popResult,0.2*index)
		index = index + 1
		
	end
	
end

function ActivityMapleStoryEditView:flyLvEffectBuild(text, color, pos, offestY)


	local function recursiveFadeOut(node, duration)
		node:runAction(cc.FadeOut:create(duration))
		local children = node:getChildren()
		for _, child in ipairs(children) do
			recursiveFadeOut(child, duration)
		end
	end

	local function getResTextNode(text, color, pos)
	   -- body
	   local fontNode =  cc.Node:create()
	   fontNode:setPosition(ccp(pos.x,pos.y))

	   local lbl = CCLabel:create()
	   lbl:setSystemFontSize(24)
	   lbl:setAnchorPoint(cc.p(0.5, 0.5))
	   lbl:setColor(color)
	   lbl:setString(text)
	   fontNode:addChild(lbl)

	   local function callBack()
		   fontNode:stopAllActions()
		   fontNode:removeFromParent()
		 
	   end
	   local function callBack1()
		recursiveFadeOut(fontNode, 1)
	  
	end
   
		local func1 = cc.CallFunc:create(callBack1)
	   local sequenceD = cc.Sequence:create(cc.DelayTime:create(1), func1)
	   local moveto = cc.Spawn:create(sequenceD, cc.MoveTo:create(2, cc.p(pos.x, pos.y + offestY)))
	   local func = cc.CallFunc:create(callBack)
	  -- local fade_out = cc.FadeOut:create(0.3)
	   
	   local sequence = cc.Sequence:create(moveto,func)
	   fontNode:runAction(sequence)
	   

	   return fontNode
   end 

   return getResTextNode(text,color, pos)
	  
end 

function ActivityMapleStoryEditView:upgradeTreasureSucc()
	if next(self.actCtl.editInfo) then
		self.m_showPowerAni = true
		self:refreshView()
	end
end

function ActivityMapleStoryEditView:runFinished(data)
	if data == nil then
		return
	end
	local tbl = dictToLuaTable(data)
	Dprint("ActivityMapleStoryEditView 1")
	local mapView = tbl.mapView or {}
	local tid = tbl.tid or ""
	--棋盘是否已经存在该宝藏
	--self.alreadyExist = false
	self.getNew = true
	local exp = tbl.exp and tonumber(tbl.exp) or 0
	self.canNext = tbl.canNext
	self.realTimes = tbl.realTimes
	if next(mapView) then
		local tid_arr = string.split(tid,"|")
		local is_special = false
		local is_normal = false
		local d_arr = {}
		for k, v in pairs(tid_arr) do
			if table.isNilOrEmpty(d_arr[v]) then
				d_arr[v] = {}
			end
			table.insert(d_arr[v],v)
		end
		self.resultTreasureArr = {}
		for k, v in pairs(d_arr) do
			local isNew = true
			for i = 1, #self.actCtl.editInfo.treasureArray do
				local cfgId = self.actCtl.editInfo.treasureArray[i].baseConfigId
				if k == cfgId then
					--self.alreadyExist = true
					isNew = false
					break
				end
			end
			if isNew then
				self.getNew = true
			end
			self.actCtl.editInfo = tbl.mapView
			--self:setProgress()
			local resultTreasureData = ActivityMapleStoryConfig:getTreasureConfig(k) --探索到的宝藏信息
			resultTreasureData["num"] = #v
			if tonumber(resultTreasureData.type) == ActivityMapleStoryEventType.EVENT_SPERIAL then --特殊事件
			
				resultTreasureData["first_get"] = isNew

				if self.autoData["list"] == nil then
					self.autoData["list"] = {}
				end
		
				local isFind = false
				for k,v1 in ipairs(self.autoData["list"] or {}) do
					if v1.id == resultTreasureData.id then
						self.autoData["list"][k]["num"] = self.autoData["list"][k]["num"]+ #v
						isFind = true
						break
					end
				end
		
				if isFind == false then
					local dataT = {}
					dataT["id"] = resultTreasureData.id
					dataT["base_id"] = resultTreasureData.base_id
					dataT["num"] = #v
					dataT["icon"] = resultTreasureData.icon
					--self.autoData["list"][self.resultTreasureData.id] = dataT
					table.insert(self.autoData["list"], dataT)
				end
				is_special = true
				self.resultTreasureData = resultTreasureData
				table.insert(self.resultTreasureArr,resultTreasureData)
			else --普通事件
				is_normal = true
			end
	
		end

		self.isSpecialEvent = is_special
		self.isNormalEvent = is_normal
		if is_special then
			self:showTwoCardAni()
		end
		if not is_special then
			self.actCtl.exploreState = ActivityMapleStoryExploreState.EXPLORE_STATE_NOT
		end
		if is_normal then
			self:showNormalEvent()
		end
		
		self.autoData["exp"] = (self.autoData["exp"] and self.autoData["exp"] or 0) + exp
		self.autoData["itemcount"] = self.autoData["itemcount"] + self.realTimes*self.needNum 
		self.autoData["costSelectNum"] = self.autoData["costSelectNum"] + self:getActualCount()
		self:refreshData()
		-- self.autoData["exp"] = self.autoData["exp"] + 1
		self:showMoveAni() --显示事件动画
	end
end

function ActivityMapleStoryEditView:showNormalEvent()
	-- todo resultTreasureData 原来一次只能挖一个 现在是可选多个 这块需要看怎么改 
	if not self.actCtl.isInAuto then
		local cardCfg = ActivityMapleStoryConfig:getCardConfig(self.actCtl.editInfo.cardId)
		local event = {}
		--if tonumber(self.resultTreasureData.type) == ActivityMapleStoryEventType.EVENT_NORMAL then
			event = string.split(cardCfg.regular_event or "", "|")
		-- elseif tonumber(self.resultTreasureData.type) == ActivityMapleStoryEventType.EVENT_SPERIAL then
		-- 	event = string.split(cardCfg.special_event or "", "|")
		-- end

		local idx = math.random(1, #event)
		local eventOne = string.split(event[idx], ";")
		local eventCfg = ActivityMapleStoryConfig:getEventConfig(eventOne[1])
		CCCommonUtilsForLua:call("flyHint","", "", getLang(eventCfg.desc))
	end

	
	
	
	self:showExpAnimation()
	self.m_showPowerAni = true
	self:refreshView()
	if self.actCtl.isInAuto and self.isSpecialEvent == false then
		self.ui.m_nodeResult:stopAllActions()
		self.ui.m_nodeResult:runAction(cc.Sequence:create(cc.DelayTime:create(1), cc.CallFunc:create(function ()
			self:exploreAgain()
		end)))
	end
end

--双卡动画
function ActivityMapleStoryEditView:showTwoCardAni()
	self.ui.m_layerPicAni:setVisible(true)
	self.ui.m_nodePicAni1:setVisible(true)
	self.ui.m_nodeBoxAni:removeAllChildren()

	self.ui.m_sprPicAni1_1:stopAllActions()
	self.ui.m_sprPicAni1_2:stopAllActions()
	self.ui.m_sprPicAni1_1:setScale(0)
	self.ui.m_sprPicAni1_2:setScale(0)

	self.ui.m_sprPicAni1_1:runAction(cc.Sequence:create(cc.ScaleTo:create(0.15, 1.1), cc.ScaleTo:create(0.15, 1), cc.DelayTime:create(0.2), cc.CallFunc:create(function ()
		self.ui.m_sprPicAni1_2:runAction(cc.Sequence:create(cc.ScaleTo:create(0.15, 1.1), cc.ScaleTo:create(0.15, 1), cc.DelayTime:create(0.6), cc.CallFunc:create(function ()
			self.ui.m_sprPicAni1_1:setScale(0)
			self.ui.m_sprPicAni1_2:setScale(0)
			self:showBoxOpenAni()
		end)))
    end)))
end

--自动探索循环动画
function ActivityMapleStoryEditView:showAutoBtnAni()
	self.ui.m_nodeAutoAni:removeAllChildren()
	local ani = utils.createSpine("ActivityMapleStory_auto", "animation")
	if ani then
		self.ui.m_nodeAutoAni:addChild(ani)
	end
end

--banner前进动画
function ActivityMapleStoryEditView:showMoveAni()
	self.ui.m_nodeMoveAni:removeAllChildren()
	local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/ActivityMapleStory_move.json"
    local _spineAtlas = _rootPath .. "sk_ActivityMapleStory_move.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local ani = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if ani then
			ani:setAnchorPoint(cc.p(0,1))
            ani:setAnimation(0,self.moveAniName, false)
            ani:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
            self.ui.m_nodeMoveAni:addChild(ani)
			self.moveAni = ani
        end
    end
end

--进度条流光动画
function ActivityMapleStoryEditView:showBarAni()
	local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/ActivityMapleStory_liuguang.json"
    local _spineAtlas = _rootPath .. "sk_ActivityMapleStory_liuguang.atlas"
	local percent = self:getBarPercent()
	self.ui.m_barAniNode:setScaleX(percent)
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
		if self.barAni == nil then
			local ani = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
			if ani then
				self.ui.m_barAniNode:addChild(ani)
				ani:setScaleX(0.85)
				ani:setTimeScale(1.5)
				ani:setPosition(ccp(self.ui.m_barAniNode:getContentSize().width/2, self.ui.m_barAniNode:getContentSize().height/2))
				self.barAni = ani
			end
		end

		if self.barAni then
			self.barAni:setAnchorPoint(cc.p(0,1))
			self.barAni:setAnimation(0,self.barAniName, false)
			self.barAni:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
		end
    end
end

--打开宝箱动画
function ActivityMapleStoryEditView:showBoxOpenAni()
	self.ui.m_nodeBoxAni:removeAllChildren() 
	local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. string.format("skinparticle/ActivityMapleStory_openbox_dao%d.json", self.idx)
    local _spineAtlas = _rootPath .. string.format("sk_ActivityMapleStory_openbox_dao%d.atlas",self.idx)
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local ani = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if ani then
            ani:setAnimation(0, self.boxOpenAniName, false)
            ani:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
            self.ui.m_nodeBoxAni:addChild(ani)
			self.boxOpenAni = ani
        end
    end
end

--打开宝箱后，保持宝箱开启状态动画
function ActivityMapleStoryEditView:showBoxLoopAni()
	self.ui.m_nodeBoxAni:removeAllChildren()
	local ani = utils.createSpine(string.format("ActivityMapleStory_openbox_dao%d", self.idx), self.boxLoopAniName)
	self.boxLoopAni = ani
	self.ui.m_nodeBoxAni:addChild(ani)

	self:showBoxHideAni()
	self:showResultTreasure()
end

--精通入口动画
function ActivityMapleStoryEditView:showJingTongEnterTipsAni(isShow)
	if self.jtTipsAni == nil then
		local ani = utils.createSpine("ActivityMapleStory_jingtong_enter_ani", "animation")
		self.jtTipsAni = ani
		if ani ~= nil then
			self.ui.m_nodeJTEnter:addChild(ani)
		end
	end
	if self.jtTipsAni ~= nil then
		self.jtTipsAni:setVisible(isShow)
	end
	if isShow then
		CCCommonUtilsForLua:call("flyHint","", "", getLang("52792780"))
	end
end

--显示获取的宝藏
function ActivityMapleStoryEditView:showResultTreasure()
	local h_count = 1
	local maxCount = 7
	for i = maxCount, 1, -1 do
		if #self.resultTreasureArr/i >= 1 then
			h_count = i
			break
		end
	end
	local layerBg = CCLoadSprite:call("createScale9Sprite", "Common666_frame_02png.png")
	layerBg:setAnchorPoint(cc.p(0.5, 0.5))
	--layerBg:setOpacity(115)
	layerBg:ignoreAnchorPointForPosition(false)
	local height =  math.ceil(#self.resultTreasureArr/maxCount) * 80
	layerBg:setPreferredSize(cc.size(176*h_count*3/4,height))
	local add_y = math.floor(#self.resultTreasureArr/(maxCount+1)) * 70 * -1
	layerBg:setPosition(cc.p(0, 160+add_y))
	self.ui.m_nodeBoxAni:addChild(layerBg)

	local node = CCNode:create()
	node:setAnchorPoint(ccp(0.5,0.5))
	local w = 70*h_count
	local h =  math.ceil(#self.resultTreasureArr/h_count) * 70
	node:setContentSize(cc.size(w,h))
	node:setPosition(ccp(40,200))
	self.ui.m_nodeBoxAni:addChild(node)

	

	for key, v in pairs(self.resultTreasureArr) do
		local iconSpr = CCLoadSprite:createSprite(string.format("%s_icon.png", v.icon))
		iconSpr:setAnchorPoint(cc.p(0.5, 0.5))
		iconSpr:setScale(0.9)
		local y = math.floor(key /(maxCount + 1 ))  * -70
		local x = (key - 1) % maxCount  * 80
		iconSpr:setPosition(cc.p(x,y))
		iconSpr:setOpacity(255);
		iconSpr:stopAllActions()
		node:addChild(iconSpr)

	

		local label = cc.Label:create()
		label:setString("x"..tostring(v.num))
		label:setSystemFontSize(18)
		label:setColor(cc.c3b(255, 255, 255))
		label:setPosition(cc.p(x + 20, y-30))
		label:setAnchorPoint(cc.p(0, 0.5))
		node:addChild(label)
	end
	

	-- local effectData = ActivityMapleStoryConfig:getTreasureConfig(self.resultTreasureData.id)
	-- local effect = string.split(effectData.effect, "|")
	-- local effectValue = string.split(effectData.effect_num, "|")
	-- for i = 1, #effect do
	-- 	local effectId = effect[i]
	-- 	local effectNum = "0"
	-- 	if effectValue[i] == "" then
	-- 		effectNum = "0"
	-- 	else
	-- 		effectNum = effectValue[i]
	-- 	end

	-- 	local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(effectId))
	-- 	local curValue = DataController.LuaEffectController:getEffectFormatStr(effectId, effectNum)

	-- 	local lblTxt = cc.LabelTTF:create("", "Helvetica", 22)
	-- 	lblTxt:setColor(cc.WHITE)
	-- 	lblTxt:setPosition(cc.p(0, 150 - 20*i))
	-- 	lblTxt:ignoreAnchorPointForPosition(false)
	-- 	lblTxt:setAnchorPoint(cc.p(0.5, 1))
	-- 	lblTxt:setString(desc..curValue)
	-- 	self.ui.m_nodeBoxAni:addChild(lblTxt)
	-- end

	if self.actCtl.isInAuto then
		node:runAction(cc.Sequence:create(cc.ScaleTo:create(0.2, 1), cc.DelayTime:create(1), cc.CallFunc:create(function ()
			self.ui.m_nodeBoxAni:removeAllChildren()
			--self:showExpAnimation()
			for key, v in pairs(self.resultTreasureArr) do
				if v ~= nil and self.treasureNode[v.base_id] ~= nil and self.treasureNode[v.base_id].data ~= nil then
					if not self.treasureNode[v.base_id].data.first_get then
						self.treasureNode[v.base_id]:showFlash()
						self.treasureNode[v.base_id].data.first_get = false
					end
				end
			end

			self.m_showPowerAni = true

			self:refreshView()
			self:exploreAgain()
		end)))
	else
		node:runAction(cc.Sequence:create(cc.ScaleTo:create(0.2, 1), cc.DelayTime:create(2), cc.CallFunc:create(function ()
			node:setScale(1.0)
			self.actCtl.exploreState = ActivityMapleStoryExploreState.EXPLORE_STATE_END
			self:finishAllAni()
			for key, v in pairs(self.resultTreasureArr) do
				if v ~= nil and self.treasureNode[v.base_id] ~= nil and self.treasureNode[v.base_id].data ~= nil then
					if not self.treasureNode[v.base_id].data.first_get then
						self.treasureNode[v.base_id]:showFlash()
						self.treasureNode[v.base_id].data.first_get = false
					end
				end
			end
			
		end)))
	end
	if self.getNew then
		--CCCommonUtilsForLua:call("flyHint","", "", getLang("52792750"))
	--else
		CCCommonUtilsForLua:call("flyHint","", "", getLang("52247566"))
	end
end

function ActivityMapleStoryEditView:exploreAgain()
	-- if tonumber(self.oldJTLv) < tonumber(self.actCtl.editInfo.card.cardLv) then
	-- 	self.oldJTLv = self.actCtl.editInfo.card.cardLv
	-- 	self:showResultDlg(false)
	-- 	self:setAutoAniStatus(false)
	-- 	self:showJingTongEnterTipsAni(true)
	-- 	return
	-- end
	local selectCount = self:getActualCount()
	local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.itemId))
	self.OwnNum = toolInfo:call("getCNT")
	local needNum = self.needNum * selectCount

	if  self.OwnNum < needNum then
		self:showResultDlg(false)
		self:setAutoAniStatus(false)
		return
	end

	if self.canNext == "1" or self.canNext == nil then
		self.oldJTLv = self.actCtl.editInfo.card.cardLv
		self:doExplore()
	else
		self:showResultDlg(false)
		self:setAutoAniStatus(false)
		CCCommonUtilsForLua:call("flyHint","", "", getLang("52792780"))
	end
end

-- spine动画回调
function ActivityMapleStoryEditView:spineEventHandler(event)
	if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		--MyPrint("spineEventHandler called，=" ,ani_name)
		
		if ani_name == self.boxOpenAniName then
			self.m_showPowerAni = true
			self:refreshView()
			self:showBoxLoopAni()
		end

	elseif  event ~= nil and event.type == "event" then
		if event.eventData.name == "hit" then

		end
	end
end

function ActivityMapleStoryEditView:showBoxHideAni()
	if self.boxLoopAni then
		self.boxLoopAni:runAction(cc.Sequence:create(cc.DelayTime:create(1), cc.FadeTo:create(1, 0), cc.CallFunc:create(function ()
			self.boxLoopAni:removeAllChildren()
		end)))
	end
end

--点击帮助
function ActivityMapleStoryEditView:onBtnHelpClick()
	if not self:canOperate() then
		return
	else
		self.ui.m_layerPicAni:setVisible(false)
	end

	local params = {}
	params.title = getLang("140072")
    params.info = getLang("52792733")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function ActivityMapleStoryEditView:runEnergyUpactionAction(num,dy)
	
	local node = cc.Node:create()
    local t_name = cc.LabelTTF:create()
    
	dy = num >= 0 and  -dy or dy
	t_name:setColor(num >= 0 and cc.c3b(0,255,0)  or cc.c3b(255,0,0))
	local str  = num >= 0 and "+"..num or num
	t_name:setFontSize(22)
	t_name:setAnchorPoint(cc.p(1,0.5))
    t_name:setString(str)
	node:addChild(t_name)
   
	
	self.ui.m_lblLevel:addChild(node)

	local function callBack()
	   node:removeFromParent()
	end 

	local moveto = cc.MoveTo:create(0.5, cc.p(0, -dy))
	local func = cc.CallFunc:create(callBack)
	local sequence = cc.Sequence:create(moveto, func)
	node:runAction(sequence)

end

function ActivityMapleStoryEditView:runEnergyScaleAction(node,num)

	local currScale = node:getScale()
	local scaleTo = cc.ScaleTo:create(0.2,1.2)
	local scaleTo1 = cc.ScaleTo:create(0.2,0.8)
	local scaleTo2 = cc.ScaleTo:create(0.2,currScale)

	local function callback()
		node:stopAllActions()
		node:setScale(currScale)
	end 

	local function callback1()
	--	self:runEnergyUpactionAction(num,30)
	end 

    local func = cc.CallFunc:create(callback)
	local func1 = cc.CallFunc:create(callback1)
	local sequence = cc.Sequence:create(scaleTo,func1,scaleTo1,scaleTo2,func)
	node:runAction(sequence)

end

--点击提示
function ActivityMapleStoryEditView:onBtnTipsClick()
	if not self:canOperate() then
		return
	else
		self.ui.m_layerPicAni:setVisible(false)
	end
	
	local params = {}
    params.title = getLang("52792718")
    params.arrEffect = self.arrLevelEffect

	local  editInfo = self.actCtl.editInfo
    local view = Drequire("game.activity.MapleStory.ActivityMapleStoryPropertyDlgNew"):create(params,self.arrTreasureEffect,editInfo)
    PopupViewController:addPopupView(view)
end

--点击翻转
function ActivityMapleStoryEditView:onBtnFlipClick()
	if not self:canOperate() then
		return
	else
		self.ui.m_layerPicAni:setVisible(false)
	end
	
	if self.ui.m_nodeBoard:isVisible() then
		self.ui.m_nodeBoard:setVisible(false)
		self.ui.m_nodeAtt:setVisible(true)
	else
		self.ui.m_nodeBoard:setVisible(true)
		self.ui.m_nodeAtt:setVisible(false)
	end
end

--点击自动探索
function ActivityMapleStoryEditView:onBtnAutoClick()
	if not self:canOperate() then
		return
	end

	self.ui.m_nodeBoard:setVisible(true)
	self.ui.m_nodeAtt:setVisible(false)
	self.ui.m_layerPicAni:setVisible(false)

	local percent = self:getBarPercent()
	percent = percent*100
	local perStr = string.format("%.2f%%", percent*100)
	LogController:postEventLog("BI_MAPLE_STORY_AUTO",{uid = PlayerInfoController:getUid(), time=getTimeStamp(), map_id=self.actCtl.editInfo.configId, rate=perStr})
	
	self:setAutoAniStatus(true)
	if self.resetAuto then
		self:resetAutoData()
	end
	if self.resetTime == true then
		self.nowtime = getTimeStamp()
	end
	
	self:doExplore()
end

function ActivityMapleStoryEditView:setAutoAniStatus(isAuto)
	self.ui.m_nodeAutoAni:removeAllChildren()
	if isAuto then
		self:showAutoBtnAni()
		self.actCtl.isInAuto = true
	else
		self.actCtl.isInAuto = false
		self.actCtl.exploreState = ActivityMapleStoryExploreState.EXPLORE_STATE_NOT
	end
	self.ui.m_sprAuto:setVisible(not isAuto)
	self.ui.m_btnAtt:setEnabled(not isAuto)
	self.ui.m_btnUse:setEnabled(not isAuto)
	self.ui.m_btnAuto:setEnabled(not isAuto)
	self.ui.m_btnBook:setEnabled(not isAuto)
	self.ui.m_btnHelp:setEnabled(not isAuto)
	self.ui.m_btnTips:setEnabled(not isAuto)
end

function ActivityMapleStoryEditView:getBarPercent()
	local percent = tonumber(self.actCtl.editInfo.card.levelExp)/tonumber(self.actCtl.editInfo.card.maxLevelExp)
	if percent < 0 then
		percent = 0.0
	elseif percent > 1 then
		percent = 1.0
	end
	return percent
end

--点击精通
function ActivityMapleStoryEditView:onBtnAttClick()
	if not self:canOperate() then
		return
	else
		self.ui.m_layerPicAni:setVisible(false)
	end
	self:showJingTongEnterTipsAni(false)
	
	local view = Drequire("game.activity.MapleStory.ActivityMapleStoryJingTongView"):create(self.actCtl.editInfo)
	PopupViewController:addPopupInView(view)
end

--选择特索次数
function ActivityMapleStoryEditView:onSelecClick()
	if self.actCtl.isInAuto then
		self:showResultDlg(true)
		return 
	end
	self.selectIndex = self.selectIndex + 1
	if self.selectIndex > #self.m_selectCount then
		self.selectIndex = 1
	end
	if self.m_animationObj then
		self.m_animationObj:stopAllActions()
		self.m_animationObj = nil
		self.ui.m_aniNode:removeAllChildren()
	end
	cc.UserDefault:getInstance():setIntegerForKey(self.saveKey, self.selectIndex)
	self.ui.m_lblSelectCount:setString("X"..tostring(self.m_selectCount[self.selectIndex]))
	self:refreshItemNum()
end

--点击探索
function ActivityMapleStoryEditView:onBtnUseClick()
	if not self:canOperate() then
		return
	end
	
	self.ui.m_nodeBoard:setVisible(true)
	self.ui.m_nodeAtt:setVisible(false)
	self.ui.m_layerPicAni:setVisible(false)
	self:doExplore()
end

--探索
function ActivityMapleStoryEditView:doExplore()
	-- if tonumber(self.actCtl.editInfo.level) >= tonumber(self.mapCfg.max_level) then
	-- 	self:setAutoAniStatus(false)
	-- 	CCCommonUtilsForLua:call("flyHint","", "", getLang("52792751"))
	-- 	return
	-- end

	self.ui.m_layerPicAni:setVisible(false)
	local selectCount = self:getActualCount()

	local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.itemId))
	self.OwnNum = toolInfo:call("getCNT")
	local needNum = self.needNum * selectCount
	
	if  self.OwnNum >= needNum  then
		if next(self.actCtl.editInfo) then
			self.costItemNum = self.needNum * selectCount
	
			self.actCtl.exploreState = ActivityMapleStoryExploreState.EXPLORE_STATE_START
			self.actCtl:sendCmdRunNew(self.actCtl.editInfo.configId,selectCount)
		end
	else
		CCCommonUtilsForLua:call("flyHint","", "", getLang("52792737"))
		self:setAutoAniStatus(false)
	end
end
-- 实际可选数量
function ActivityMapleStoryEditView:getActualCount()
	local selectCount = self.m_selectCount[self.selectIndex]
	-- if self.needNum * selectCount > self.OwnNum and self.needNum <= self.OwnNum then
	-- 	selectCount = self.OwnNum / self.needNum 
	-- elseif self.needNum > self.OwnNum then
	-- 	selectCount = 0
	-- end
	return selectCount 
end

--点击增加探索道具
function ActivityMapleStoryEditView:onBtnAddClick()
	if not self:canOperate() then
		return
	else
		self.ui.m_layerPicAni:setVisible(false)
	end
	
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local view = ItemGetMethodView:create(self.itemId)
	if view then
		view:resetTitle("")
		PopupViewController:call("addPopupView", view)
	end
end

--点击图鉴
function ActivityMapleStoryEditView:onBtnBookClick()
	if not self:canOperate() then
		return
	else
		self.ui.m_layerPicAni:setVisible(false)
	end
	
	local view = Drequire("game.activity.MapleStory.ActivityMapleStoryBookView"):create(self.actCtl.editInfo.configId)
	PopupViewController:addPopupInView(view)
end

function ActivityMapleStoryEditView:canOperate()
	local canOp = true
	if self.actCtl.exploreState ~= ActivityMapleStoryExploreState.EXPLORE_STATE_NOT or self.actCtl.isInAuto then
		canOp = false
	end
	return canOp
end

function ActivityMapleStoryEditView:refreshPower(nowPower,nextPower)

	self.ui.m_pLabelNowPower:setString(self:getFormatNum(nowPower))
 
	 if nextPower ~= "" then 
 
		 local addPower = tonumber(nextPower) - tonumber(nowPower)
		 if addPower > 0 then
			 self.ui.m_pLabelAddPower:setString("+"..addPower)
		 end 
	 else
		 self.ui.m_pLabelAddPower:setString("")
	 end 
	 
	 local len = self.ui.m_pLabelNowPower:getContentSize().width
	 local len1 = self.ui.m_pLabelAddPower:getContentSize().width
 
	 local width = len + len1 + 60
	  
	 self.ui.m_pLabelAddPower:setPositionX(self.ui.m_pLabelNowPower:getPositionX() + len)
 
	 local posX = self.ui.m_pNodePower:getPositionX()
	 
	 self.ui.m_pNodePower:setPositionX( - width/2)
 end 

function ActivityMapleStoryEditView:refreshItemNum()
	local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.itemId))
	if toolInfo then
		self.OwnNum = toolInfo:call("getCNT")
		local needNum = self.needNum * self:getActualCount()
		self.ui.m_lblCount:setString(string.format("%d/%d", self.OwnNum, needNum))
		if self.OwnNum >= needNum then
			self.ui.m_lblCount:setColor(cc.WHITE)
		else
			self.ui.m_lblCount:setColor(cc.RED)
		end
	end
end

function ActivityMapleStoryEditView:getFormatNum(num)
	if num == nil then
		return "0"
	end

	num = tostring(num)
	local _text = ""

	for i = string.len(num), 0, -3 do
		local _index = i - 2
		if _index > 0 then
			if _index == 1 then
				_text = string.sub(num, 1, i) .. _text
			else
				_text = "," .. string.sub(num, _index, i) .. _text
			end
		else
			_text = string.sub(num, 1, i) .. _text
		end
	end
	Dprint("CivilizationTimeLimitedController:getNumFormat", string.len(num), num, _text)
	return _text
end
return ActivityMapleStoryEditView