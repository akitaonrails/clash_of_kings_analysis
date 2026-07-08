
PveController = class("PveController")
local _instance = nil
local _hasInitOk = false

local  MSG_REMOVE_TILEPOPUP = "msg_remove_tilepopup"
local TYPE_FOR_SELECT = 1
local TYPE_FOR_MARCH = 2
local TileTag = 1234
local uiOrder = 1
local PveDataController = require("game.Training.PveDataController"):getInstance()
-- require("game.Training.PveCommand")
local dHeight = -550
local NPC_POS = {cc.p(-250,dHeight),cc.p(120,-50+dHeight),cc.p(-50,-150 + dHeight),cc.p(-50,130 + dHeight)}
function PveController.getInstance()
    if _instance == nil then
        _instance = PveController.new();
		_instance:reset()
    end
    MyPrint("PveController.getInstance",_instance)
    return _instance;
end

PveController.__index = PveController

function PveController:reset()
	self.heroSelectList = {}
	self.m_isInFight = true
	--  英雄带兵添加
	local xmlData = CCCommonUtilsForLua:getGroupByKey("test_hero_add")
	self.hero_add = {}
	for i, v in pairs(xmlData) do
		if v.heroid then
			self.hero_add[v.heroid] = v
		end
	end

	-- 敌军城堡
	self.army_info = CCCommonUtilsForLua:getGroupByKey("test_hero_checkpoint")

	self.isEndless = "0"

	--dump(self.army_info, "@@ PveController:reset()")
end

function PveController:getMaxStageByGroupId(groupId)
	local xmlData = CCCommonUtilsForLua:getGroupByKey("test_hero_checkpoint")
	local maxStage = 0
	for i, v in pairs(xmlData) do
		if atoi(v.group) == atoi(groupId) then
			maxStage = maxStage + 1
		end
	end
	return maxStage
end

function PveController:getArmyInfo(groupId,level)
	local nLevel = tonumber(level)
	local nGroupId = tonumber(groupId)

	if self.army_info then
		for i, v in pairs(self.army_info) do
			if tonumber(v.group) == nGroupId and tonumber(v.checkpointid) == nLevel then
				return v
			end
		end
	end

	return nil
end

function PveController:getArmyInfoList(groupId)	
	local nGroupId = tonumber(groupId)
    local list = {}
	if self.army_info then
		for i, v in pairs(self.army_info) do
			if tonumber(v.group) == nGroupId then
				list[#list+1] = v
			end
		end
	end

	return list
end




function PveController:getHeroAddById(heroId)
	return self.hero_add[tostring(heroId)]
end

function PveController:setNpcData(param)
	self.m_enemyData = param
end

function PveController:removeTilePopUpMenu( )
	 CCSafeNotificationCenter:postNotification(MSG_REMOVE_TILEPOPUP)
end

function PveController:addSelBuildingfOnMap(dict)
	self.m_isInFight = true
	self.m_uiNode = CCNode:create()
	MyPrint("PveController:addSelBuildingto map ")
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 504, true)
	local mapNode    = dict:objectForKey("mapNode")
	local level      = dict:objectForKey("level"):getCString()
	local levelIndex = tonumber(level)
	-- local build      = self:getConfigAvater(levelIndex)
	local build      = self:getBaseAvater(levelIndex)
	dict:setObject(build, "avater")
	MyPrint("PveController:addSelBuildingfOnMap level",levelIndex)
	self.mapNode = mapNode
	self.levelIndex = levelIndex
	self.mapNode:addChild(self.m_uiNode,1000)
	if build ~= nil and mapNode ~= nil then 
		MyPrint("PveController:addSelBuildingto map ")
		mapNode:addChild(build)
		build:setScale(0.4)
		build:setPositionX(-250)
		build:setPositionY(-850 + dHeight)
		if  CCCommonUtilsForLua:isIosAndroidPad() then 
        	build:setPositionX(-500)
        	build:setPositionY(-800 + dHeight *1.5)
    	end
    	
	end
	self:addNpcToMap()
end 

