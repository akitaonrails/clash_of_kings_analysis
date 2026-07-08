-- 天空之境主界面
local Utils = Drequire('game.formationTrain.utils.Utils')
local TheHeavensMainView = class("TheHeavensMainView",
	function()
		return PopupBaseView:create()
	end
)
TheHeavensMainView.__index = TheHeavensMainView
local EXCHANGE_ID = "765986"
local MSG_TOOL_CHANGE = "msg.tool.change"

function TheHeavensMainView:create(toView, lastInfoData, goPara)
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavens_face")
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavens_face2")
	CCLoadSprite:call("doResourceByCommonIndex", 600, true)
	cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/dungeon_bg_face.plist')
	local isV2open = self.getMgrIns():isUIV2Open()
	if not toView and self.getMgrIns():isUIV2NewOpen() then
		toView = "discovery"
	end
	local viewClass = isV2open and (toView == "discovery" and Drequire("game.TheHeavens.TheHeavensDiscoveryView") or Drequire("game.TheHeavens.TheHeavensLevelUpView")) or self
	local ccbName = isV2open and (toView == "discovery" and "TheHeavensMainViewV2_dis.ccbi" or "TheHeavensMainViewV2.ccbi") or "TheHeavensMainView.ccbi"
	
	local _ui_class = Drequire("game.TheHeavens.TheHeavensMainView_ui")
	if isV2open then
		_ui_class = toView == "discovery" and Drequire("game.TheHeavens.TheHeavensMainViewV2_dis_ui") or Drequire("game.TheHeavens.TheHeavensMainViewV2_ui")
	end

	if self.getMgrIns():isUIV2NewOpen() then
		_ui_class = toView == "discovery" and Drequire("game.TheHeavens.TheHeavensDiscoveryViewV2_ui") or Drequire("game.TheHeavens.TheHeavensLevelUpViewV2_ui")
		viewClass = toView == "discovery" and Drequire("game.TheHeavens.TheHeavensDiscoveryViewV2") or Drequire("game.TheHeavens.TheHeavensLevelUpView")
		ccbName = toView == "discovery" and "TheHeavensDiscoveryViewV2.ccbi" or "TheHeavensLevelUpViewV2.ccbi"
	end

	local view = viewClass.new()
	view.m_lastInfoData = lastInfoData
	_ui_class:create(view, 0, nil ,ccbName)
	if view:initView(toView,lastInfoData,goPara) then
		return view
	else
		return nil
	end
end

function TheHeavensMainView.getMgrIns()
	return require("game.TheHeavens.TheHeavensController").getInstance()
end

function TheHeavensMainView:initView()
	-- 适配
	if self.ui.m_nodeBg then
		local scale = cc.Director:getInstance():getIFWinSize().height / 1136
		scale = math.max(1, scale)
		self.ui.m_nodeBg:setScale(scale)
	end
	if FunOpenController:isUnlock("fun_keyLand", true) then
		CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
		return true
	end
	return false
end

function TheHeavensMainView:initData()
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.thCtrl:getLevelConfig()
	self.endTime = 0
	self.chooseHeadId="0" 
	self.chooseDragonId="0"
	self.thCtrl.chooseRw={}
	self.curLevel = 0
	self.thCtrl.exploreStatus = -1
	self.thCtrl.selectIndex = -1
	self.exploreTime = 0
	self.thCtrl.luckyConfig = {}
	self.exploreLv = 0
	self.thCtrl.addItemBuff = 1 + CCCommonUtilsForLua:call("getStateEffectValueByNum", 5971)/100
end

function TheHeavensMainView:sendCmdGetData()
	self.thCtrl:requestTheHeavensInfoData()
end

function TheHeavensMainView:updateNumber()
	self.m_toolChange = true
end

function TheHeavensMainView:onCloseGetView()
	if self.m_toolChange then
		self:sendCmdGetData()
	end
end

