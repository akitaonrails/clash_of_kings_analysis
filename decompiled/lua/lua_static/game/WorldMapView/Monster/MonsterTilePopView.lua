-- 怪页面
local MonsterTilePopView = class("MonsterTilePopView", 
    function()
        return PopupBaseView:create()            
    end
)
local maxnum2 = 4
function MonsterTilePopView:create(cityIndex,cityType)
    local view = MonsterTilePopView.new()
    Drequire("game.WorldMapView.Monster.MonsterTilePopView_ui"):create(view, 1)
	if view:initView(cityIndex,cityType) == false then
		return nil
	end
  	return view
end

function MonsterTilePopView:initView( cityIndex,cityType )
	CCLoadSprite:call("doResourceByCommonIndex", 204, true)
	CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_MONSTERLAYERBUST)
    CCLoadSprite:call("loadDynamicResourceByName", "MonsterIcon_face")
    self:call("setModelLayerOpacity", 0)
	self.m_cityIndex = cityIndex
	local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self.m_cityInfo = cityInfo
	self.m_cityType = cityType

	local fieldMonsterInfo = self.m_cityInfo:call("getFieldMonsterInfo")
	local monsterId = fieldMonsterInfo:getProperty('monsterId')
	if string.isNilOrEmpty(monsterId) then return end
	self.m_monsterId = monsterId
	self.m_name = ""
	if self.m_cityType == WorldCityType.ActBossTile then
		--self.v_teamCount = 0
		self.v_teamCount = fieldMonsterInfo:getProperty('teamCount')
	else
		self.isChristmas = false
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, _lang("103701"))
		self.attackTimes = -1
	end

	local winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(winSize)
    self:setIsHDPanel(true)
	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer, -1)
    local function touchHandle(eventType, x, y)
        if eventType == 'began' then
            return self:onTouchBegan(x, y)
        elseif eventType == 'moved' then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(true)
	self.isOpenCount = CCCommonUtilsForLua:isFunOpenByKey('giant_griffin_opt')
	self:updateView()

	return true
end

function MonsterTilePopView:updateView()
	local fieldMonsterInfo = self.m_cityInfo:call("getFieldMonsterInfo")
    local monsterId = fieldMonsterInfo:getProperty('monsterId')
	self.m_monsterId = monsterId

	local level = atoi(CCCommonUtilsForLua:call("getPropById", monsterId, "level"))
	local nameStr = CCCommonUtilsForLua:call("getNameById", monsterId)
	local lvStr = " LV." .. CC_ITOA(level)
	self.m_name = nameStr..lvStr
	self.ui.m_nameText:setString(nameStr)
	self.ui.m_lvText:setString(lvStr)
	local lvPosX = self.ui.m_nameText:getPositionX() + self.ui.m_nameText:getContentSize().width
	self.ui.m_lvText:setPositionX(lvPosX)
	local description = CCCommonUtilsForLua:call("getPropById", monsterId, "description")
	if not string.isNilOrEmpty(description) then
		local vector = splitString(description, ",")
		local index = math.random(1, #vector)
		self.ui.m_text:setString(_lang(vector[index]))
	end
	local point = WorldController:call("getPointByIndex", tonumber(self.m_cityIndex))
	local str_info = string.format("x:%s,y:%s",CC_ITOA(point.x),CC_ITOA(point.y))
	self.ui.m_posLb:setString(str_info)
	local monsterTypeNameStr = CCCommonUtilsForLua:call("getPropById", monsterId, "type_name")
	self.ui.m_monsterTypeLb:setString(getLang(monsterTypeNameStr))
	self.ui.m_faveIcon:setVisible(not self:checkFavorite())
	self.ui.m_faveedIcon:setVisible(self:checkFavorite())

	self.ui.m_iconNode:removeAllChildren()
	local minfo = WorldController:call("getMonsterInfoById", monsterId)
	if minfo then
		local frame = minfo:call("getBustFrame")
		if nil ~= frame then
			local spr = cc.Sprite:createWithSpriteFrame(frame)
			spr:setAnchorPoint(cc.p(0.5, 0.5))
			local str = CCCommonUtilsForLua:call("getPropById", monsterId, "position_new_ui")
			local scaleNum = 0.5
			if not string.isNilOrEmpty(str) then
				local arr = str:split(";")
				scaleNum = arr[3]
				spr:setPosition(ccp(arr[1],arr[2]))
			end
			spr:setScale(scaleNum)
			self.ui.m_iconNode:addChild(spr)
		end
	end
    
	self.inSelfServer = WorldController:call("isInSelfServer", self.m_cityInfo:getProperty("tileServerId"))
    if self.inSelfServer == false then
        self.ui.m_btn:setEnabled(false)
    end
	self:setPower()
	self:setHPPro()
	self:setRewardData()
	self.ui.m_funText:setString("")
	if self.m_cityType == WorldCityType.ActBossTile then
		self:updateViewBossMonster()
	else
		self.ui.m_disapearTimeNode:setVisible(false)
		self.ui.m_remainlblNode:setVisible(false)
		self:updateViewMonster()
	end
	self:setBgUI()
end

function MonsterTilePopView:setBgUI()
	local tSize = self.ui.m_touchNode:getContentSize()
	local totalSize = cc.size(tSize.width, 510)
	local bgHeight = 190
	local rewardStr2 = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "reward_alliance")
	local rewardStr3 = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "reward_activity")
	local bOpen = require("game.GatherMonsterAct.GatherMonsterActController").getInstance():chechStart()

	local noReward2 = string.isNilOrEmpty(rewardStr2) and (string.isNilOrEmpty(rewardStr3) or not bOpen)
	if not noReward2 then
		totalSize.height = totalSize.height+140
		bgHeight = bgHeight+140+10
	end
	local desc = self.ui.m_descriptionText:getString()
	if not string.isNilOrEmpty(desc) or self.ui.m_descriptionText:isVisible() then -- 空串显示的时候小怪有问题
		totalSize.height = totalSize.height+50
	end
	self.ui.m_touchNode:setContentSize(totalSize)
	local bgKuangHeight = totalSize.height-110
	for index = 1, 2 do
		self.ui["m_bgkuang"..index]:setContentSize(cc.size(298, bgKuangHeight))
	end
	
	local titlePosY = totalSize.height/2+7
	self.ui.m_monsterTypeLb:setPositionY(titlePosY)
	self.ui.m_shareBtn:setPositionY(titlePosY)
	self.ui.m_favoriteBtn:setPositionY(titlePosY)
	self.ui.m_centerNode:setContentSize(cc.size(640, totalSize.height-60))
	local infoPosY = totalSize.height-60
	self.ui.m_info:setPositionY(infoPosY)
	self.ui.m_rewardNode1:setPositionY(infoPosY-175)
	self.ui.m_bg:setContentSize(cc.size(540, bgHeight))
	self.ui.m_bg:setPositionY(totalSize.height-185)