function PveController:addNpcToMap()
	local PveDataController = require("game.Training.PveDataController")
	local enemy_data = PveDataController:getInstance().m_enemyData
	--dump(enemy_data,"enemy_data")
	if enemy_data == nil then 
		return 
	end
	local index  = 1
	for k,v in pairs(enemy_data) do 
		local base_id= v.npcId
		local pos = v.pos
		local node = self:getNpcAvater(v,self.levelIndex)
		if node ~= nil and self.mapNode ~= nil then 
			MyPrint("add npc avater node")
			local x =  CCCommonUtilsForLua:getPropByIdGroup("test_hero_spirit",base_id, "x") 
    		local y =  CCCommonUtilsForLua:getPropByIdGroup("test_hero_spirit",base_id, "y") 
			self.mapNode:addChild(node)
			node:setScale(0.8)
			local dw = 0 
			if  CCCommonUtilsForLua:isIosAndroidPad() then
				dw = -100
			end
			node:setPosition(cc.p(NPC_POS[index].x + tonumber(x) + dw,NPC_POS[index].y + tonumber(y)))
			index = index + 1
		end
	end
end

function PveController:getNpcAvater( data,level)
	local node =  Drequire("game.Training.PveAvaterNode"):create(data,level)
	return node
end

function PveController:getBaseAvater(levelIndex)
	local node =  Drequire("game.Training.PveAvaterNode"):create({npcId = "-1",pos = "0"},levelIndex)
	local mlv = FunBuildController:call("getMainCityLv")
		if mlv > 5 then 
			mlv = 5
		end
		MyPrint("default mainbase")
		local proxy = cc.CCBProxy:create()
    	local ccbiURL = ""
    	-- ccbiURL = "ccbi/pic400000_2_5.ccbi"
    	ccbiURL = string.format("ccbi/pic400000_2_%d.ccbi", mlv)
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, node)
    node:addChild(nodeccb)
    return node 
end

function PveController:openHeroSelect()
	local PveDataController = require("game.Training.PveDataController")
	local data = PveDataController:getInstance().heroDataList
	local isEndless = PveDataController.getInstance():isInEndlessView()
	local curStage = PveDataController.getInstance():getCurStage()
	local groupId = PveDataController.getInstance().groupId
	local maxStage = self:getMaxStageByGroupId(groupId)
	if not isEndless and curStage > maxStage then
		return
	end

	if not data or #data == 0 then
		PopupViewController:call("removeAllPopupView")
		CCCommonUtilsForLua:call("flyText", getLang("4502052")) -- 您当前没有英雄可以出征，无法进行试炼
		return
	end
	local view = Drequire("game.Training.PveHeroSelectView").create()
	PopupViewController:call("addPopupView", view)
end

function PveController:setHeroSelect( id )
	if self.heroSelectList == nil then 
		self.heroSelectList ={}
	end

    if self.heroSelectList[id] == 1 then
        return true
    end

	local size = self:getTableSize(self.heroSelectList) 
	if size >= 5 then 
		return false
	end 
	self.heroSelectList[id] = 1
	--MyPrint("setHeroUnSelect id = ",id,"size is ",size )

	if self.heroSelectListOrder == nil then
		self.heroSelectListOrder = {}
	end

    local isHave = false
    for i, v in pairs(self.heroSelectListOrder) do
        if v == id then
            isHave = true
            break
        end
    end

    if not isHave then
        table.insert(self.heroSelectListOrder, id)
    end

	return true
end

function PveController:getSelectedHero()
	return self.heroSelectList
end

function PveController:getSelectedHeroInOrder()
    return self.heroSelectListOrder
end

function PveController:clearSelectList()
    self.heroSelectList = {}
    self.heroSelectListOrder = {}
end

function PveController:setHeroUnSelect( id )
	if self.heroSelectList[id] ~= nil then
		self.heroSelectList[id] = nil
		table.remove(self.heroSelectList,id)
        table.removebyvalue(self.heroSelectListOrder, id, true)

	else
		--MyPrint("the hero is not in list ")
	end
end