function TheHeavensMainView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "MsgTheHeavensInfoCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgTheHeavensGetExporeRewardCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgTheHeavensStartExporeCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgTheHeavensGetTaskRewardCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgTheHeavensLvUpgradeCommand")

	registerScriptObserver(self, self.updateSelectReward, "MsgTheHeavensChooseRewardCell")
	registerScriptObserver(self, self.updateRedPot, "MsgTheHeavensOpenTaskCommand")
	registerScriptObserver(self, self.updateSelectHeroNew, "msg_TheHeavensHeroCell_touch")
	registerScriptObserver(self,self.updateNumber, MSG_TOOL_CHANGE)
	ToolController:getItemGetMethodViewExitEvent():add(self.onCloseGetView, self)
	
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end      
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
	self:initData()
	-- 强制刷新
	self:sendCmdGetData()     
end

function TheHeavensMainView:onExit()
	unregisterScriptObserver(self, "MsgTheHeavensInfoCommand")
	unregisterScriptObserver(self, "MsgTheHeavensGetExporeRewardCommand")
	unregisterScriptObserver(self, "MsgTheHeavensStartExporeCommand")
	unregisterScriptObserver(self, "MsgTheHeavensGetTaskRewardCommand")
	unregisterScriptObserver(self, "MsgTheHeavensLvUpgradeCommand")
	unregisterScriptObserver(self, "BattleHeroSelectCell_SELECT")
	unregisterScriptObserver(self, "BattleDragonSelectCell_SELECT")
	unregisterScriptObserver(self, "MsgTheHeavensChooseRewardCell")
	unregisterScriptObserver(self, "MsgTheHeavensOpenTaskCommand")
	unregisterScriptObserver(self, "msg_TheHeavensHeroCell_touch")
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	ToolController:getItemGetMethodViewExitEvent():remove(self.onCloseGetView, self)
	
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function TheHeavensMainView:updateRedPot(params)
	local tbl = dictToLuaTable(params)
	local count = self.thCtrl:checkTaskRed(tbl)
	local hadTaskRed = count>0
	self.ui.m_sprRedPot2:setVisible(hadTaskRed)
	if not hadTaskRed then
		require("game.TheHeavens.TheHeavensRedDotMgr").getInstance():removeDot("_heavenRdTask")
	end
end

function TheHeavensMainView:isShowBuff()
	return true
end