end

function MonsterTilePopView:updateViewBossMonster()
	self.ui.m_descriptionText:setString(_lang("137468"))
	self.ui.m_descriptionText:setColor(cc.c3b(185, 163, 130))
	self.ui.m_lblReward1:setString(_lang("137467"))
	
	local btnName = _lang("103701")
	if self:isSkyBattlefild() then
		btnName = _lang("80000263")
	else
		local playerInfo = GlobalData:call("getPlayerInfo")
		if not playerInfo:call("isInAlliance") then
			btnName = _lang("137448") -- 没有联盟，按钮显示加入联盟
		else
			btnName = _lang("137447") -- 按钮显示集结
		end
		if BeginnerStoryMgr:isInBeginnerStory() then 
			btnName = _lang("137447")
		end
	end
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, btnName)
	
	local belong = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "belong")
	if belong == "1" then -- 个人集结怪
		self.m_basicReward = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "giant_griffin_gathering_opt", "k7") or 0 -- 活动怪次数
	end
	
	self:refreshDisapearTime(0)
	-- 显示攻击次数限制
	self:refreshAtkRemainTime()
	-- 攻打一次怪的消耗次数
	local useTimesStr = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "para1")
	local showUseTimes = not string.isNilOrEmpty(useTimesStr)
	if showUseTimes then
		local vector = splitString(useTimesStr, ";")
		if #vector > 1 then
			local desc = _lang_1(vector[0], vector[1])
			self.ui.m_lbUseTimes:setString(desc)
		end
	end
	self.ui.m_lbUseTimes:setVisible(showUseTimes)

	LuaScriptGuideController:getInstance():addUI("MonsterAttack_INF_2", self.ui.m_btn)
end 