function PveController:getTableSize( table  )
	local size = 0
	if table == nil then 
		return 0
	end
	for k , v in pairs(table) do 
		if v == 1 then 
			size = size + 1
		end
	end
	return size 
end

function PveController:OpenBattleResultLater(isEndless)
	self.isEndless = isEndless
	if self.m_entryId then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
    end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:showResultLater(dt) end, 2, false)
end

function PveController:showResultLater(dt)
	if self.m_entryId then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
    end

	--self:openBattleReport()
 	self:openBattleReport("openCacheBattleWin")
	--self:openCacheBattleWin()
	CCSafeNotificationCenter:postNotification("MsgShowOremoveEffect")
end

function PveController:clear( )
	if self.m_uiNode ~= nil then 
		self.m_uiNode:removeAllChildren()
	end
	-- self.m_uiNode = nil 
	MyPrint("PveController:clear")
end

function PveController:setRewardInfo( m_belowNode ,current)
	if m_belowNode ~= nil then 
		self.m_belowNode = m_belowNode
	end
	if current == nil or self.m_belowNode == nil then 
		return 
	end
	local base_satr1 = 3
	local base_star2 = 4
	local base_star3 = 30

	local lock1 = self.m_belowNode:getChildByTag(1)
	local lock2 = self.m_belowNode:getChildByTag(2)
	local lock3 = self.m_belowNode:getChildByTag(3)

	if tonumber(current) < base_satr1 then 
		CCCommonUtilsForLua:call("setSpriteGray", lock1, true)
	elseif tonumber(current) < base_star2 then 
		CCCommonUtilsForLua:call("setSpriteGray", lock1, true)
		CCCommonUtilsForLua:call("setSpriteGray", lock2 ,true)
	elseif tonumber(current) < base_star3 then 
		CCCommonUtilsForLua:call("setSpriteGray", lock1, true)
		CCCommonUtilsForLua:call("setSpriteGray", lock2,true)
		CCCommonUtilsForLua:call("setSpriteGray", lock3,true)
	end
end

function PveController:showStarReward( param )
	local rewardData = param.reward
	--dump(rewardData,"rewardData")
    RewardController:call("retReward", rewardData)

	if rewardData ~= nil then 
		local ret = luaToArray(rewardData)
        PortActController:call("flyReward", ret, true)
        RewardController:call("retReward", ret)
    end
end

function PveController:getMapFile( dict )
	local mapType = dict:objectForKey("mapType"):getCString()
	MyPrint("mapType = ",mapType)
	if mapType == "level" then 
		dict:setObject(CCString:create("HeroesTrialMap11.tmx"),"map")
	elseif mapType == "battle" then 
		dict:setObject(CCString:create("HeroBattleMap.tmx"),"map")
	--	dict:setObject(CCString:create("HeroesBattleMap2.createMapNodetmx"),"map")
	end
end

function PveController:openBattleReport( nextStep )
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("OpenBattleReportForPve"), "name")
    if nextStep ~= nil then
     	dict:setObject(CCString:create(tostring(nextStep)), "next")
    end

	if self.isEndless == "1" then
		dict:setObject(CCString:create(tostring(self.isEndless)), "isEndless")
	end

	local PveDataController = require("game.Training.PveDataController")
	if PveDataController.getInstance().challegeResult then
		dict:setObject(CCString:create("Dragon_icon_sl.png"), "result")
	else
		dict:setObject(CCString:create("Dragon_icon_sb.png"), "result")
	end

	if PveDataController.getInstance().challegeResult then
		  ---自动开宝箱
        if CCCommonUtilsForLua:isFunOpenByKey("hero_challenge_optimize")  then

			if self.isEndless == "1" then
				if PveDataController.getInstance().isPass then
					self:sendCmdGetEndlessReward(PveDataController.getInstance():getCurStage())
				end
			else
				local stage = PveDataController.getInstance():getCurStage()        	
				-- dump(tonumber(PveDataController.getInstance().maxStagePass),"openBattleReport-----11111")
			   if tonumber(PveDataController.getInstance().maxStagePass) > 0 then
				   stage = 15        	
			   end        
   
				local cmd = Drequire("game.Training.command.PveReceiveRewardCmd"):create(stage, function(tbl)
			 
				   if tbl.reward then
					   local rewardArr = luaTableToArray(tbl.reward)
					   PortActController:call("flyReward",rewardArr,true)
					   local rwdInfo = RewardController:call("retReward", rewardArr)
					   CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
				   end
   
				   if tbl.receiveStages then
					   local PveDataController = require("game.Training.PveDataController")
					   PveDataController.getInstance().receiveStages = tbl.receiveStages                
					   
					   CCSafeNotificationCenter:postNotification("PveMapNode_v2_updateView")			
   
				   end
   
			   end)
			   cmd:sendAndRelease()
			end
        end
	end

    LuaController:call("openPopViewInLua", dict)
	PveDataController.getInstance().isAttacing = false
    MyPrint("PveController:openBattleReportxxx")