function TheHeavensMainView:updateView(params)
	local tbl = type(params) == 'table' and params or dictToLuaTable(params)
	self.m_lastInfoData = tbl
	 --dump(tbl, "TheHeavensMainView:updateView1", 10)

	self.thCtrl.addItemBuff = 1 + CCCommonUtilsForLua:call("getStateEffectValueByNum", 5971)/100

	-- 等级显示
	self.levelData = self.thCtrl.levelData
	self.positionUnlockLv = self.thCtrl.positionUnlockLv
	self.curLevel = atoi(tbl.exploreLv)
	for k, v in pairs(self.levelData) do
		v.curLevel = self.curLevel
	end
	
	-- local showLevelData = clone(self.levelData)
	-- table.sort( showLevelData, function (a, b)
		-- return atoi(a.level) > atoi(b.level)
	-- end )
	-- self.ui:setTableViewDataSource("m_listTableView1", showLevelData)
	-- local contentOffsetLv = math.max(1, math.min(97, self.curLevel)) - 1
	-- self.ui.m_listTableView1:setContentOffset(ccp(0, math.min(0, - contentOffsetLv * 300)))

	-- buff显示
	if self:isShowBuff() then
		self.ui.m_lblEffectDes:setString(string.format( "%s(%s)", getLang("52027145"), getLang("52034810")))
		local buffData = self.thCtrl:getLevelAddBuffData(self.curLevel)
		self.ui:setTableViewDataSource("m_listTableView2", buffData)
	end

	-- 文本
	self.exploreLv = atoi(tbl.exploreLv)

	self.open = self.getMgrIns():isUIV2Open()
	if self.open and self.ui.m_NodeNowLv then 
		self.ui.m_NodeNowLv:removeAllChildren()
		local label = Drequire("game.components.SimpleBitmapLabel").new()
		label:setFontPrefix("tkzj_num_")
		label:setSpace(-10)
		label:setString( tostring(self.exploreLv) )
	--  label:setAnchorPoint(ccp(0, 0.5) )
		label:setCascadeOpacityEnabled(true)
		self.ui.m_NodeNowLv:addChild(label,9999)

		local width = label:getWidth()
		label:setPosition(ccp(-width/2-10,-25))
	else 
		self.ui.m_lblNowLv:setString(self.exploreLv)
	end 
	self.ui.m_lblNowLv:setVisible(not self.open)
	if self.ui.m_NodeNowLv then self.ui.m_NodeNowLv:setVisible(self.open) end

	if self.m_lastExploreLv then
		if self.m_lastExploreLv ~= self.exploreLv then
			self:showLevelupAnimation()
		end
	end
	self.m_lastExploreLv = self.exploreLv
	
	if self.ui.m_lblProcessLv1 then self.ui.m_lblProcessLv1:setString(self.exploreLv) end
	if self.ui.m_lblProcessLv2 then self.ui.m_lblProcessLv2:setString(self.exploreLv + 1) end
	self.ui.m_lblPowerProcessDes:setString(getLang("52027123",""))
	self.ui.m_lblPowerProcess:setString(string.format( "%s/%s", CC_CMDITOA(atoi(tbl.curPower)), CC_CMDITOA(atoi(tbl.needPower))))
	self.ui.m_lblPowerProcess:setColor(atoi(tbl.curPower) >= atoi(tbl.needPower) and cc.GREEN or cc.RED)
	if self.ui.m_lblGoodsProcess then self.ui.m_lblGoodsProcess:setString(getLang("52027124", "")) end

	if self.exploreLv < self.thCtrl.maxLevel then 
		self.ui.m_lblGoodsNum:setString(string.format( "%s/%s", CC_CMDITOA(atoi(tbl.curCrystal)), CC_CMDITOA(atoi(tbl.needCrystal))))
		self.ui.m_lblGoodsNum:setColor(atoi(tbl.curCrystal) >= atoi(tbl.needCrystal) and cc.GREEN or cc.RED)
		
		if self.ui.m_pNode104 then 
			self.ui.m_pNode104:setVisible(true)
		end 
		
	else 
		local str = string.format("%s",CC_CMDITOA(atoi(tbl.curCrystal)))
		self.ui.m_lblGoodsNum:setString(str)
		self.ui.m_lblGoodsNum:setColor(cc.GREEN)
		if self.ui.m_pNode104 then 
			self.ui.m_pNode104:setVisible(false)
		end 
	end 
	
	local tinfo = ToolController:call("getToolInfoForLua", 36005782) -- 天空结晶
	if nil ~= tinfo then
		local icon = tinfo:getProperty("icon")..".png"
		local sf = CCLoadSprite:call("getSF",icon)
        if sf then
			if self.ui.m_sprGoods then self.ui.m_sprGoods:setSpriteFrame(sf) end
			if self.ui.m_sprItem then self.ui.m_sprItem:setSpriteFrame(sf) end
        end
	end
	
	self.ui.m_btnShowBuff:setEnabled(true)
	self.ui.m_btnTask:setEnabled(true)
	-- self.ui.m_btnStartExplore:setEnabled(atoi(tbl.exploreLv)>0)
	self.ui.m_btnUpgrade:setEnabled(self.exploreLv < self.thCtrl.maxLevel)

	if self.ui.m_pLabelUpg then 
		self.ui.m_pLabelUpg:setString( getLang(self.exploreLv < self.thCtrl.maxLevel and "102270" or "221094"))
	end 
	
	local red1_visible = self.exploreLv < self.thCtrl.maxLevel and atoi(tbl.curCrystal) >= atoi(tbl.needCrystal) and atoi(tbl.curPower) >= atoi(tbl.needPower)
	self.ui.m_sprRedPot1:setVisible(red1_visible)
	if not red1_visible then
		require("game.TheHeavens.TheHeavensRedDotMgr").getInstance():removeDot("_heavenRdLvl")
	end
	self.ui.m_sprRedPot2:setVisible(false)
	self.thCtrl:requestOpenTask()

	if not self.getMgrIns():isUIV2NewOpen() then 
		self:updateDiscovery(tbl)
	end

	return tbl