function MonsterTilePopView:updateViewMonster()
	local fieldMonsterInfo = self.m_cityInfo:call("getFieldMonsterInfo")
	local _flag = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "NPC")
	local leftNum = fieldMonsterInfo:getProperty('christmasNum')
	if _flag == "1" and leftNum > 0 then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, _lang("150273"))
		self.isChristmas = true
		self.ui.m_leftNumLb:setVisible(true)
		self.ui.m_leftNumLb:setString(_lang_1("150272", CC_ITOA(leftNum)))
	else
		self.ui.m_leftNumLb:setVisible(false)
	end

	local showTip = ""--_lang("103050")
	self.m_canGoTo = false
	local level = atoi(CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "level"))
	if self.isChristmas or self:isSkyBattlefild() then
		-- doNothing
	else
		local maxLevel = WorldController:call("getInstance"):getProperty("currentMonsterLevel") + 1
		if level > maxLevel then
			local tip = _lang_1("103760", CC_ITOA(maxLevel))
			showTip = tip
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, _lang("113232"))
			self.m_canGoTo = true
		end
	end
	self.ui.m_descriptionText:setString(showTip)
	-- self.ui.m_descriptionText:setColor(cc.c3b(245, 128, 133))

    if WorldController:call("getInstance"):getProperty("winMonsterDiscount") < 100 then
		local desc = WorldController:call("getInstance"):getPropertym_text("winMonsterDiscount") <= 0 and _lang("160487") or _lang("160486")
		self.ui.m_descriptionText:setString(desc)
	end

	self.ui.m_lblReward1:setString(_lang("101452"))
	local KILL_MONSTER_RWD = 421
	local effNum = CCCommonUtilsForLua:call("getEffectValueByNum",KILL_MONSTER_RWD)
	if effNum > 0 and CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "double_reward")=="1" then
		local proInfo = "  " .. _lang("102139") .. "+" .. CC_ITOA(effNum) .. "%"
		self.ui.m_funText:setString(proInfo)
	end
	local w1 = self.ui.m_lblReward1:getContentSize().width*self.ui.m_lblReward1:getScaleX()
	local w2 = self.ui.m_funText:getContentSize().width*self.ui.m_funText:getScaleX()
	-- self.ui.m_lblReward1:setPositionX(-w2/2)
	-- self.ui.m_funText:setPositionX(w1/2)

	-- 如果是自动攻击型怪物   《奔跑的牛犊子》
	local worldMonsterType = fieldMonsterInfo:getProperty('worldMonsterType')
	if worldMonsterType == 1 then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, _lang("101274"))
		self.ui.m_battlePrizeNode:setVisible(false)
		self.ui.m_descriptionText:setVisible(false)
		self.ui.m_timeLabel:setVisible(true)
		self.ui.m_btn:setEnabled(true)
		self.ui.m_btn:setVisible(true)
		self:secondUpdate(0)
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:secondUpdate(dt) end, 1, false)
	end

	-- 巴士底狱
	if self.m_cityType == WorldCityType.Basttile then
		local attackEnable = true
		local nameStr = self.m_cityInfo:getProperty("playerName")
		local isOccupied = nameStr ~= ""
		if isOccupied then
			local playerInfoType = WorldController:call("getInstance"):call("getPlayerInfoTypeByName", nameStr)
			if playerInfoType == PlayerSelf or playerInfoType == PlayerAlliance then
				attackEnable = false
			end
		end
		self.ui.m_btn:setEnabled(attackEnable)
		local time = self.m_cityInfo:getProperty("basttileToTime")
		if time > 0 then
			self:secondUpdate(0)
			self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:secondUpdate(dt) end, 1, false)
		end
	end
	local world = WorldMapView:call("instance")
	if world then
		local parentCityIndex = self.m_cityInfo:getProperty("parentCityIndex")
		world:call("showMarchLine", parentCityIndex, false)
	end
	-- 普通野怪拿奖励信息
	local boss = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "boss")
	if string.isNilOrEmpty(boss) then
		WorldController:call("getInstance"):setProperty("m_filedMonsterRewardTimes", 0)
		WorldController:call("getInstance"):setProperty("m_filedMonsterCostRate", 0)

		self:reqDetail()
	end

    LuaScriptGuideController:getInstance():addUI("MonsterAttack_INF_1", self.ui.m_btn)
end

function MonsterTilePopView:setPower()
    local usepowerStr = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "usePower")
	local label = self.ui.m_lbPower
	label:setString("x"..CC_CMDITOA(usepowerStr))
	local icon = self.ui.m_powerSpr
	local iconScale = self.ui.m_powerSpr:getScale()
    local iconSizeW = icon and icon:getContentSize().width * iconScale or 0
    local lbWidth = label and label:getContentSize().width or 0
    local totalWidth = iconSizeW + 10 + lbWidth
    label:setPosition(totalWidth*0.5,0)
    icon:setPosition(-totalWidth*0.5,0)
end

local function sortfunc(a,b)
	local color1 = a.color
	local color2 = b.color
		if color1 ~= color2 then
		return color1 > color2
	else
		return atoi(a.value.id) > atoi(b.value.id)
	end
end

function MonsterTilePopView:setRewardData()
    self:getRewardBack()

	local rewardStr2 = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "reward_alliance")

	local rewardStr3 = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "reward_activity")
	local bOpen = require("game.GatherMonsterAct.GatherMonsterActController").getInstance():chechStart()

	self.ui.m_rewardNode2:setVisible(not string.isNilOrEmpty(rewardStr2) or (not string.isNilOrEmpty(rewardStr3) and bOpen))

	if not string.isNilOrEmpty(rewardStr2) then
		local rewardStr = CCCommonUtilsForLua:call("getPropById", rewardStr2, "reward_info")
		local rewardVec = string.split(rewardStr, '|')
		local rewardId = rewardVec[1]
		self.allianceRewardId = rewardId
		local rwd = GlobalData:call("getCachedRewardData", rewardId)
		local rwdData = arrayToLuaTable(rwd)
		if #rwdData == 0 then
			GlobalData:call("checkAndRequestRewardData", rewardId)
		end
			
		local itemData = {{type = getRewardType(rewardStr2),value = {id = rewardStr2,num = 1}}}
		self:refreshRewardView(itemData,2)
	elseif not string.isNilOrEmpty(rewardStr3) and bOpen then -- 集结打怪活动期间
		self.ui.m_lblReward2:setString(getLang("53142921"))
		self.allianceRewardId = rewardStr3
		local rewardId = rewardStr3
		local rwd = GlobalData:call("getCachedRewardData", rewardId)
		local rwdData = arrayToLuaTable(rwd)
		if #rwdData == 0 then
			local list = {rewardId}
			GlobalData:call("requestMultiRewardData", list)
		else
			self:refreshRewardView(rwdData, 2)
		end
	end