end

function PveController:openCacheBattleWin()
	local PveDataController = require("game.Training.PveDataController")
	local win = PveDataController:getInstance().challegeResult
	local heroId = PveDataController:getInstance().challegeGeneralId
	--
	if win == false then
		self:showResultView(nil,win,heroId)
	end
	--
	--if tonumber(param.maxStage) >= 10 and self.showStageView == nil then
	--	self.showStageView = true
	--end
	if tonumber(PveDataController.getInstance().maxStagePass) == 1 
	and not PveDataController.getInstance():isInEndlessView() then
		CCLoadSprite:doResourceByCommonIndex(512, true)
		LuaController:flyHint("jlzy_sl_2.png", getLang("9200137"), getLang("4502083"))
	end
end

function PveController:showResultView( data,win,param )
    --if data ~= nil then
    --    local ret = luaToArray(data)
    --    RewardController:call("retReward", ret)
    --end
    --dump(param,"result data")
    --local pos = param.infoDic.pos
    --local levelIndex = param.stage
    --local npcData = PveDataController:getInstance():getNpcDataByIndex(pos)
    --if npcData == nil then
    --	return
    --end
    --local npctype = CCCommonUtilsForLua:getPropByIdGroup("test_hero_spirit",npcData.npcId, "type")
    --if tonumber(npctype) == 1 then
    --	if win == true  then
    --		local str = getLang("105117")..",".._lang_1("4502046",tostring(param.killPower)) -- 4502046=已消灭战斗力：{0}
    --		CCCommonUtilsForLua:call("flyHint", "dragonBattleBtn.png", "", str)
    --	else
    --		CCCommonUtilsForLua:call("flyHint", "dragonBattleBtn.png", "", getLang("105118")) -- 105118=战斗失败
    --	end
    --	return
    --end
 	local view = Drequire("game.Training.PveBattleResult"):create(data,win,param)
	PopupViewController:call("addPopupView", view)
end 

function PveController:showStageClearView()
	if self.showStageView == true  then 
    	local view = Drequire("game.Training.PveStageClearView"):create()
  		PopupViewController:call("addPopupView", view)	 
  		self.showStageView = false
	end
end

function PveController:chenkAbortBattleReport( dict )
	if self.m_isInFight == true  then 
		MyPrint("pve is in fight")
		dict:setObject(CCString:create("normal"), "status")
	end
end

function PveController:sendCmdGetEndlessReward(stage)
	utils.requestServer( 'endlessChall.receiveReward', 
	{{"stage",CCInteger:create(stage)}},
	true, function ( tbl )
		-- dump( tbl, 'endlessChall.receiveReward,,,' , 10)
		if tbl.reward then
			local rewardArr = luaTableToArray(tbl.reward)
			PortActController:call("flyReward",rewardArr,true)
			local rwdInfo = RewardController:call("retReward", rewardArr)
			CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
		end

		if tbl.receiveStages then
			local PveDataController = require("game.Training.PveDataController")
			PveDataController.getInstance().receiveStages = tbl.receiveStages                
			
			CCSafeNotificationCenter:postNotification("PveMapNode_v2_updateView")			
		end
	end )
end

return PveController