end

function TheHeavensMainView:updateDiscovery(tbl)
	self.ui.m_lblBuffHeroDes1:setString(getLang("52027132"))
	self.ui.m_lblBuffHeroDes2:setString(getLang("52027133"))

	self.exploreTime = tonumber(tbl.configTime) or 0
	self.thCtrl.exploreStatus = atoi(tbl.exploreStatus) --  探索状态（0：未开始，1：进行中，2：完成未领奖（领奖后触发下一轮））
	self.ui.m_lblStatus2:setVisible(self.thCtrl.exploreStatus == 1)
	self.ui.m_lblStatus3:setVisible(self.thCtrl.exploreStatus == 2)
	self.ui.m_btnStartExplore:setVisible(self.thCtrl.exploreStatus == 0)
	self.ui.m_btnGetReward:setVisible(self.thCtrl.exploreStatus == 2)
	if self.thCtrl.exploreStatus ~= 2 then
		require("game.TheHeavens.TheHeavensRedDotMgr").getInstance():removeDot("_heavenRdRwd")
	end
	self.refreshCost = tonumber(tbl.refreshCost or 0)--刷新花费天空结晶数
	self.refreshCount = tonumber(tbl.refreshCount or 0) -- 今天的刷新次数
    
	self.ui.m_btnRefresh:setVisible(self.thCtrl.exploreStatus == 0)
	self.ui.m_btnRefresh:setEnabled(true)
	self.ui.m_lbRefreshCost:setString(self.refreshCost)
	if self.thCtrl.exploreStatus == 1 then
		self.endTime = tonumber(tbl.exploreEndTime) or 0
	else
		self.endTime = 0
	end
	self:updateTime(1)

    --幸运英雄和龙
	if tbl.luckyConfig then 
		self.thCtrl.luckyConfig = tbl.luckyConfig
		local chooseHeroId = tbl.chooseItem and tbl.chooseItem.chooseHeroId or "0"
		self.chooseHeadId = self.thCtrl:isHaveHero(chooseHeroId)  and chooseHeroId or "0"
		--龙是自动选择的，不能手动选择，探索状态 >0时，选择的龙从服务器获得,否则从原有tbl.luckyConfig.luckyDragon 获得
		local serverChooseDragon =  tbl.chooseItem and tbl.chooseItem.chooseDragonId or "0"
		local chooseDragonId = self.thCtrl.exploreStatus > 0 and serverChooseDragon or tbl.luckyConfig.luckyDragon
		self.chooseDragonId  = self.thCtrl:isHaveDragon(chooseDragonId) and chooseDragonId or "0"
		self:setLuckyConfig()
	end

	if tbl.chooseItem then
		-- 奖励
	    self.thCtrl.chooseRw = tbl.chooseItem.chooseRewards or {}
		self:createRewardTableView()

		self.chooseHeroAndDragon = {
			{pos=ccp(-180, 0), type=0, showType=1, parent=self.ui.m_nodeChooseHero, headId=self.chooseHeadId, level=0, value=0},
			{pos=ccp(180, 0), type=1, showType=1, parent=self.ui.m_nodeChooseHero, headId=self.chooseDragonId, level=0, value=0}
		}
		self:updateChooseHeroAndDragon()
	end

	self.ui.m_lblMonthCardDes1:setVisible(self.thCtrl:getWeekCardLeftDay() <= 0)
	self.ui.m_lblMonthCardDes2:setVisible(self.thCtrl:getWeekCardLeftDay() > 0)
end

function TheHeavensMainView:updateBuffHeroAndDragon()
	for _, v in ipairs(self.buffHeroAndDragon) do
		v.level, v.value = self.thCtrl:getExploreLvAndValue(v.headId, v.level, false)
	end
end