end

function MonsterTilePopView:refreshRewardView(rwdData,idx)
	local rewardData = rwdData or {}
	local layerReward = self.ui["m_layerReward"..idx]
    layerReward:removeAllChildren()
    local width = #rewardData * 105
    local rewardBgWidth = #rewardData * 110
    if width > 500 then
        rewardBgWidth,width = 500,500
    end

    local tn = utils.getMultiRewardNode(rewardData,{width,"icon_kuang.png",
    94,105,0.8,{cc.c3b(255, 255, 255),18},8}, nil, {notShowBoxDetail = idx == 2})
    layerReward:addChild(tn)
	local rewardBg = self.ui["m_rewardBg"..idx]
    local height = rewardBg:getContentSize().height
    layerReward:setContentSize(cc.size(width,height))
    rewardBg:setContentSize(cc.size(rewardBgWidth,height))
end

function MonsterTilePopView:onDetailCallback(dict)
	local tbl = dictToLuaTable(dict)
	if not tbl then return end
	local point = tonumber(tbl.point)
	self.leaderCount = tbl.leaderCount or 0
	self.memberCount = tbl.memberCount or 0
	if self.m_cityType == WorldCityType.ActBossTile then -- 活动boss怪
		local parentCityIndex = self.m_cityInfo:getProperty("parentCityIndex")
		if tbl.uid then -- 个人集结怪会传
			self.m_ownerUid = tbl.uid
		end
		if point ~= parentCityIndex then
			return
		end
		local mmhp = atoi(tbl.mmhp)
		local mchp = atoi(tbl.mchp)
		local fieldMonsterInfo = self.m_cityInfo:call("getFieldMonsterInfo")
		fieldMonsterInfo:setProperty("currentHp", mchp)
		fieldMonsterInfo:setProperty("totalHp", mmhp)
		self:setHPPro()
		self.v_teamCount = atoi(tbl.teamCount)

		return
	end

	if point ~= self.m_cityIndex then
        return
    end

	local attackNpcAward = tbl.attackNpcAward
	if attackNpcAward then
		WorldController:call("getInstance"):setProperty("m_filedMonsterRewardTimes", atoi(attackNpcAward.rewardTimes))
		WorldController:call("getInstance"):setProperty("m_filedMonsterCostRate", atoi(attackNpcAward.costRate))
		local killMonsterEffectTimes = atoi(attackNpcAward.singleTimes) -- 新增 联盟快速杀怪积分卡剩余次数
		local rewardRate = atoi(attackNpcAward.rewardRate)
		if WorldController:call("getInstance"):getProperty("m_filedMonsterRewardTimes") > 0 or killMonsterEffectTimes > 0 then
			local _heroEffectRate = "x"..CC_ITOA(rewardRate)
			local itemStr = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "reward")
			if rewardRate > 0 and not string.isNilOrEmpty(itemStr) then
				local vector = splitString(itemStr, ",")
				local index = 1
				while (index <= #vector and index < maxnum2) do
					local numIF = cc.LabelBMFont:create(_heroEffectRate, "pve_fnt_boss.fnt")
					numIF:setPosition(ccp(20, -28))
					self.ui["m_itemPicNode"..index]:addChild(numIF)
					index = index + 1
				end
			end
			local numIF = cc.LabelBMFont:create(_heroEffectRate, "pve_fnt_boss.fnt")
			numIF:setPosition(ccp(20, -28))
			self.ui["m_itemPicNode4"]:addChild(numIF)
		end
	end

	if tbl.ekMonsterCount then
		self.m_attackTimes = atoi(tbl.ekMonsterCount)
		self.ui.m_leftNumLb:setString(_lang_1("622003", CC_ITOA(self.m_attackTimes)))
		self.ui.m_leftNumLb:setColor(ccc3(255, 35, 35))
		self.ui.m_leftNumLb:setVisible(true)
	end

	if tbl.saMonsterCount then
		self.m_attackTimes = atoi(tbl.saMonsterCount)
		self.ui.m_leftNumLb:setString(_lang_1("622003", CC_ITOA(self.m_attackTimes)))
		self.ui.m_leftNumLb:setColor(ccc3(255, 35, 35))
		self.ui.m_leftNumLb:setVisible(true)
		if tbl.saMonsterEcCount and tbl.saMonsterEcMax and tbl.ecIt then
			self.m_saEcCount = atoi(tbl.saMonsterEcCount)
			self.m_saEcMax = atoi(tbl.saMonsterEcMax)
			self.m_saEcItem = atoi(tbl.ecIt)
			self.ui.m_btnAdd:setVisible(true)
			self.ui.m_leftNumLb:setPositionX(160)
		end
	end
end

function MonsterTilePopView:onAttackButton()
	if self.m_cityType == WorldCityType.ActBossTile then
		self:onAttackBossTile()
	else
		self:onAttackMonster()
	end
end

function MonsterTilePopView:onClickRewardRate(pSender, event)
	local tag = pSender:getTag()
	local param = {}
	if tag == 1 then
		local titles = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "reward_title")
		local desc = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "reward_desc")
		param = {
			title= "53142820",
			desc = desc,
			rewardIds = self.rewardIds,
			rewardIdData = self.rewardIdData,
			rateTitles = titles,
			leaderCount = self.leaderCount,
			memberCount = self.memberCount,
			basicReward = self.m_basicReward
		}
	elseif tag == 2 then
		param = {
			title= "53142820",
			desc = "53142821",
			rewardIds = {self.allianceRewardId},
			rateTitles = "",
			sortfunc = sortfunc,
			basicReward = self.m_basicReward
		}
	end
    local view = Drequire("game.CommonPopup.RewardRateView").create(param)
    PopupViewController:addPopupView(view)
end

------------------------------ boss start--------------------------------
function MonsterTilePopView:setHPPro()
	local showHpNode = self.m_cityType == WorldCityType.ActBossTile
	self.ui.m_hpNode:setVisible(showHpNode)
	if not showHpNode then return end

	local fieldMonsterInfo = self.m_cityInfo:call("getFieldMonsterInfo")
    local curHp = fieldMonsterInfo:getProperty('currentHp')
    local totalHp = fieldMonsterInfo:getProperty('totalHp')
	local hpPro = curHp*1.0/totalHp
    hpPro = math.max(0, hpPro)
    hpPro = math.min(hpPro, 1.0)
	local perStr = string.format( "%.1f%%", hpPro*100)
	self.ui.m_hpLabel:setString(perStr)
	self.ui.m_bar:setScaleX(hpPro)
end

-- 年兽离开倒计时
function MonsterTilePopView:refreshDisapearTime(dt)
	if not self.m_cityInfo then return end
	local now = GlobalData:call("getTimeStamp")
	local refreshStamp = self.m_cityInfo:getProperty("refreshStamp")
	if not refreshStamp then -- 加个保护
		self:unscheduleTime()
        PopupViewController:call("removePopupView", self)
		return
	end

    self.m_leftTime = refreshStamp / 1000 - now
	self.ui.m_timeTxt:setString(_lang_1("10010017",CC_SECTOA(self.m_leftTime)))
	local len = self.ui.m_timeTxt:getContentSize().width
	local timePosX = self.ui.m_timeTxt:getPositionX()-len-20
	self.ui.m_timeSpr:setPositionX(timePosX)
    if self.m_leftTime <= 0 then
		self:unscheduleTime()
        PopupViewController:call("removePopupView", self)
    end
end

function MonsterTilePopView:refreshAtkRemainTime()
	self.m_beAssembleNums = CCCommonUtilsForLua:call("getBossMonsterAttackTimes")
	if self:isSkyBattlefild() then
		local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
		self.m_beAssembleNums = SkyBattlefieldController:getAtkBossNum()
	end
	-- 显示攻击次数限制
	local boss_sign = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "boss")
	local isShowAttackTime = false
	if boss_sign == "2" then -- 这里是首领怪
		isShowAttackTime = true
	end
	-- 310044=每日攻击首领怪次数：{0}
	self.ui.m_remainAttckTime:setString(_lang_1("310044",CC_ITOA(self.m_beAssembleNums)))
	if isShowAttackTime and self.ui.m_remainlblNode then
		self.ui.m_remainlblNode:setVisible(not self.isOpenCount) -- 怀旧服开关开启，不消耗次数只消耗体力。
		self.ui.m_remainAttckTime1:setString(_lang_1("310044",CC_ITOA(self.m_beAssembleNums)))
		local width = self.ui.m_remainAttckTime1:getContentSize().width
		if width < 500 then
			self.ui.m_pNodeTools:setPositionX(self.ui.m_remainAttckTime1:getPositionX()+ width/2 + 32)
		end
		if self.ui.m_descriptionText then
			self.ui.m_descriptionText:setVisible(false)
		end
		self.ui.m_pNodeTools:setVisible(not self:isSkyBattlefild())
	end
end

function MonsterTilePopView:onAttackBossTile()
	if BeginnerStoryMgr:isInBeginnerStory() then
		WorldController:call("openMarchDeploy", self.m_cityIndex,1,0,MarchMethodType.MethodRally,1,"",0,1.0,0,false,0, 0)
		self:call('closeSelf')
		return
	end

	local function confirmFunc()
		if self:isSkyBattlefild() then
			self:doSkyAttack()
		else
			self:doAttack()
		end
	end

	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	if self.m_ownerUid and uid ~= self.m_ownerUid then -- 个人集结怪别人不能集结
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("53142924"))
		return 
	end


	if CCCommonUtilsForLua:isFunOpenByKey("Chief_monster_assembly") and self.v_teamCount > 0 then
		-- 661002=领主大人，该单位已有{0}支集结军团。\n确定继续集结进攻吗？
		YesNoDialog:call("show", _lang_1("661002", CC_ITOA(self.v_teamCount)), cc.CallFunc:create(confirmFunc))
		return
	end

	local belong = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "belong")
	if CCCommonUtilsForLua:isFunOpenByKey("teams_number_prompt_pop") and self.v_teamCount > 0 and belong ~= "1" then
		--  53142898=有其他队伍与您的出征目标相同，依然发兵吗？
		local dialog = YesNoDialog:call("show", getLang("53142898"), cc.CallFunc:create(confirmFunc))
		dialog:call("showCancelButton")
		return
	end

	confirmFunc()
	LogController:sendUserBehaviorEvent("world", 2, "boss", "attack")