function TheHeavensMainView:updateChooseHeroAndDragon()
	for _, v in ipairs(self.chooseHeroAndDragon) do
		if v.headId ~= "0" then 
			if v.type == 0 then
				v.value = 0
				local idx = table.findVar(self.thCtrl.luckyConfig.luckyHeros, v.headId)
				if idx then
					local heroInfo = HeroManager.getHeroInfoById(v.headId)
					v.level, v.value = self.thCtrl:getExploreLvAndValue(v.headId, heroInfo.level, true)
					-- 英雄加成，月卡加成
					self.thCtrl.addItemBuff = 1 + atoi(v.value) + CCCommonUtilsForLua:call("getStateEffectValueByNum", 5971)/100
				else
					self.thCtrl.addItemBuff = 1 + CCCommonUtilsForLua:call("getStateEffectValueByNum", 5971)/100
				end
			else
				v.value = 0
				if v.headId == self.thCtrl.luckyConfig.luckyDragon then
					local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", v.headId)
					v.level, v.value = self.thCtrl:getExploreLvAndValue(v.headId, dragonInfo:call("getLevel"), true)
				end
			end
		end
	end
	self:updateBuffLable()
end

function TheHeavensMainView:addHeroAndDragon(info, parent)
	parent:removeAllChildren()
	self.ui.m_effectNodeBuffHero:removeAllChildren()
	self.heroSelectEffect = nil
	local isV2open = self.getMgrIns():isUIV2Open()
	-- local cell_ccbName = isV2open and "TheHeavensHeroCellV2" or "TheHeavensHeroCell"
	local cellClass = isV2open and Drequire("game.TheHeavens.TheHeavensHeroCellV2") or Drequire("game.TheHeavens.TheHeavensHeroCell")
	for k, v in ipairs(info or {}) do
		local node = cellClass:create(v,k)
		node:setPosition(v.pos)
		parent:addChild(node)
		if v.type == 1 then
			--龙
			if self.chooseDragonId == v.headId and v.headId ~= "0" then
			   self:createSelectEffect(self.ui.m_effectNodeBuffHero,v.pos)
			   self.thCtrl:requestChooseDragon({dragonId=self.chooseDragonId})
			end
		else
			--英雄
		    if self.chooseHeadId == v.headId and v.headId ~= "0" then
				self.heroSelectEffect = self:createSelectEffect(self.ui.m_effectNodeBuffHero,v.pos)
	        end
		end

	end



end
--点击选择英雄切换
function TheHeavensMainView:updateSelectHeroNew(ref)
	local selectHeroIndex = 0
	if ref then
        local tbl = dictToLuaTable(ref)
		selectHeroIndex = tonumber(tbl.selectHeroIndex)
	end
	local data = self.buffHeroAndDragon[selectHeroIndex]
	if not data or data.type ~= 0 or (ref and data.headId == self.chooseHeadId) then
       return
	end

	if not self.thCtrl:isHaveHero(data.headId) then
		--没有该英雄
		--LuaController:flyHint("","",getLang("")) 
		return
	end
	--创建选中效果
	if self.heroSelectEffect then
		self.heroSelectEffect:removeFromParent()	
	end
    self.heroSelectEffect = self:createSelectEffect(self.ui.m_effectNodeBuffHero,data.pos)
	
    self.chooseHeadId = data.headId
    self.chooseHeroAndDragon[1].headId = self.chooseHeadId
	self.thCtrl:requestChooseHero({heroId=self.chooseHeadId})
	self:updateChooseHeroAndDragon()
end
 function TheHeavensMainView:createSelectEffect(parent,pos)
    local par1 = ParticleController:call("createParticle", "libaogolw")
    if par1 then 
		par1:setScale(1.05)
		parent:addChild(par1)
		if pos then
			par1:setPosition(pos)
		end
    end
    return par1