end

function MonsterTilePopView:doSkyAttack()
	local usepowerStr = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "usePower")
	local boss_decr = GlobalData:call("shared"):getProperty("worldConfig"):getProperty("boss_decr")
	local usePower = usepowerStr ~= "" and atoi(usepowerStr) or boss_decr
	local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
	local canAttack = stamina >= usePower
	if not canAttack then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100047"))
		local dict = CCDictionary:create()
		local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_STAMINA, dict, "137565")
		PopupViewController:addPopupInView(view)
		self:call("closeSelf")
		return
	end
	local index = self.m_cityIndex
    local parentCityIndex = self.m_cityInfo:getProperty("parentCityIndex")
    if parentCityIndex ~= -1 then
        index = parentCityIndex
    end
	local data = {index = index}
	local ctl = require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
	ctl:OpenSkyBossAssembleView(data)

	self:call("closeSelf")
end

function MonsterTilePopView:doAttack()
	local boss_sign = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "boss")
	local useTimesStr = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "useTimes")
	local useTimes = useTimesStr ~= "" and atoi(useTimesStr) or 1
	if boss_sign == "2" and self.m_beAssembleNums < useTimes then -- 这里是首领怪次数耗尽 弹出提示
		self:onAddAttackTime()
		return
	end
	local playerInfo = GlobalData:call("getPlayerInfo")
	if not playerInfo:call("isInAlliance") then -- 没有联盟，去加入联盟页
		self:call('closeSelf')
		LuaController:call("openJoinAllianceView")
		return
	end
	local usepowerStr = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "usePower")
	local boss_decr = GlobalData:call("shared"):getProperty("worldConfig"):getProperty("boss_decr")
	local usePower = usepowerStr ~= "" and atoi(usepowerStr) or boss_decr
	local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
	local canAttack = stamina >= usePower
	if not canAttack then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100047"))
		local dict = CCDictionary:create()
		local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_STAMINA, dict, "137565")
		PopupViewController:addPopupInView(view)
		self:call("closeSelf")
		return
	end
	local index = self.m_cityIndex
    local parentCityIndex = self.m_cityInfo:getProperty("parentCityIndex")
    if parentCityIndex ~= -1 then
        index = parentCityIndex
    end
    AllianceManager:call("openAllianceMassView",index)
	self:call("closeSelf")
end

function MonsterTilePopView:onAddAttackTime(pSender, event)
	local t = {}
    t.itemId = "500002"
	onFireEvent("open_ItemGetMethodView", t)
end
------------------------------ boss end  --------------------------------

------------------------------ monster start--------------------------------
function MonsterTilePopView:secondUpdate(dt)
	if not self.m_cityInfo then return end
	local fieldMonsterInfo = self.m_cityInfo:call("getFieldMonsterInfo")
	if not fieldMonsterInfo then return end
	local countTime = self.m_cityInfo:getProperty("basttileToTime")
	local labelShow = self.ui.m_descriptionText
	local worldMonsterType = fieldMonsterInfo:getProperty('worldMonsterType')
	if worldMonsterType == 1 then
		countTime = fieldMonsterInfo:getProperty("toTime")
		labelShow = self.ui.m_timeLabel
	end
	local toTime = countTime - LuaController:call("getWorldTime")
	if toTime > 0 then
		local timeStr = CCCommonUtilsForLua:call("timeLeftToCountDown", toTime)
		if worldMonsterType == 1 then
			local monsterName = CCCommonUtilsForLua:call("getNameById", self.m_monsterId)
			labelShow:setString(_lang_3("150888", timeStr, monsterName, monsterName))
		else
			labelShow:setString(_lang_2("150889", timeStr))
		end
	else
		self:unscheduleTime()
		self:call('closeSelf')
	end
end

function MonsterTilePopView:updateTimes()
	self.m_attackTimes = self.m_attackTimes + 1
	self.m_saEcCount = self.m_saEcCount - 1
	self.ui.m_leftNumLb:setString(_lang_1("622003", CC_ITOA(self.m_attackTimes)))
end

function MonsterTilePopView:onAttackMonster()
	local needPopup = false
	if self.m_canGoTo then
		local monsterLv = WorldController:call("getInstance"):getProperty("currentMonsterLevel") + 1
		local cmd = Drequire("game.command.IFFindResTileCmd").create(6, monsterLv, nil, 1, "monsterAttack")
		cmd:send()
	else
		-- 八国战场野怪剩余攻打次数
		if self.m_attackTimes == 0 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("622005"))
			return
		end
		local index = self.m_cityIndex
		local parentCityIndex = self.m_cityInfo:getProperty("parentCityIndex")
		if parentCityIndex ~= -1 then
			index = parentCityIndex
		end
		local canAttackMonster = WorldController:call("getInstance"):call("canAttackMonster", self.m_monsterId)
		local state = WorldController:call("getInstance"):call("startCheckAndMarchMonster", index) 
		if state then
			CCSafeNotificationCenter:call("postNotification", GUIDE_INDEX_CHANGE, CCString:create("WildMonster_attack"))   
		elseif not canAttackMonster then
			needPopup = true
		end
	end

	if needPopup then
		-- 目的：跳转到使用体力界面返回在跳回此界面。
		self:retain()
		-- PopupViewController:call("removePopupView", self)
		PopupViewController:call("pushPop", self, true)
		self:release()
	end
	self:call('closeSelf')
	LogController:sendUserBehaviorEvent("world", 2, "monster", "attack")
end

function MonsterTilePopView:onClickAdd()
	local params = {
		saEcCount = self.m_saEcCount,
		saEcMax = self.m_saEcMax,
		saEcItem = self.m_saEcItem,
		typeStr = "mon",
		type = 1,
	}
	local view = Drequire("game.seaWar.boss.SeaWarAttactTimesGetView"):create(params)
    PopupViewController:addPopupView(view)
end
------------------------------ monster end  --------------------------------

function MonsterTilePopView:isSkyBattlefild()
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	local isSkyServer = (serverType == ServerType.SERVER_SKY_BATTLEFIELD or serverType == ServerType.SERVER_SKY_BATTLEFIELD_TEST)
    return isSkyServer
end

function MonsterTilePopView:reqDetail()
	if self.m_cityType == WorldCityType.ActBossTile then
		local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
		local cmd = WorldDetailCommand:create(self.m_cityIndex, self.m_cityInfo:getProperty("tileServerId"))
		cmd:send()
	end
end

function MonsterTilePopView:checkFavorite()
	local params = {
		index = self.m_cityIndex,
		serverId = PlayerInfoController:getCurrentServerId(),
	}
	local state = FavoriteListController.checkIsFavorite(params)
	return state
end

function MonsterTilePopView:onFavoriteClick()
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
	if self:checkFavorite() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("108873"))
		return
	end
	self:call('closeSelf')
	local view = AddFavorite:call("create", self.m_cityIndex, self.m_name)
    PopupViewController:addPopupView(view)
end

function MonsterTilePopView:onShareClick()
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
	-- 苍穹之战 城堡坐标分享
	if self:isSkyBattlefild() and CCCommonUtilsForLua:isFunOpenByKey("sky_cross_mail") then
		return
	end

	if GlobalData:call("getPlayerInfo"):call("isInAlliance") then
		local point = WorldController:call("getPointByIndex", tonumber(self.m_cityIndex))
        local str_info = "";
        local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
        local currentSerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("currentServerId")
        local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
        local state = (CCCommonUtilsForLua:isFunOpenByKey("coordinates_share") and currentSerId~=selfServerId and cross == -1) or (CCCommonUtilsForLua:isFunOpenByKey("coordinates_share") and currentSerId~=cross and cross ~= -1)
        if state then
            str_info = "#"..CC_ITOA(currentSerId)..","
        end
        str_info = str_info..CC_ITOA(point.x)..":"..CC_ITOA(point.y)
        local msg = _lang_1("108808", str_info)
        if state then
            local dialog = "108808"
            local str_table = {
                "[{\"type\":0,",
                "\"text\":\"",
                str_info,
                "\",",
                "\"textColor\":\"0:0:255\"}]"
            }
            local dialogExtraStr = table.concat(str_table)
            local json = string.join("", "\"", "ChatFavorShare", "\",", "\"", str_info, "\"")
            local attachmentId = "{\"description\":{\"useDialog\":true,\"text\":\"" .. dialog .. "\",\"dialogExtra\":".. dialogExtraStr .. "},\"actionArgs\":[" .. json .. "]}"
            ChatController:call("getInstance"):call("sendCountryOldChatFromStandalone", ChannelMsgType.CHANNEL_TYPE_ALLIANCE, ChatType.CHAT_TYPE_ALLIANCE_SYSTEM, msg, dialog, dialogExtraStr, attachmentId)
        else
           if not CCCommonUtilsForLua:isFunOpenByKey("sys_standalone") then
                local msgArr = CCArray:create()
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(msg), "msg")
                dict:setObject(CCString:create(ChatType.CHAT_TYPE_FAVOR_SHARE), "post")
                dict:setObject(CCString:create(""), "sendLocalTime")
                dict:setObject(CCString:create(""), "dialog")
                dict:setObject(msgArr, "resArr")
                dict:setObject(CCString:create(""), "teamUuid")
                ChatController:call("getInstance"):call("sendAllianceMessageCommand", dict)
            else
                local attachmentId = "{\"attachmentId\":\"" .. str_info .. "\"}"
                ChatController:call("getInstance"):call("sendCountryOldChatFromStandalone", ChannelMsgType.CHANNEL_TYPE_ALLIANCE, ChatType.CHAT_TYPE_FAVOR_SHARE, msg, "", "", attachmentId)
            end
        end
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115275"))--115275=分享成功
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
	end
end