end
function TheHeavensMainView:setLuckyConfig()
	local luckyConfig = self.thCtrl.luckyConfig
	local tempCnt1 = 0
	for k=1, #(luckyConfig.luckyHeros or {}) do
		-- if luckyConfig.luckyHeros[k] ~="0" then
			tempCnt1 = tempCnt1 + 1
		-- end
	end
	local tempCnt2 = 1
	self.buffHeroAndDragon = {}
	local totalCnt = tempCnt1+tempCnt2
	local width = 700 / (totalCnt+1)
	for k=1, totalCnt do
		local v = {}
		v.pos = ccp(-350 + width*k, 0)
		v.showType = 0
		v.parent = self.ui.m_nodeBuffHero
		v.level = 0
		v.value = 0
		if k == totalCnt then
			v.headId = luckyConfig.luckyDragon or "109000"
			v.type = 1
			self.ui.m_lblBuffHeroDes2:setPositionX(v.pos.x+60)
		else
			v.headId = luckyConfig.luckyHeros[k] or "53500"
			v.type = 0
			if k==1 then
				self.ui.m_lblBuffHeroDes1:setPositionX(v.pos.x-60)
			end
		end
		table.insert( self.buffHeroAndDragon, #self.buffHeroAndDragon+1, v)
	end
	
	self:updateBuffHeroAndDragon()
	self:addHeroAndDragon(self.buffHeroAndDragon, self.ui.m_subNodeBuffHero1)

	
end

function TheHeavensMainView:updateBuffLable()
	local heroAddBuff = CCCommonUtilsForLua:call("getStateEffectValueByNum", 5971)
	if self.chooseHeadId ~= "0" then
		heroAddBuff = heroAddBuff + self.chooseHeroAndDragon[1].value * 100 		
	end
	self.ui.m_lblBuff1:setString(getLang("52027140", string.format("+%s%%", heroAddBuff)))

	local exploreTime = self.exploreTime/(1000*3600)
	local exploreTimeStr = ""
	if self.chooseDragonId ~= "0" then
		exploreTime = exploreTime * (1 - self.chooseHeroAndDragon[2].value)
	end
	exploreTime = tonumber(string.format( "%.4f", exploreTime))
	exploreTimeStr = getLang("164335", exploreTime)
	self.ui.m_lblBuff2:setString(getLang("52027141" , exploreTimeStr))

	if self.m_rewardTableView then
		self.m_rewardData = self.thCtrl:getPositionReward(self.thCtrl.chooseRw, self.curLevel)
		self.m_rewardTableView:reloadData()
	end
end


function TheHeavensMainView:updateSelectReward(params)
	local tbl = dictToLuaTable(params)
	if tbl.idx and tbl.config then
		if atoi(tbl.idx) > #self.thCtrl.chooseRw then
			table.insert( self.thCtrl.chooseRw, #self.thCtrl.chooseRw+1, tbl.config )
		else
			self.thCtrl.chooseRw[atoi(tbl.idx)]=tbl.config
		end
		self.thCtrl:requestChooseItem({reward=self.thCtrl.chooseRw})
		self.m_rewardData = self.thCtrl:getPositionReward(self.thCtrl.chooseRw, self.curLevel)
		if self.m_rewardTableView then
			self.m_rewardTableView:reloadData()
		end
	end
end

function TheHeavensMainView:updateTime(dt)
	local now = WorldController:call("getInstance"):call("getTime")
    if self.endTime and self.endTime >= 0 and self.endTime > now then
        local leftTime = self.endTime/1000 - now/1000
		self.ui.m_lblStatus2:setString(getLang("52027149") .. CC_SECTOA(leftTime))
		self.ui.m_lblStatus3:setString(getLang("52027150") .. CC_SECTOA(leftTime))
	else
		if (self.thCtrl.exploreStatus == 1 and now - self.endTime < 1500) then
			self:sendCmdGetData()
		end
    end
end

function TheHeavensMainView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function TheHeavensMainView:onBtnInfo()
	-- local view = Drequire("game.TheHeavens.TheHeavensFightPowerView"):create()
	-- PopupViewController:addPopupView(view)
	local params = {}
	params.title = getLang("108730")
	params.info = getLang("52027158") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function TheHeavensMainView:onClickHeroInfo()
	local params = {}
	params.title = getLang("108730")
	params.info = getLang("52095552") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function TheHeavensMainView:onClickRewardTips()
	local view = Drequire("game.TheHeavens.TheHeavensExplorerExplainView"):create()
	PopupViewController:addPopupView(view)
end

function TheHeavensMainView:onClickGetReward()
	self.thCtrl:requestGetExporeReward()
end

function TheHeavensMainView:onClickStartExplore()
	if self.exploreLv < 1 then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52027161"))
		return
	end
	if table.isNilOrEmpty(self.thCtrl.chooseRw) then
		-- CCCommonUtilsForLua:call("flyHint", "", "", getLang("175205"))
		-- 触发引导去选择奖励
		LuaGuideController:getInstance():triggerRelationGuide("52727123", true)
		return
	end

	local str = ""
	local name1  = getLang(CCCommonUtilsForLua:getPropByIdGroup("general_base", self.chooseHeadId, "name"))
	local name2  = getLang(CCCommonUtilsForLua:getPropByIdGroup("dragon_base", self.chooseDragonId, "name"))
	local l_id_1 = table.findVar(self.thCtrl.luckyConfig.luckyHeros, self.chooseHeadId)
	local l_id_2 = self.thCtrl.luckyConfig.luckyDragon == self.chooseDragonId
	if l_id_1 then
		name1 = getLang("52034806") .. name1
	else
		name1 = getLang("52034807") .. name1
	end
	if l_id_2 then
		name2 = getLang("52034806") .. name2
	else
		name2 = getLang("52034807") .. name2
	end

	if self.chooseHeadId == "0" and self.chooseDragonId == "0" then 
		str = getLang("52034805")
	elseif self.chooseHeadId ~= "0" and self.chooseDragonId ~= "0" then
		str = getLang("52034803", name1, name2)
	elseif self.chooseHeadId == "0" then 
		str = getLang("52034804", name2)
	elseif self.chooseDragonId == "0" then
		str = getLang("52034804", name1)
	end

	self:handleStartExplore(str)
end

function TheHeavensMainView:handleStartExplore(str)
	local confirmfunc = function ()
		local params = {heroId=self.chooseHeadId, dragonId=self.chooseDragonId, reward=self.thCtrl.chooseRw}
		self.thCtrl:requestStartExpore(params)
	end 
	YesNoDialog:call("showYesNoFun", str, cc.CallFunc:create(confirmfunc), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

function TheHeavensMainView:onClickRefresh()
	--英雄或龙未解锁
	local luckyConfig = self.thCtrl.luckyConfig
	if (not table.isNilOrEmpty(luckyConfig.luckyHeros) and #luckyConfig.luckyHeros>0 and luckyConfig.luckyHeros[1]=='0') or luckyConfig.luckyDragon == '0' then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("683856"))
		return
	end
	 --天空结晶数量不够 弹出购买界面
	 if getToolCount("36005782") < self.refreshCost then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("36005782")
		PopupViewController:call("addPopupView", view)
		return
	end

	local function reqRefresh(  )
		self.ui.m_btnRefresh:setEnabled(false)
		self.thCtrl:reqRefresh()
	end
	
	if self.refreshCount == 0 then
		
		local data = { descText = getLang("52095550",self.refreshCost),btnCallBack = function ()
			reqRefresh()
		end}
		local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"FestivalActConfimView.ccbi")
		PopupViewController:call("addPopupView", view)
	else
		reqRefresh()
	end
end

function TheHeavensMainView:onClickShowBuff()
	local view = Drequire("game.TheHeavens.TheHeavensEffectView"):create()
	PopupViewController:addPopupView(view)
end

function TheHeavensMainView:onClickTask()
	local view = Drequire("game.TheHeavens.TheHeavensDaliyTaskView"):create()
	PopupViewController:addPopupView(view)
end

function TheHeavensMainView:onClickBuyMonthCard()
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
		if CCCommonUtilsForLua:isFunOpenByKey("KPICenter") then
            local param = {index = 2,subIndex = 2}
            require("game.kpiCenter.kpiCenterController").showMainView(param)
        else
            CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
        end
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create("765987"), "id")
	--postNotification("integrateMonthCardView:setOffsetView", dict)
end

function TheHeavensMainView:onBtnBuyGift()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("36005782")
	PopupViewController:call("addPopupView", view)
end

function TheHeavensMainView:onClickUpgrade()
	self.thCtrl:requestLvUpgrade()
end

function TheHeavensMainView:createRewardTableView()
	self.m_rewardData = self.thCtrl:getPositionReward(self.thCtrl.chooseRw, self.curLevel)
	self.ui.m_layerReward:removeAllChildren()
	local listSize = self.ui.m_layerReward:getContentSize()

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_rewardTableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_rewardTableView:setDelegate(delegate)
	self.m_rewardTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_rewardTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_rewardTableView:setPositionX(15)
	self.ui.m_layerReward:addChild(self.m_rewardTableView)

	self.m_rewardTableView:reloadData()
end

-- 奖励
function TheHeavensMainView:gridAtIndex(tab, idx)
	if (idx >= #self.m_rewardData) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_rewardData[idx + 1]

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(data, idx) end
	else
	 	local node = Drequire("game.TheHeavens.TheHeavensRewardCell"):create(data, idx)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end

	return cell
end

function TheHeavensMainView:numberOfCellsInTableView(tab)
	local cellNum = #self.m_rewardData
	return math.floor(cellNum /5 + (cellNum % 5 == 0 and 0 or 1))
end

function TheHeavensMainView:numberOfGridsInCell(tab)
	return 5
end

function TheHeavensMainView:gridSizeForTable(tab)
	return 85, 85
end

function TheHeavensMainView:addSpine()
	-- CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensAnima_face")

	local spineObj = Utils.createSpineLocal('Spine/Dungeon/TheHeavensAnima_face', 'ani1_wingloop', 'Dungeon_face/sk_TheHeavensAnima_face')
	if spineObj then
		self.ui.m_animaRoot:addChild(spineObj)

		local spineComp = self.m_spineComp
        if not spineComp then
            spineComp = utils.getExtendClass("spineActFlow",true):create(spineObj)
            self.m_spineComp = spineComp
        end

		local spineObj2 = Utils.createSpineLocal( 'Spine/Dungeon/TheHeavensAnima_face', 'ani2_up_arrow', 'Dungeon_face/sk_TheHeavensAnima_face' )
		self.ui.m_animaRoot:addChild(spineObj2)
		spineObj2:setVisible(false)

		self.m_arrowAnima = spineObj2
		self.m_wingsAnima = spineObj
	end

	if self.ui.m_par1 and self.ui.m_par2 then
		local par_arr = 
		{
			{"sky_lizi1shui","m_par1"},
			{"sky_lizi2xian","m_par1"},
			{"sky_lizi3xing","m_par2"}
		}

		-- local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
		-- local plistPath = rootPath.."skinparticle/"

		self.m_par_arr = {}
		for _, v in ipairs(par_arr) do
			local particle = ParticleController:call("createParticleForLua", 'particle/'..v[1]..".plist")
			particle:setVisible(true)
			particle:resetSystem()
			self.ui[v[2]]:addChild(particle)
			self:addChild(particle)
			table.insert(self.m_par_arr, particle)
		end
	end
end

function TheHeavensMainView:showLevelupAnimation()
	if self.m_spineComp then
		self.m_spineComp:play(function (  )
            self.m_wingsAnima:setAnimation(0, 'ani1_wingloop', true)
			self.m_arrowAnima:setVisible(false)
        end,true, {"ani2_up_eff","ani1_wingloop"})
	end

	if self.m_arrowAnima then
		self.m_arrowAnima:setVisible(true)
		self.m_arrowAnima:setAnimation(0, "ani2_up_arrow", false)
	end
   
	if self.open and self.ui.m_NodeNowLv then 
		self.ui.m_NodeNowLv:runAction(
		cc.Sequence:create(
			cc.DelayTime:create(0.5),
		cc.ScaleTo:create(0.5, 1.4),
		cc.DelayTime:create(0.4),
		cc.ScaleTo:create(0.2, 1)))
	else 
		self.ui.m_lblNowLv:runAction(
		cc.Sequence:create(
			cc.DelayTime:create(0.5),
		cc.ScaleTo:create(0.5, 1.4),
		cc.DelayTime:create(0.4),
		cc.ScaleTo:create(0.2, 1)))
	end 
end

return TheHeavensMainView