function MonsterTilePopView:getRewardBack()
	self.rewardShowData = {}
	local rewardIds = {}
	self.rewardIdData = {}
	local list = {}
	local rewardStr1 = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "reward_show")
	if not string.isNilOrEmpty(rewardStr1) then
		local arr = string.split(rewardStr1,"|")
		table.append(rewardIds, arr)
	end
	self.ui.m_rewardNode1:setVisible(not string.isNilOrEmpty(rewardStr1))
	self.rewardIds = rewardIds

	for j = 1, #rewardIds do
		local rewardId = rewardIds[j]
		if not string.isNilOrEmpty(rewardId) then
			local rewards1 = GlobalData:call("getCachedRewardData", rewardId)
			if not rewards1 then
				table.insert(list,rewardId)
			else
				if not self.rewardIdData[j] then
					self.rewardIdData[j] = {}
					local rwdData = arrayToLuaTable(rewards1)
					for k, v in pairs(rwdData) do
						local itemId = v.value.id
						v.color = self:getItemColor(itemId,tonumber(v.type))
						self.rewardIdData[j][#self.rewardIdData[j] + 1] = v
					end
					table.sort(self.rewardIdData[j], sortfunc)
				end
				if j == 1 then
					table.append(self.rewardShowData, self.rewardIdData[j])
				end
			end
		end
	end
	self:refreshRewardView(self.rewardShowData,1)
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
end

function MonsterTilePopView:getItemColor(itemId,rewardType)
    local tinfo = nil
    local color = 0
	if rewardType == RewardTypeConfig.R_WOOD or rewardType == RewardTypeConfig.R_STONE or rewardType == RewardTypeConfig.R_IRON or rewardType == RewardTypeConfig.R_FOOD or rewardType == RewardTypeConfig.R_SILVER or rewardType == RewardTypeConfig.R_YINBI or rewardType == RewardTypeConfig.R_SANDSTONE or rewardType == RewardTypeConfig.R_CARBITE or rewardType == RewardTypeConfig.R_MARBLE or rewardType == RewardTypeConfig.R_GRANITE or rewardType == RewardTypeConfig.R_LIMESTONE then
		color = 2
    elseif rewardType == RewardTypeConfig.R_EQUIP then
        tinfo = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(itemId)) 
        color =  atoi(tinfo:call("getColor")) 
	else
		tinfo = ToolController:call("getToolInfoByIdForLua", atoi(itemId))
    	color = atoi(tinfo:getProperty("color"))
    end
    return color
end

function MonsterTilePopView:unscheduleTime()
    if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end 

function MonsterTilePopView:onEnter()
	if self.ui and self.ui.m_btn then
		LuaScriptGuideController:getInstance():addUI("world_Attack_monster_Btn", self.ui.m_btn)
	end
	local world = WorldMapView:call("instance")
	if world then
		world:call("hideDirection")
	end
	registerScriptObserver(self, self.onDetailCallback, "GET_WORLD_DETAIL_CMD_BACK")
	registerScriptObserver(self, self.setRewardData, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
	if self.m_cityType == WorldCityType.ActBossTile then
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:refreshDisapearTime(dt) end, 1, false)
		self:reqDetail()
		registerScriptObserver(self, self.refreshAtkRemainTime, "refresh_remainAttackTime")
	else
		CCSafeNotificationCenter:call("postNotification", GUIDE_INDEX_CHANGE, CCString:create("WL_monster"))
		registerScriptObserver(self, self.updateTimes, "MsgSeaWarAttactTimesUpdate")
		local key = "monsterIntro"
		if not CCCommonUtilsForLua:isFunOpenByKey("new_story_guide") and not FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", key) and not GuideController:call("share"):call("isInTutorial") then
			onFireEvent("open_TipsWithPicView", {type=7})
			FunBuildController:call("SendRecordeToServer", key)
		end
	end
	if CCCommonUtilsForLua:isFunOpenByKey("first_enter_march_guide") then
		LuaScriptGuideController:getInstance():push("54073593")
	end
end

function MonsterTilePopView:onExit()
	LuaScriptGuideController:getInstance():rmUI("world_Attack_monster_Btn")
	local world = WorldMapView:call("instance")
	if world then
		world:call("updateAllianceMarkDirection")
		world:call("updateDirection")
	end
	unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
	unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
	if self.m_cityType == WorldCityType.ActBossTile then
		unregisterScriptObserver(self, "refresh_remainAttackTime")
	else
		unregisterScriptObserver(self, "MsgSeaWarAttactTimesUpdate")
		LuaScriptGuideController:getInstance():rmUI("MonsterAttack_INF_1")
	end
	self:unscheduleTime()
end

function MonsterTilePopView:onTouchBegan( x,y )
	return true 
end

function MonsterTilePopView:onTouchMoved( x,y )
end

function MonsterTilePopView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x, y) then
        self:call('closeSelf')
    end
end

function MonsterTilePopView:getGuideNode(key)
	if  key == "WildMonster_attack" and self.ui.m_btn then
		local function callBack()
            self:onAttackButton()
        end
        GuideController:call("setCallback", cc.CallFunc:create(callBack))
        return self.ui.m_btn
    end
	return nil
end

return MonsterTilePopView