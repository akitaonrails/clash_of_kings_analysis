--[[ 
	新战报简洁界面
    2019.10.18   Awen
 ]]

local MailBattleReportNode = class("MailBattleReportNode", function() return CCNode:create() end)
local MailManager = require("game.Mail.MailManager").getInstance()

--子节点标签
local LAYER_TAG = {
	SUMMARY = 1,
	EXTRA = 2,
	ATTRBUTE = 3,
	DETAIL = 4
}

------------------------------------
-- 标题
local MailBattleReportTitleLayer = class("MailBattleReportTitleLayer", function() return cc.Layer:create() end )

function MailBattleReportTitleLayer.create(dialogId, btnCallback)
    local ret = MailBattleReportTitleLayer.new()
    ret:initView(dialogId, btnCallback)
    return ret
end

function MailBattleReportTitleLayer:initView( dialogId, btnCallback )
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_TitleLayer.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
    self:addChild(nodeccb)
    self.v_btnCallback = btnCallback

    self.m_labelTitle:setString(getLang(dialogId))
    self.m_btn:setVisible(self.v_btnCallback ~= nil)
end

function MailBattleReportTitleLayer:onClickBtn(  )
    if self.v_btnCallback then
        self.v_btnCallback()
    end
end

function MailBattleReportTitleLayer:getHeight(  )
    return self.m_nodeRoot:getContentSize().height
end

-- ---------------------------------
-- 邮件概述
local MailBattleReportSummaryLayer = class("MailBattleReportSummaryLayer", function() return cc.Layer:create() end )

function MailBattleReportSummaryLayer.create(data, isAtk, mailInfo, attUser, defUser)
    local ret = MailBattleReportSummaryLayer.new()
    ret:initView(data, isAtk, mailInfo, attUser, defUser)
    return ret
end

function MailBattleReportSummaryLayer:initView( data, isAtk, mailInfo, attUser, defUser )
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_SummaryLayer.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
    self:addChild(nodeccb)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
	
	self.v_mailInfo = mailInfo
	self.v_isAtk = isAtk

    self.m_labelPower:setString(getLang("102163"))      --102163=战斗力
    self.m_labelTotal:setString(getLang("9711596"))     --9711596=士兵人数
    self.m_labelKill:setString(getLang("105543"))       --105543=消灭
    self.m_labelDead:setString(getLang("105544"))       --105544=损失
    self.m_labelHurt:setString(getLang("105545"))       --105545=受伤
    self.m_labelLive:setString(getLang("114113"))       --114113=存活
    self.m_labelHeal:setString(getLang("111402"))       --111402=战地医疗
    self.m_labelTrapLoss:setString(getLang("105555"))   --105555=陷阱损失

	-- 是否超级集结
	if mailInfo:getProperty("isSuperAggregation") then
		self.m_nodeTeam:setVisible(true)
		self.m_labelTeam:setString(getLang("163000"))	--163000=超级集结
	else
		self.m_nodeTeam:setVisible(false)
	end

	self.m_createTimeNode:setVisible(false)
	local createTime = mailInfo:getProperty("createTime")/1000
	local str = CCCommonUtilsForLua:call("timeStampToDate", createTime)
	self.m_createTimeLabel:setString(str)
	
    local isAttack, mailPower, mailReport, mailArmyTotal, mailAlliance, mailGenKill, mailTowerKill, mailFortLost
	if isAtk then
		isAttack = {true, false}
		self.v_mailUser = {attUser, defUser}
		mailPower = {mailInfo:getProperty("atkPowerLost"), mailInfo:getProperty("defPowerLost")}
		mailReport = {mailInfo:getProperty("attReport"), mailInfo:getProperty("defReport")}
		mailArmyTotal = {mailInfo:getProperty("atkArmyTotal"), mailInfo:getProperty("defArmyTotal")}
		mailAlliance = {mailInfo:getProperty("atkAlliance"), mailInfo:getProperty("defAlliance")}
		mailGenKill = {mailInfo:getProperty("atkGenKill"), mailInfo:getProperty("defGenKill")}
		mailTowerKill = {nil, mailInfo:getProperty("defTowerKill")}
		mailFortLost = {nil, mailInfo:getProperty("defFortLost")}
    else
		isAttack = {false, true}
		self.v_mailUser = {defUser, attUser}
		mailPower = {mailInfo:getProperty("defPowerLost"), mailInfo:getProperty("atkPowerLost")}
		mailReport = {mailInfo:getProperty("defReport"), mailInfo:getProperty("attReport")}
		mailArmyTotal = {mailInfo:getProperty("defArmyTotal"), mailInfo:getProperty("atkArmyTotal")}
		mailAlliance = {mailInfo:getProperty("defAlliance"), mailInfo:getProperty("atkAlliance")}
		mailGenKill = {mailInfo:getProperty("defGenKill"), mailInfo:getProperty("atkGenKill")}
		mailTowerKill = {mailInfo:getProperty("defTowerKill"), nil}
		mailFortLost = {mailInfo:getProperty("defFortLost"), nil}
	end
	
	local monsterType = mailInfo:getProperty("monsterType")
	local monsterDifficulty = mailInfo:getProperty("monsterDifficulty")
	local isShowPoint = true
	local battleType = mailInfo:getProperty("battleType")
	if battleType == 10 or battleType == 11 or battleType == 14 or battleType == 15 or battleType == 16
	or battleType == eBattleType.eBattleType_POWER_VERIFY_FIGHT then
		isShowPoint = false
		self.m_nodePos1:setVisible(false)
		self.m_nodePos2:setVisible(false)
	elseif battleType == 20 then
		isShowPoint = false
		self.m_underline1:setVisible(false)
		self.m_underline2:setVisible(false)
		self.m_labelPos1:setString(getLang("620026"))	--620026=皇家角斗场
		self.m_labelPos2:setString(getLang("620026"))	--620026=皇家角斗场
	elseif battleType == eBattleType.eBattleType_GENERAL_AWAKE_CHALLENGE_FIGHT then
		self.m_nodePos2:setVisible(false)
		self.m_labelHurt:setString(getLang("683597"))       --683597=被杀比例
		self.m_labelLive:setString(getLang(""))
		self.m_labelHeal:setString(getLang(""))       
		self.m_labelTrapLoss:setString(getLang(""))   
	end

	for i = 1, 2 do
		-- 攻防标签
		self:setFlag(isAttack[i], self["m_sprFlag"..i], self["m_labelFlag"..i])
		
		if self.v_mailUser[i] then
			-- 坐标
			if isShowPoint then
				local _pointId = tonumber(self.v_mailUser[i].pointId)
				local _point = WorldController:call('getPointByIndex', _pointId)
				local _serverType = mailInfo:getProperty("serverType")
				if _serverType >= ServerType.SERVER_BATTLE_FIELD then
					local mapType = WorldController:call("getMapTypeByServerType", _serverType)
					_point = WorldController:call("getPointByMapTypeAndIndex", _pointId, mapType)
				end
				self["m_labelPos"..i]:setString(getLang("105521", tostring(_point.x), tostring(_point.y)))	--105521=X：{0} Y：{1}
			end

			-- 战斗力
			if mailPower[i] == 0 then
				self["m_labelPower"..i]:setString(getLang("105508"))	-- 105508=无损失
			else
				self["m_labelPower"..i]:setString("-"..CC_CMDITOA(mailPower[i]))
			end

			-- 士兵人数
			local kill = 0
			local dead = 0
			local hurt = 0
			local heal = 0
			local live = 0
			local fort = 0
			
			if mailReport[i] then
				for _,v in ipairs(arrayToLuaTable(mailReport[i]) or {}) do
					dead = dead + (tonumber(v.dead) or 0)
					hurt = hurt + (tonumber(v.hurt) or 0)
					kill = kill + (tonumber(v.kill) or 0)
					heal = heal + (tonumber(v.heal) or 0)
					live = live + (tonumber(v.num) or 0)
				end
			end

			if mailArmyTotal[i] then
				local _d = dictToLuaTable(mailArmyTotal[i])
				dead = tonumber(_d.dead) or 0
				hurt = tonumber(_d.hurt) or 0
				kill = tonumber(_d.kill) or 0
				live = tonumber(_d.num) or 0
			end

			if mailGenKill[i] then
				for _,v in ipairs(arrayToLuaTable(mailGenKill[i]) or {}) do
					kill = kill + (tonumber(v) or 0)
				end
			end

			if mailTowerKill[i] then
				for _,v in ipairs(arrayToLuaTable(mailTowerKill[i]) or {}) do
					kill = kill + (tonumber(v.kill) or 0)
				end
			end

			if mailFortLost[i] then
				for _,v in ipairs(arrayToLuaTable(mailFortLost[i]) or {}) do
					kill = kill + (tonumber(v.kill) or 0)
					fort = fort + (tonumber(v.dead) or 0)
				end
			end

			self["m_labelTotal"..i]:setString(CC_CMDITOA(dead + hurt + live))	--士兵人数
			self["m_labelKill"..i]:setString(CC_CMDITOA(kill))		--消灭
			self["m_labelDead"..i]:setString(CC_CMDITOA(dead))		--损失
			self["m_labelHurt"..i]:setString(CC_CMDITOA(hurt))		--受伤
			self["m_labelLive"..i]:setString(CC_CMDITOA(live))		--存活
			self["m_labelHeal"..i]:setString(CC_CMDITOA(heal))		--战地医疗
			self["m_labelTrapLoss"..i]:setString(CC_CMDITOA(fort))	--陷阱损失

			if battleType == eBattleType.eBattleType_GENERAL_AWAKE_CHALLENGE_FIGHT then
				self["m_labelLive"..i]:setString("")
				self["m_labelHeal"..i]:setString("")		
				self["m_labelTrapLoss"..i]:setString("")	
				if i == 1 then
					self["m_labelHurt"..i]:setString("")			
				else 
					local total = dead + hurt + live
					if total > 0 then
						local rateStr = string.format("%.2f%%", dead*100/total)
						self["m_labelHurt"..i]:setString(rateStr)
					else
						self["m_labelHurt"..i]:setString("0")
					end
					local dict = CCDictionary:create()
					dict:setObject(self["m_nodeExtInfo" .. i], "parentNode")
					dict:setObject(CCString:create(tostring(monsterType)), "monsterType")
					dict:setObject(CCString:create(tostring(monsterDifficulty)), "monsterDifficulty")
					dict:setObject(CCString:create("0.5"), "scale")
					local hatCtrl = require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance()
					hatCtrl:addArmyAndDifficultyNode(dict)
				end
			end
		end
		local _name, _head = MailManager:getHeadAndName(self.v_mailUser[i], 60)
		if _name then
			if self.v_mailUser[i] and string.isNilOrEmpty(self.v_mailUser[i].monster) and string.isNilOrEmpty(self.v_mailUser[i].npcId) then
				if mailAlliance[i] then
					_name = getLang("105595", _name)	--105595={0}的队伍
				elseif self.v_mailUser[i].alliance then
					_name = string.format("[%s]%s", self.v_mailUser[i].alliance, _name)
				end
			end
			self["m_labelName"..i]:setString(_name)
		end

		self["m_nodePic"..i]:removeAllChildren()
		if _head then
			_head:setPosition(cc.p(30, 30))
			self["m_nodePic"..i]:addChild(_head)
		end
	end
end

function MailBattleReportSummaryLayer:setFlag(isAtk, spr, label)
	if isAtk then
		local _frame = CCLoadSprite:call("getSF", "DEC_biaotihongguang.png")
		if _frame then
			spr:setSpriteFrame(_frame)
		end
		label:setColor(cc.c3b(127, 35, 29))
		label:setString(getLang("9711594"))	--9711594=攻方
	else
		local _frame = CCLoadSprite:call("getSF", "DEC_biaotilanguang.png")
		if _frame then
			spr:setSpriteFrame(_frame)
		end
		label:setColor(cc.c3b(29, 80, 125))
		label:setString(getLang("9711595"))	--9711595=守方
	end
end

function MailBattleReportSummaryLayer:setTimeVisible(visible)
	self.m_createTimeNode:setVisible(visible)
end

function MailBattleReportSummaryLayer:getHeight(  )
    return self.m_nodeRoot:getContentSize().height
end

function MailBattleReportSummaryLayer:onTouchBegan(x, y)
	return isTouchInsideVis(self.m_nodePos1, x, y) or isTouchInsideVis(self.m_nodePos2, x, y) 
		or isTouchInsideVis(self.m_nodePic1, x, y) or isTouchInsideVis(self.m_nodePic2, x, y)
end

function MailBattleReportSummaryLayer:onTouchMoved(x, y)
end

function MailBattleReportSummaryLayer:onTouchEnded(x, y)
	if isTouchInsideVis(self.m_nodePos1, x, y) then
		MailManager:gotoWorldPoint(self.v_mailUser[1])
		
	elseif isTouchInsideVis(self.m_nodePos2, x, y) then
		MailManager:gotoWorldPoint(self.v_mailUser[2])
		
	elseif isTouchInsideVis(self.m_nodePic1, x, y) then
		MailManager:reqGeneralsInfo(self.v_isAtk)

	elseif isTouchInsideVis(self.m_nodePic2, x, y) then
		MailManager:reqGeneralsInfo(not self.v_isAtk)
	end
end

function MailBattleReportSummaryLayer:getNames()
	return {self["m_labelName1"]:getString(),self["m_labelName2"]:getString()}
end

-- ---------------------------------
-- 英雄&龙&阵法&魔法
local MailBattleReportExtraLayer = class("MailBattleReportExtraLayer", function() return cc.Layer:create() end )

function MailBattleReportExtraLayer.create( data, isAtk, mailInfo, attReport, defReport )
    local ret = MailBattleReportExtraLayer.new()
    ret:initView(data, isAtk, mailInfo, attReport, defReport)
    return ret
end

function MailBattleReportExtraLayer:initView( data, isAtk, mailInfo, attReport, defReport )
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_ExtraLayer.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
	self:addChild(nodeccb)
	registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
	CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")

	self.v_isAtk = isAtk
	local _xmlData = CCCommonUtilsForLua:getGroupByKey("mail_detail_config")
	self.v_hasData = {}
	self.m_formation1 = false--新阵法
	self.m_formation2 = false
	local atkFormation = mailInfo:getProperty("atkFormation")
	local defFormation = mailInfo:getProperty("defFormation")
	local atkTacticsArmy = 0
	local defTacticsArmy = 0
	xpcall(function()
		--防止c++属性不存在
		atkTacticsArmy = mailInfo:getProperty("atkTactics") or 0
		defTacticsArmy = mailInfo:getProperty("defTactics") or 0
	end, function() end)
	self.m_aktTacticsArmy = atkTacticsArmy
	self.m_defTacticsArmy = defTacticsArmy
	if isAtk then
		self.m_formation1 = atkFormation>0
		self.m_formation2 = defFormation>0
		self.v_hasData[1] = self:setHero(mailInfo:getProperty("atkBattleGenerals"), 1)
		self.v_hasData[2] = self:setDragon(mailInfo:getProperty("atkDrag"), 1)
		self.v_hasData[3] = self:setMagic(mailInfo:getProperty("atkMagic"), 1)
		self.v_hasData[4] = self:setTactical(mailInfo:getProperty("atkTactical"), 1, _xmlData, atkFormation, atkTacticsArmy)
		
		local battleType = mailInfo:getProperty("battleType")
		if battleType == eBattleType.eBattleType_POWER_VERIFY_FIGHT then
			local _defUser = dictToLuaTable(mailInfo:getProperty("defUser"))
			local allData = luaXmlController:getGroupByKey('luaxml_power_verify')
			local monsterData = allData[_defUser.uid]
			if monsterData and monsterData.additional then
				local infoTbl = string.splitNSep(monsterData.additional, '|;')
				-- local additional = 'tile_pop_icon21.png;52660308|tile_pop_icon21.png;52660308|tile_pop_icon21.png;52660308|tile_pop_icon21.png;52660308'
				-- local infoTbl = string.splitNSep(additional, '|;')
				for i = 1, 4 do
					if infoTbl[i] then
						self["m_picNode2" .. i]:removeAllChildren()
						local spr = CCLoadSprite:createSprite(infoTbl[i][1])
						CCCommonUtilsForLua:call('setSpriteMaxSize', spr, 70)
						self["m_picNode2" .. i]:addChild(spr)
						self["m_labelName2" .. i]:setString(getLang(infoTbl[i][2]))
					end
				end
			end
		else
			self.v_hasData[5] = self:setHero(mailInfo:getProperty("defBattleGenerals"), 2)
			self.v_hasData[6] = self:setDragon(mailInfo:getProperty("defDrag"), 2)
			self.v_hasData[7] = self:setMagic(mailInfo:getProperty("defMagic"), 2)
			self.v_hasData[8] = self:setTactical(mailInfo:getProperty("defTactical"), 2, _xmlData, defFormation, defTacticsArmy)
		end
	else
		self.m_aktTacticsArmy = defTacticsArmy
		self.m_defTacticsArmy = atkTacticsArmy
		self.m_formation1 = defFormation>0
		self.m_formation2 = atkFormation>0
		self.v_hasData[1] = self:setHero(mailInfo:getProperty("defBattleGenerals"), 1)
		self.v_hasData[2] = self:setDragon(mailInfo:getProperty("defDrag"), 1)
		self.v_hasData[3] = self:setMagic(mailInfo:getProperty("defMagic"), 1)
		self.v_hasData[4] = self:setTactical(mailInfo:getProperty("defTactical"), 1, _xmlData, defFormation, defTacticsArmy)
		
		self.v_hasData[5] = self:setHero(mailInfo:getProperty("atkBattleGenerals"), 2)
		self.v_hasData[6] = self:setDragon(mailInfo:getProperty("atkDrag"), 2)
		self.v_hasData[7] = self:setMagic(mailInfo:getProperty("atkMagic"), 2)
		self.v_hasData[8] = self:setTactical(mailInfo:getProperty("atkTactical"), 2, _xmlData, atkFormation, atkTacticsArmy)
	end

	
	if  self:isNostalgicDragon() then 
		for index = 1,4 do 
			if index ~= 2 then 
				self["m_nodeItem2"..index]:setVisible(false)
				self["m_nodeItem1"..index]:setVisible(false)
			end 
		end 
        
		local x1,y1 = self.m_pNode10:getPosition()
		self.m_nodeItem12:setPosition(ccp(x1,y1))

		local x2,y2 = self.m_pNode20:getPosition()
		self.m_nodeItem22:setPosition(ccp(x2,y2))
	end 

	self.m_bg11:setVisible(not self:isNostalgicDragon())
	self.m_bg12:setVisible(self:isNostalgicDragon())
	self.m_bg21:setVisible(not self:isNostalgicDragon())
	self.m_bg22:setVisible(self:isNostalgicDragon())
end

function MailBattleReportExtraLayer:isNostalgicDragon()
    return CCCommonUtilsForLua:isFunOpenByKey('onNostalgicDragon')
end 
-- 设置英雄
function MailBattleReportExtraLayer:setHero(data, index)
	if data then
		data = arrayToLuaTable(data)
		-- dump(data, 'MailBattleReportExtraLayer:setHero')
		if data and #data > 0 then
			data = data[1]
			local _heroId = data.generalId
			-- 名字
			self["m_labelName"..index.."1"]:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup","general_base",_heroId,"name")))
			
			-- 头像
			self["m_picNode"..index.."1"]:removeAllChildren()
			local _headStr = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",_heroId,"pic")
			local _head
			if data.marchSkinId and data.marchSkinId ~= "" then
				_head = CCLoadSprite:createSprite(string.format("%s_%s.png", _headStr, data.marchSkinId))
			else
				_head = CCLoadSprite:createSprite(string.format("%s.png", _headStr))
			end
			CCCommonUtilsForLua:call('setSpriteMaxSize', _head, 70)
			self["m_picNode"..index.."1"]:addChild(_head)

			-- 等级
			if atoi(data.level) > 0 then
				self["m_labelLv"..index.."1"]:setString("Lv."..data.level)
			end
			return true
		end
	end
	
	self["m_labelName"..index.."1"]:setString(getLang("9711599"))	--9711599=未任命英雄
	return false
end

-- 设置龙
function MailBattleReportExtraLayer:setDragon(data, index)
	if data then
		data = arrayToLuaTable(data)
		-- dump(data, 'MailBattleReportExtraLayer:setDragon')
		if data and #data > 0 then
			data = data[1]
			local _baseId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new",data.dragonId,"base_id")
			if _baseId then
				-- 名字
				self["m_labelName"..index.."2"]:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",_baseId,"name")))
				-- 头像
				local _picStr = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",_baseId,"head_icon")..".png"
				local _headSpr = CCLoadSprite:createSprite(_picStr)
				self["m_picNode"..index.."2"]:removeAllChildren()
				CCCommonUtilsForLua:call('setSpriteMaxSize', _headSpr, 70)
				self["m_picNode"..index.."2"]:addChild(_headSpr)
				-- 等级
				if atoi(data.level) > 0 then
					self["m_labelLv"..index.."2"]:setString("Lv."..data.level)
				end
				return true
			end
		end
	end

	self["m_labelName"..index.."2"]:setString(getLang("9711600"))	--9711600=未任命龙
	return false
end

-- 设置魔法
function MailBattleReportExtraLayer:setMagic(data, index)
	if data then
		data = dictToLuaTable(data)
		if data then
			-- dump(data, 'MailBattleReportExtraLayer:setMagic')
			-- 名字
			self["m_labelName"..index.."3"]:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup","magic_activation",data.id,"name")))
			-- 图标
			local _picStr = CCCommonUtilsForLua:call("getPropByIdGroup","magic_activation",data.id,"icon")..".png"
			local _headSpr = CCLoadSprite:createSprite(_picStr)
			self["m_picNode"..index.."3"]:removeAllChildren()
			CCCommonUtilsForLua:call('setSpriteMaxSize', _headSpr, 70)
			self["m_picNode"..index.."3"]:addChild(_headSpr)
			-- 等级
			if atoi(data.level) > 0 then
				self["m_labelLv"..index.."3"]:setString(string.format("Lv.%s", data.level))
			end
			return true
		end
	end

	self["m_labelName"..index.."3"]:setString(getLang("9711601"))	--9711601=未佩戴魔法
	return false
end

-- 设置阵法
function MailBattleReportExtraLayer:setTactical(data, index, xmlData, formation, tacticsArmy)
	local _picNode = table.concat({"m_picNode", index, '4'}, '')
	_picNode = self[_picNode]
	local _labelName = table.concat({'m_labelName', index, '4'}, '')
	_labelName = self[_labelName]
	if formation == 0 then
		if xmlData and data and data ~= "" then
			-- dump(data, 'MailBattleReportExtraLayer:setTactical')
			-- 名字
			_labelName:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup","Aormation_info",data,"name")))
			-- 图标
			for k,v in pairs(xmlData or {}) do
				if v.config_id == data then
					CCLoadSprite:call("loadDynamicResourceByName", v.dyRes)
					local _picStr = v.type_Icon..".png"
					local _headSpr = CCLoadSprite:createSprite(_picStr)
					_picNode:removeAllChildren()
					CCCommonUtilsForLua:call('setSpriteMaxSize', _headSpr, 70)
					_picNode:addChild(_headSpr)
					break
				end
			end
			return true
		end
	else
		--新阵法
		_labelName:setString(getLang('9711884'))--9711884=阵法
		CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
		local _picStr = 'icon_battle_book.png'
		local _headSpr = CCLoadSprite:createSprite(_picStr)
		_picNode:removeAllChildren()
		CCCommonUtilsForLua:call('setSpriteMaxSize', _headSpr, 70)
		_picNode:addChild(_headSpr)
		return true
	end
	--战绩书
	if tacticsArmy>0 then
		CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
		_picNode:removeAllChildren()
		local _control = BattleBookCtl.getInstance()
		_labelName:setString(getLang('361001'))
		local node = cc.Node:create()
		local bg = CCLoadSprite:createSprite("zhanjishu_book.png")
		local armyIcon = _control:getAymyIconByType(tacticsArmy)
		local aymySpr = CCLoadSprite:createSprite(armyIcon..".png")
		aymySpr:setScale(0.65)
		aymySpr:setPositionX(15)
		node:addChild(bg)
		node:addChild(aymySpr)
		node:setScale(0.35)
		_picNode:addChild(node)
		return true
	end

	_labelName:setString(getLang("9711602"))	--9711602=未装备阵法
	return false
end

function MailBattleReportExtraLayer:getHeight(  )
    return   self:isNostalgicDragon() and 145 or  self.m_nodeRoot:getContentSize().height
end

function MailBattleReportExtraLayer:onTouchBegan(x, y)
	for i = 1, 2 do
		for j = 1, 4 do
			if isTouchInsideVis(self[string.format("m_sprBg%d%d", i, j)], x, y) then
				return true
			end
		end
	end
	return false
end

function MailBattleReportExtraLayer:onTouchMoved(x, y)
end

function MailBattleReportExtraLayer:onTouchEnded(x, y)
	if self.v_hasData[1] and isTouchInsideVis(self.m_sprBg11, x, y) then
		MailManager:reqHeroInfo(self.v_isAtk)

	elseif self.v_hasData[2] and isTouchInsideVis(self.m_sprBg12, x, y) then
		MailManager:reqDragonInfo(self.v_isAtk)

	elseif self.v_hasData[3] and isTouchInsideVis(self.m_sprBg13, x, y) then
		MailManager:reqMagicInfo(self.v_isAtk)

	elseif self.v_hasData[4] and isTouchInsideVis(self.m_sprBg14, x, y) then
		if self.m_formation1 then
			MailManager:reqFormationInfo(self.v_isAtk)
		elseif self.m_aktTacticsArmy>0 then
			--战绩书
		else
			MailManager:reqTacticalInfo(self.v_isAtk)
		end

	elseif self.v_hasData[5] and isTouchInsideVis(self.m_sprBg21, x, y) then
		MailManager:reqHeroInfo(not self.v_isAtk)

	elseif self.v_hasData[6] and isTouchInsideVis(self.m_sprBg22, x, y) then
		MailManager:reqDragonInfo(not self.v_isAtk)

	elseif self.v_hasData[7] and isTouchInsideVis(self.m_sprBg23, x, y) then
		MailManager:reqMagicInfo(not self.v_isAtk)

	elseif self.v_hasData[8] and isTouchInsideVis(self.m_sprBg24, x, y) then
		if self.m_formation2 then
			MailManager:reqFormationInfo(not self.v_isAtk)
		elseif self.m_defTacticsArmy>0 then
			-- 战绩书
		else
			MailManager:reqTacticalInfo(not self.v_isAtk)
		end
		
	end
end

-- ---------------------------------
-- 部队属性单元格
local MailBattleReportAttributeCell = class("MailBattleReportAttributeCell", function() return cc.Layer:create() end )

function MailBattleReportAttributeCell.create( data )
    local ret = MailBattleReportAttributeCell.new()
    ret:initView(data)
    return ret
end

function MailBattleReportAttributeCell:initView( data )
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_ArmyAttributeCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
    self:addChild(nodeccb)
    if data then
		self.m_labelMid:setString(getLang(data.name))
		local labelHeight = self.m_labelMid:getContentSize().height
		if labelHeight > 30 then
			self.m_nodeRoot:setContentSize(cc.size(640,labelHeight+10))
			self.m_labelMid:setPositionY(labelHeight/2+5)
			self.m_labelLeft:setPositionY(labelHeight/2+5)
			self.m_labelRight:setPositionY(labelHeight/2+5)
		end

		local _mark = ""
		if data.mark == 1 then
			_mark = "-"
		elseif data.mark == 2 then
			_mark = "+"
		end

		local _type = ""
		if data.type == 0 then
			_type = "%"
		end

		if data.valueLeft == 0 then
			self.m_labelLeft:setString("~")
		else
			self.m_labelLeft:setString(string.format("%s%d%s", _mark, data.valueLeft, _type))
		end
		if data.valueRight == 0 then
			self.m_labelRight:setString("~")
		else
			self.m_labelRight:setString(string.format("%s%d%s", _mark, data.valueRight, _type))
		end

		if data.detailLeftStr and data.detailRightStr then
			registerTouchHandler(self)
			self:setSwallowsTouches(false)
		end
		self.m_data = data
	end
	self.touchCount = 0
	self.touchType = 0
end

function MailBattleReportAttributeCell:getHeight(  )
    return self.m_nodeRoot:getContentSize().height
end

function MailBattleReportAttributeCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.m_nodeRoot, x, y) then
    	self.touchCount = self.touchCount + 1
    	if self.touchCount >= 5 then
    		self.touchCount = 0
    		self:showGmDetailInfo()
    	end
    	return true
    end
end

function MailBattleReportAttributeCell:onTouchEnded(x, y)
    
end

function MailBattleReportAttributeCell:showGmDetailInfo()
	local gmFlag = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gmFlag")
	if gmFlag == 1 and self.m_data and self.m_data.detailLeftStr and self.m_data.detailRightStr then
		local data = self.m_data
		local str = string.format("mail Attribute[%s] \n    left_effect:%s \n    right_effect:%s", getLang(data.name), data.detailLeftStr, data.detailRightStr)
		local view = Drequire("commonView.debugDialogInfoView"):create(str)
	    PopupViewController:addPopupView(view)
	end
end

-- ---------------------------------
-- 部队属性按钮
local MailBattleReportAttributeBtn = class("MailBattleReportAttributeBtn", function() return cc.Layer:create() end )

function MailBattleReportAttributeBtn.create(callback)
    local ret = MailBattleReportAttributeBtn.new()
    ret:initView(callback)
    return ret
end

function MailBattleReportAttributeBtn:initView(callback)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_ArmyAttributeBtn.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
    self:addChild(nodeccb)
	self.callback = callback
end

function MailBattleReportAttributeBtn:setFoldLabel(isFold)
	if isFold then
		self.m_labelBtn:setString(getLang("9711598"))	--9711598=展开更多
	else
		self.m_labelBtn:setString(getLang("103667"))	--103667=收起
	end
end

function MailBattleReportAttributeBtn:onClickBtn(  )
	if self.callback then
		self:callback()
	end
	-- local _dict = CCDictionary:create()
	-- _dict:setObject(CCString:create("1"), self.v_fold)
	-- _dict:setObject(CCString:create(tostring(self.v_addHeight)), "offset")
    -- CCSafeNotificationCenter:postNotification("BattleReportMailPopUpView::onChangeState", _dict)
end

function MailBattleReportAttributeBtn:getHeight(  )
    return self.m_nodeRoot:getContentSize().height
end

-- ---------------------------------
-- 部队属性
local MailBattleReportAttributeLayer = class("MailBattleReportAttributeLayer", function() return cc.Layer:create() end )

function MailBattleReportAttributeLayer.create(parent, data, isAtk, mailInfo )
    local ret = MailBattleReportAttributeLayer.new()
    ret:initView(parent, data, isAtk, mailInfo)
    return ret
end

function MailBattleReportAttributeLayer:initView(parent, data, isAtk, mailInfo )
	self.parent = parent
	self.mailInfo = mailInfo
    local _title = MailBattleReportTitleLayer.create("114140")    --114140=部队属性
    self:addChild(_title)
	self.heightTitle = _title:getHeight()

	self:initData(data, isAtk, mailInfo)
end

function MailBattleReportAttributeLayer.createNoTitle(parent, data, isAtk, mailInfo )
    local ret = MailBattleReportAttributeLayer.new()
    ret:initViewNoTitle(parent, data, isAtk, mailInfo)
    return ret
end

function MailBattleReportAttributeLayer:initViewNoTitle(parent, data, isAtk, mailInfo )
	self.parent = parent
	self.mailInfo = mailInfo
	self.heightTitle = 0
	
	self:initData(data, isAtk, mailInfo)
end

function MailBattleReportAttributeLayer:initData(data, isAtk, mailInfo)
	local _effectArray
	if isAtk then
		_effectArray = {mailInfo:getProperty("atkWarEffect"), mailInfo:getProperty("dfWarEffect")}
	else
		_effectArray = {mailInfo:getProperty("dfWarEffect"), mailInfo:getProperty("atkWarEffect")}
	end
	local _dataEffect = {}
	for i,v in ipairs(_effectArray or {}) do
		for _,vv in ipairs(arrayToLuaTable(v) or {}) do
			for kkk,vvv in pairs(vv or {}) do
				local _value = tonumber(vvv) or 0
				if _value > 0.0001 or _value < -0.0001 then 
					_dataEffect[kkk] = _dataEffect[kkk] or {}
					if i == 1 then
						_dataEffect[kkk].left = _value
					else
						_dataEffect[kkk].right = _value
					end
				end
			end
		end
	end

	self.data = self:setDataByTable(_dataEffect, mailInfo)

	self.isFold = true
	self.cells = {}
	self:refresh()
end

function MailBattleReportAttributeLayer:setDataByTable(_dataEffect, mailInfo)
	-- dump(_dataEffect, 'MailBattleReportAttributeLayer:initView')
	local pointType = mailInfo:getProperty("pointType")
	local atkHelper = mailInfo:getProperty("atkHelper")
	local defHelper = mailInfo:getProperty("defHelper")
	local isRelly = (atkHelper and atkHelper:count() > 0) or (defHelper and defHelper:count() > 0)
	local effectMap = GeneralManager:call("getInstance"):getProperty("GeneralAttMap")
	-- Dprint('MailBattleReportAttributeLayer:initView isRelly', tostring(isRelly), pointType)

	local gmFlag = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gmFlag")
	local _no_troop_combatreport = isFunOpenByKey("no_troop_combatreport")
	
	local temp_data = {}
	for k,v in pairs(effectMap or {}) do
		-- Dprint('MailBattleReportAttributeLayer:initView effect', v:getProperty("effect"), v:getProperty("bMail"),self:isAttriTypeOK(v:getProperty("situation"), pointType),isRelly, v:getProperty("rellyshow"))
		if v:getProperty("bMail") and self:isAttriTypeOK(v:getProperty("situation"), pointType)
			and self:isRellyShow(isRelly, v:getProperty("rellyshow"))
			then
			
			local bAttack = v:getProperty("bAttack")
			local bDefence = v:getProperty("bDefence")

			local effectStr = v:getProperty("effect")
			local valueLeft = 0
			local valueRight = 0
			local strLeft = {}
			local strRight = {}
			for _,vv in ipairs(string.split(effectStr, "|") or {}) do
				local list = string.split(vv, ";")
				local d = _dataEffect[list[1]]
				if d then
					if d.left then 
						if (isAtk and bAttack) or (not isAtk and bDefence) then
							valueLeft = valueLeft + d.left
							if gmFlag == 1 then
								table.insert(strLeft, list[1])
								table.insert(strLeft, ":")
								table.insert(strLeft, tostring(d.left))
								table.insert(strLeft, " |")
							end
						end
					end
					if d.right then
						if (isAtk and bDefence) or (not isAtk and bAttack) then
							valueRight = valueRight + d.right
							if gmFlag == 1 then
								table.insert(strRight, list[1])
								table.insert(strRight, ":")
								table.insert(strRight, tostring(d.right))
								table.insert(strRight, " |")
							end
						end
					end
				end
			end
			-- Dprint('MailBattleReportAttributeLayer:initView effect2', valueLeft, valueRight)
			local detailLeftStr
			local detailRightStr
			if gmFlag == 1 then
				detailLeftStr = table.concat(strLeft)
				detailRightStr = table.concat(strRight)
			end

			if valueLeft > 0 or valueRight > 0 then
				--向上取整
				valueLeft = math.ceil(valueLeft)
				valueRight = math.ceil(valueRight)
				local _name = v:getProperty("name")
				if _name ~= "" then
					local _isAdd = true
					if _no_troop_combatreport then
						local _trooptype = v:getProperty("trooptype")
						if string.isNilOrEmpty(_trooptype) == false then
							if self.armTypeList == nil then
								self.armTypeList = {}
								local _armIdList = {}
								local _armys = { mailInfo:getProperty("attReport"), mailInfo:getProperty("defReport"), mailInfo:getProperty("atkHelpReport"), mailInfo:getProperty("defHelpReport")}	
								for _,vv in ipairs(_armys) do
									for _,vvv in ipairs(arrayToLuaTable(vv) or {}) do
										if vvv.armId and _armIdList[vvv.armId] == nil then
											_armIdList[vvv.armId] = true
											local arm = CCCommonUtilsForLua:call("getPropByIdGroup","arms",vvv.armId,"arm")
											self.armTypeList[arm] = true
										end
									end
								end
							end	
							
							local _trooptypeList = string.split(_trooptype, ";")
							_isAdd = false
							for _,vvv in ipairs(_trooptypeList or {}) do
								if self.armTypeList[vvv] then
									_isAdd = true
									break
								end
							end
						end
					end
					if _isAdd then
						table.insert(temp_data, {
							name = _name, 
							order = v:getProperty("mail_order"), 
							type = v:getProperty("show"), 
							mark = v:getProperty("buff"), 
							concise_attr = v:getProperty("concise_attr"),
							valueLeft = valueLeft, 
							valueRight = valueRight,
							detailLeftStr = detailLeftStr,
							detailRightStr = detailRightStr,
						})
					end
				end
			end
		end
	end
	-- dump(self.data, 'MailBattleReportAttributeLayer:initView self.data', 10)
	table.sort(temp_data, function(a, b)
		return a.order < b.order
	end)
	return temp_data
end

function MailBattleReportAttributeLayer:refresh()
	local isShowBtn
	-- 折叠
	if self.isFold then
		if self.nodeUnFold then
			self.nodeUnFold:setVisible(false)
		end

		if nil == self.nodeFold then
			self.nodeFold = cc.Node:create()
			self:addChild(self.nodeFold)
			local _showCount = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","data_config","new_combat_report_1111","k1")) or 10
			if #self.data < _showCount then
				_showCount = #self.data
			end			
			local _cellHeight = 0
			local _count = 0
			self.heightFold = self.heightTitle
			for i,v in ipairs(self.data or {}) do
				if v.concise_attr > 0 or true then
					local _cell = MailBattleReportAttributeCell.create(v)
					_cell:setPositionY(-self.heightFold)
					self.nodeFold:addChild(_cell)
					_cellHeight = _cell:getHeight()
					self.heightFold = self.heightFold + _cellHeight
					_count = _count + 1
					if _count >= _showCount then
						break
					end
				end
			end
		
			if #self.data > _showCount then
				self.offsetHeight = math.max((#self.data - _count), 0) * _cellHeight
			end
		else
			self.nodeFold:setVisible(true)
		end
		isShowBtn = nil ~= self.offsetHeight
		self.v_height = self.heightFold
	else
		if self.nodeFold then
			self.nodeFold:setVisible(false)
		end

		if nil == self.nodeUnFold then
			self.nodeUnFold = cc.Node:create()
			self:addChild(self.nodeUnFold)
			self.heightUnfold = self.heightTitle

			-- 展开
			for i,v in ipairs(self.data or {}) do
				local _cell = MailBattleReportAttributeCell.create(v)
				_cell:setPositionY(-self.heightUnfold)
				self.nodeUnFold:addChild(_cell)
				self.heightUnfold = self.heightUnfold + _cell:getHeight()
			end
			
			--addOVLimitNode
			if self.mailInfo:getProperty('ovLimit') then
				local ovLimitNode = cc.Node:create()
				local ovLbl = cc.Label:create()
				ovLbl:setSystemFontSize(20)
				ovLbl:setDimensions(640,0)
				ovLbl:setAnchorPoint(0.5, 1)
				ovLbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
				ovLbl:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
				ovLbl:setColor(cc.c3b(0, 0, 0))
				ovLbl:setString(getLang('6200014'))	--6200014=由于进攻方兵力过于强大，防守部队溃不成军，战斗提前结束了……
				ovLimitNode:addChild(ovLbl)
				self.nodeUnFold:addChild(ovLimitNode)
				ovLimitNode:setPosition(320, -self.heightUnfold-10)
				self.heightUnfold = self.heightUnfold + ovLbl:getContentSize().height + 10
			end
		else
			self.nodeUnFold:setVisible(true)
		end
		isShowBtn = true
		self.v_height = self.heightUnfold
	end
	
	if isShowBtn then
		if nil == self.btnFold then
			self.btnFold = MailBattleReportAttributeBtn.create(function()
				self.isFold = not self.isFold
				self:refresh()
				if self.isFold then
					self.parent:refresh(0)
				else
					self.parent:refresh(self.offsetHeight)
				end
			end)
			self:addChild(self.btnFold)
		end
		self.btnFold:setFoldLabel(self.isFold)
		self.btnFold:setPositionY(-self.v_height)
		self.v_height = self.v_height + self.btnFold:getHeight()
	end
end

function MailBattleReportAttributeLayer:isAttriTypeOK(str, pointType)
	if str == "" or str == "1" then
        return true
	end
	
	local battleType = MailController:call("ParseBattleMailType", pointType)
	for i,v in ipairs(string.split(str, ";") or {}) do
		if atoi(v) == battleType then
			return true
		end
	end
    return false
end

function MailBattleReportAttributeLayer:isRellyShow(isRelly, rellyshow)
	if isRelly and rellyshow == 2 then
		return false
	end

	return true
end

function MailBattleReportAttributeLayer:getHeight(  )
    return self.v_height + 10
end

function MailBattleReportAttributeLayer:resetList(data)
	self.data = data
	if self.nodeUnFold then
		self.nodeUnFold:removeAllChildren()
		self.nodeUnFold = nil
	end
	if self.nodeFold then
		self.nodeFold:removeAllChildren()
		self.nodeFold = nil
	end
	self:refresh()
end

-- ---------------------------------
-- 战斗详情标题
local MailBattleReportDetailTitle = class("MailBattleReportDetailTitle", function() return cc.Layer:create() end )

function MailBattleReportDetailTitle.create( isAtk, title, modeOrder )
    local ret = MailBattleReportDetailTitle.new()
    ret:initView(isAtk, title, modeOrder)
    return ret
end

function MailBattleReportDetailTitle:initView( isAtk, title, modeOrder )
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_BattleDetailTitle.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
    self:addChild(nodeccb)
	
	local _name
	local _frame
	if isAtk then
		_frame = CCLoadSprite:call("getSF", "DEC_biaotihongguang.png")
		_name = getLang("9711594")	--9711594=攻方
		self.m_labelTitle:setColor(cc.c3b(127, 35, 29))
	else
		_frame = CCLoadSprite:call("getSF", "DEC_biaotilanguang.png")
		_name = getLang("9711595")	--9711595=守方
		self.m_labelTitle:setColor(cc.c3b(29, 80, 125))
	end
	if _frame then
		self.m_sprFlag:setSpriteFrame(_frame)
	end

	if title then
		self.m_labelTitle:setString(string.format("%s: %s", _name, title))
	end

	self.m_labelTitle1:setString(getLang("108635"))			--108635=兵种
	self.m_labelTitle2:setString(getLang("169605"))			--169605=等级
	self.m_labelTitle3:setString(getLang("9711603"))		--9711603=总数
	self.m_labelTitle7:setString(getLang("9711604"))		--9711604=所属

	self:refresh(modeOrder)
end

function MailBattleReportDetailTitle:refresh(modeOrder)
	if modeOrder == 0 or modeOrder == 2 then
		self.m_labelTitle4:setString(getLang("105543"))		--105543=消灭
		self.m_labelTitle5:setString(getLang("105545"))		--105545=受伤
		self.m_labelTitle6:setString(getLang("169611"))		--169611=死亡
	else
		self.m_labelTitle4:setString(getLang("9711712"))	--9711712=击杀战力
		self.m_labelTitle5:setString(getLang("9711713"))	--9711713=损失战力
		self.m_labelTitle6:setString(getLang("9711714"))	--9711714=战损比
	end
end

function MailBattleReportDetailTitle:getHeight(  )
    return self.m_nodeRoot:getContentSize().height
end

-- ---------------------------------
-- 规则
local MailBattleReportRuleBtn = class("MailBattleReportRuleBtn", function() return cc.Layer:create() end )

function MailBattleReportRuleBtn.create(parent, data, callback)
    local ret = MailBattleReportRuleBtn.new()
    ret:initView(parent, data, callback)
    return ret
end

function MailBattleReportRuleBtn:initView(parent, data, callback)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_RuleBtn.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
    self:addChild(nodeccb)
	registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
	self.parent = parent
    self.callback = callback

	self.m_labelCount:setString(getLang("671410"))		--671410=数量
	self.m_labelKill:setString(getLang("671411"))		--671411=杀敌
	self.m_labelDamage:setString(getLang("671412"))		--671412=战损

	self.v_modeOrder = data.modeOrder
	self.showSkill = data.showSkill
	--
	if CCCommonUtilsForLua:isFunOpenByKey("old_sever_new_report")  then
		self.m_nodeSkill:setVisible(false)
	else
		self.m_nodeSkill:setVisible(true)
	end
	self:refresh()
end

function MailBattleReportRuleBtn:refresh()
	self.m_sprCount:setVisible(self.v_modeOrder == 0)
	self.m_sprDamage:setVisible(self.v_modeOrder == 1)
	self.m_sprKill:setVisible(self.v_modeOrder == 2)

	if self.m_nodeSkill:isVisible() then
		if self.showSkill then
			self.m_labelSkill:setString(getLang("9711706"))	--9711706=收起技能详情
		else
			self.m_labelSkill:setString(getLang("9711705"))	--9711705=展开技能详情
		end
	end
end

function MailBattleReportRuleBtn:getHeight(  )
    return self.m_nodeRoot:getContentSize().height
end

function MailBattleReportRuleBtn:setSkillHeight(height)
	self.v_skillHeight = height
end

function MailBattleReportRuleBtn:onTouchBegan(x, y)
	return isTouchInsideVis(self.m_nodeOrder, x, y) or isTouchInsideVis(self.m_nodeDamage, x, y) or isTouchInsideVis(self.m_nodeSkill, x, y) or isTouchInsideVis(self.m_nodeKill, x, y)
end

function MailBattleReportRuleBtn:onTouchEnded(x, y)
	if isTouchInsideVis(self.m_nodeOrder, x, y) then
		if self.v_modeOrder ~= 0 then
			self.v_modeOrder = 0
			self:refresh()
			if self.callback then
				self.callback(self.showSkill, self.v_modeOrder)
			end
		end
	elseif isTouchInsideVis(self.m_nodeDamage, x, y) then
		if self.v_modeOrder ~= 1 then
			self.v_modeOrder = 1
			self:refresh()
			if self.callback then
				self.callback(self.showSkill, self.v_modeOrder)
			end
		end
	elseif isTouchInsideVis(self.m_nodeKill, x, y) then
		if self.v_modeOrder ~= 2 then
			self.v_modeOrder = 2
			self:refresh()
			if self.callback then
				self.callback(self.showSkill, self.v_modeOrder)
			end
		end
	elseif isTouchInsideVis(self.m_nodeSkill, x, y) then
		self.showSkill = not self.showSkill
		self:refresh()
		if self.callback then
			self.callback(self.showSkill, self.v_modeOrder)
			self.parent:refresh(self.v_skillHeight)
		end
	end
end

-- ---------------------------------
-- 战斗详情单元格
local MailBattleReportDetailCell = class("MailBattleReportDetailCell", function() return cc.Layer:create() end )

function MailBattleReportDetailCell.create( index, data, isHasStarArmy, modeOrder )
    local ret = MailBattleReportDetailCell.new()
    ret:initView(index, data, isHasStarArmy, modeOrder)
    return ret
end

function MailBattleReportDetailCell:initView( index, data, isHasStarArmy, modeOrder )
	if data == nil then
		return
	end

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_BattleDetailCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
    self:addChild(nodeccb)
	self.m_bg:setVisible(index % 2 == 0)
	self.isHasStarArmy = isHasStarArmy
	self:refresh(modeOrder, data)
end

function MailBattleReportDetailCell:refresh(modeOrder, data)
	local armId = data.armId
	self["m_node1"]:removeAllChildren()
	-- 军械兵
	local armRemould = CCCommonUtilsForLua:call("getPropByIdGroup","arms",armId,"arms_remould")
	if armRemould == "1" then
		local markIcon = CCCommonUtilsForLua:call("getPropByIdGroup","arms",armId,"mark_icon")
		if markIcon == "mark_icon_1" then
			markIcon = "Icon_junxiebing_gong"
		elseif markIcon == "mark_icon_2" then
			markIcon = "Icon_junxiebing_shou"
		end
		local armPic = string.format("%s.png", markIcon)
		local armIcon = CCLoadSprite:createSprite(armPic)
		CCCommonUtilsForLua:call('setSpriteMaxSize', armIcon, 22)
		armIcon:setPositionX(-25)
		self["m_node1"]:addChild(armIcon)
	end

	-- 兵种
	local armType = CCCommonUtilsForLua:call("getPropByIdGroup","arms",armId,"arm")
	local armPic = string.format("Icon_army_type%s.png", armType)
	local armIcon = CCLoadSprite:createSprite(armPic)
	CCCommonUtilsForLua:call('setSpriteMaxSize', armIcon, 35)
	self["m_node1"]:addChild(armIcon)

	-- 等级
	local armLv = CCCommonUtilsForLua:call("getPropByIdGroup","arms",armId,"level")
	local armLvPic = string.format("Roman_%s.png", armLv)
	local armLvIcon = CCLoadSprite:createSprite(armLvPic)
	self["m_node2"]:removeAllChildren()
	CCCommonUtilsForLua:call('setSpriteMaxSize', armLvIcon, 40)
	if self.isHasStarArmy then
		armLvIcon:setPositionX(-18)
	end
	self["m_node2"]:addChild(armLvIcon)
	
	-- 荣耀

	if   tonumber(armLv)  < 13 then 
        local star = atoi(data.star)
		if star > 0 then
			local armStarIcon = CCLoadSprite:createSprite("soldier_star_lv.png")
			CCCommonUtilsForLua:call('setSpriteMaxSize', armStarIcon, 40)
			armStarIcon:setPositionX(18)
			self["m_node2"]:addChild(armStarIcon)

			local labelBm = CCLabelIFBMFont:call("create3", data.star, "pve_fnt_boss.fnt")
			labelBm:call("setFontSize", 8)
			local labelNode = tolua.cast(labelBm, "cc.Node")
			labelNode:setPosition(cc.p(18, -3))
			self["m_node2"]:addChild(labelNode)
		end
	end 
	

	local live = atoi(data.num)
	local hurt = atoi(data.hurt)
	local dead = atoi(data.dead)
	local kill = atoi(data.kill)
	-- 总数
	self.m_labelTitle3:setString(CC_ITOA_K(live + hurt + dead))
	if modeOrder == 0 or modeOrder == 2 then
		-- 消灭
		self.m_labelTitle4:setString(CC_ITOA_K(kill))
		-- 受伤
		self.m_labelTitle5:setString(CC_ITOA_K(hurt))
		-- 死亡
		self.m_labelTitle6:setString(CC_ITOA_K(dead))
	elseif modeOrder == 1 then
		-- 击杀战力
		local _killPower = atoi(data.killPower)
		self.m_labelTitle4:setString(CC_ITOA_K(_killPower))
		-- 损失战力
		local _lostPower = atoi(data.lostPower)
		self.m_labelTitle5:setString(CC_ITOA_K(_lostPower))
		-- 战损比
		if _lostPower <= 0 then
			self.m_labelTitle6:setString("0.0%")
		else
			self.m_labelTitle6:setString(string.format("%.1f%%", _killPower * 100 / _lostPower))
		end
	end
	-- 所属
	self.m_labelTitle7:setString(data.playerName or "")
end

function MailBattleReportDetailCell:getHeight(  )
	if self.m_nodeRoot then
		return self.m_nodeRoot:getContentSize().height
	end

	return 0
end

-- ---------------------------------
-- 部队技能单元格
local MailBattleReportSkillCell = class("MailBattleReportSkillCell", function() return cc.Layer:create() end )

function MailBattleReportSkillCell.create( data )
    local ret = MailBattleReportSkillCell.new()
    ret:initView(data)
    return ret
end

function MailBattleReportSkillCell:initView( data )
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_BattleSkillCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
	self:addChild(nodeccb)
	self:refresh(data)
end

function MailBattleReportSkillCell:refresh(data)
	if data.effectType and data.skillId then
		local _iconName = CCCommonUtilsForLua:call("getPropById",data.skillId,"icon")
		local _iconFrame = CCLoadSprite:call("getSF", string.format("%s.png", _iconName))
		if _iconFrame then
			self.m_iconSkill:setSpriteFrame(_iconFrame)
			CCCommonUtilsForLua:call('setSpriteMaxSize', self.m_iconSkill, 36)
		end
		
		local _nameId = CCCommonUtilsForLua:call("getPropByIdGroup","magic_activation",data.skillId,"name")
		if data.effectType == "5201" then
			self.m_labelDesc:setString(getLang("9711708", getLang(_nameId), data.reliveNum, data.killNum))	--9711708=通过魔法{0}召唤了{1}个死士，额外击杀了{2}个士兵
		elseif data.effectType == "100825" then
			self.m_labelDesc:setString(getLang("9711707", getLang(_nameId), data.reliveNum))	--9711707=通过魔法{0}复活了{1}个阵亡士兵
		elseif data.effectType == "100826" then
			self.m_labelDesc:setString(getLang("9711710", getLang(_nameId), data.killNum))	--9711710=通过魔法{0}击杀了{1}个士兵
		elseif data.effectType == "100827" then
			self.m_labelDesc:setString(getLang("9711709", getLang(_nameId), data.killNum))	--9711709=通过魔法{0}反弹击杀{1}个士兵
		elseif data.effectType == "3408" then	--斩草
			self.m_labelDesc:setString(getLang("9711711", data.killNum))	--9711711=通过敌方噬魂英雄的斩草技能，死亡了{0}个士兵
		elseif data.effectType == "heal" then	--战地医疗
			self.m_labelDesc:setString(getLang("9711829", data.heal))
		end

		local _descHeight = self.m_labelDesc:getContentSize().height
		if _descHeight > 40 then
			local newSize = cc.size(self.m_bgText:getContentSize().width, _descHeight + 2)
			self.m_bgText:setPreferredSize(newSize)
		end
	end	
end

function MailBattleReportSkillCell:getHeight(  )
	local _height = self.m_nodeRoot:getContentSize().height
	local _descHeight = self.m_labelDesc:getContentSize().height
	if _descHeight > _height then
		return _descHeight + 10
	end
    return _height
end

-- ---------------------------------
-- 战斗详情
local MailBattleReportDetailLayer = class("MailBattleReportDetailLayer", function() return cc.Layer:create() end )

function MailBattleReportDetailLayer.create(parent,  data, isAtk, names, mailInfo, attUser, defUser )
    local ret = MailBattleReportDetailLayer.new()
    ret:initView(parent, data, isAtk, names, mailInfo, attUser, defUser)
    return ret
end

function MailBattleReportDetailLayer:initView(parent, data, isAtk, names, mailInfo, attUser, defUser )
	self.parent = parent
	self.names = names
    local _title = MailBattleReportTitleLayer.create("114114")    --114114=战斗详情
    self:addChild(_title)
    self.initHeight = _title:getHeight()

	self.showSkill = data.showSkill == "1"
	self.modeOrder = 0
	self.nodeRule = MailBattleReportRuleBtn.create(parent, {showSkill = _showSkill, modeOrder = self.modeOrder}, function (showSkill, modeOrder)
		self.showSkill = showSkill
		self.modeOrder = modeOrder
		self:refresh()
	end)
	self.nodeRule:setPositionY(-self.initHeight)
    self:addChild(self.nodeRule)
	self.initHeight = self.initHeight + self.nodeRule:getHeight()
	
	local mailReport, mailHelpReport, mailUser
	if isAtk then
		self.mailAtk = {true, false}
		mailUser = {attUser, defUser}
		mailReport = {mailInfo:getProperty("attReport"), mailInfo:getProperty("defReport")}
		mailHelpReport = {mailInfo:getProperty("atkHelpReport"), mailInfo:getProperty("defHelpReport")}
	else
		self.mailAtk = {false, true}
		mailUser = {defUser, attUser}
		mailReport = {mailInfo:getProperty("defReport"), mailInfo:getProperty("attReport")}
		mailHelpReport = {mailInfo:getProperty("defHelpReport"), mailInfo:getProperty("atkHelpReport")}
	end

	local mailBattleDetailLimit = CCCommonUtilsForLua:isFunOpenByKey("mail_battle_detail_limit")
	local limitLevel = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config", "mail_battle_detail_limit", "k1"))
	local limitPercent = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config", "mail_battle_detail_limit", "k2"))
	local armyLimitOpen = cc.UserDefault:getInstance():getBoolForKey("mail_battle_detail_limit", false)
	
	self.isFold = {true, true}
	self.isHasStarArmy = {false, false}
	self.data = {}
	for i = 1, 2 do
		local _data = {}
		if mailReport[i] then
			local armyInfo = arrayToLuaTable(mailReport[i]) or {}
			local totalCount = 0
			for _, army in ipairs(armyInfo or {}) do
				army.totalCount = atoi(army.num) + atoi(army.hurt) + atoi(army.dead)
				totalCount = totalCount + army.totalCount
			end

			for _,v in ipairs(armyInfo) do
				if not mailBattleDetailLimit or not armyLimitOpen then
					local _name = mailUser[i].name
					if string.isNilOrEmpty(_name) then
						_name = names[i]
					end
					v.playerName = _name
					table.insert(_data, v)
				else
					local level = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", v.armId, "level"))
					if totalCount > 0 and (level > limitLevel or v.totalCount/totalCount > limitPercent) then
						local _name = mailUser[i].name
						if string.isNilOrEmpty(_name) then
							_name = names[i]
						end
						v.playerName = _name
						table.insert(_data, v)
					end
				end
			end
		end
		
		if mailHelpReport[i] then
			for _,v in ipairs(arrayToLuaTable(mailHelpReport[i]) or {}) do
				local _name = v.name
				-- 援护所
				if v.allianceLord == "1" then
					_name = getLang("624832")
				end
				local totalCount = 0
				for _, army in ipairs(v.armyInfo or {}) do
					army.totalCount = atoi(army.num) + atoi(army.hurt) + atoi(army.dead)
					totalCount = totalCount + army.totalCount
				end

				for _,vv in ipairs(v.armyInfo or {}) do
					if not mailBattleDetailLimit or not armyLimitOpen then
						vv.playerName = _name
						table.insert(_data, vv)
					else
						local level = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", vv.armId, "level"))
						if totalCount > 0 and (level > limitLevel or vv.totalCount/totalCount > limitPercent) then
							vv.playerName = _name
							table.insert(_data, vv)
						end
					end
				end
			end
		end

		for _,v in ipairs(_data) do
			if atoi(v.star) > 0 then
				self.isHasStarArmy[i] = true
				break
			end
		end

		table.insert(self.data, _data)
	end
	self.table = {}
	self:refresh()
end

function MailBattleReportDetailLayer:refresh()
	local skillHeight = 0
	local configShowCount = 10
	self.v_height = self.initHeight
	
	for i,v in ipairs(self.data or {}) do
		table.stable_sort(v, function(a, b)
			if self.modeOrder == 1 then --按战损排序
				local _aLosePower = atoi(a.lostPower)
				local _aRate = 0
				if _aLosePower > 0 then
					local _aKillPower = atoi(a.killPower)
					_aRate = _aKillPower / _aLosePower
				end

				local _bLosePower = atoi(b.lostPower)
				local _bRate = 0
				if _bLosePower > 0 then
					local _bKillPower = atoi(b.killPower)
					_bRate = _bKillPower / _bLosePower
				end

				if _aRate ~= _bRate then
					return _aRate > _bRate
				end
			elseif self.modeOrder == 2 then	--按杀敌排序
				return atoi(a.kill) > atoi(b.kill)
			end

			local _aTotal = atoi(a.num) + atoi(a.hurt) + atoi(a.dead)
			local _bTotal = atoi(b.num) + atoi(b.hurt) + atoi(b.dead)

			return _aTotal > _bTotal
		end)

		self.table[i] = self.table[i] or {}
		if nil == self.table[i].title then
			self.table[i].title = MailBattleReportDetailTitle.create(self.mailAtk[i], self.names[i], self.modeOrder)
			self:addChild(self.table[i].title)
		else
			self.table[i].title:refresh(self.modeOrder)
		end
		self.table[i].title:setPositionY(-self.v_height)
		self.v_height = self.v_height + self.table[i].title:getHeight()

		local cellCount = #v
		local showCount = cellCount
		local isShowBtn = false
		if self.isFold[i] then
			showCount = math.min(configShowCount, cellCount)
			isShowBtn = showCount < cellCount
		else
			isShowBtn = true
		end

		local cellHeight = 0
		self.table[i].cells = self.table[i].cells or {}
		for ii = 1, cellCount do
			if ii <= showCount then
				if self.table[i].cells[ii] then
					local cell = self.table[i].cells[ii][1]
					cell:setVisible(true)
					cell:setPositionY(-self.v_height)
					cell:refresh(self.modeOrder, v[ii])
					cellHeight = cell:getHeight()
					self.v_height = self.v_height + cellHeight
				else
					self.table[i].cells[ii] = {}
					local cell = MailBattleReportDetailCell.create(ii, v[ii], self.isHasStarArmy[i], self.modeOrder)
					cell:setPositionY(-self.v_height)
					self:addChild(cell)
					cellHeight = cell:getHeight()
					self.v_height = self.v_height + cellHeight
					table.insert(self.table[i].cells[ii], cell)
				end

				if self.showSkill then
					local effect = clone(v[ii].effectReport or {})
					--战地医疗
					if atoi(v[ii].heal) > 0 then
						table.insert(effect, 1, 
										{
											effectType = "heal", 
											skillId = "", 
											heal = atoi(v[ii].heal)
										}
									)
					end
					if #effect > 0 then
						for iii,vvv in ipairs(effect or {}) do
							local skillcell = self.table[i].cells[ii][iii + 1]
							if nil == skillcell then
								skillcell = MailBattleReportSkillCell.create(vvv)
								self:addChild(skillcell)
								table.insert(self.table[i].cells[ii], skillcell)
							else
								skillcell:refresh(vvv)
								skillcell:setVisible(true)
							end
							skillcell:setPositionY(-self.v_height)
							skillHeight = skillHeight + skillcell:getHeight()
							self.v_height = self.v_height + skillcell:getHeight()
						end
					else
						if #self.table[i].cells[ii] >= 2 then
							for iii = 2, #self.table[i].cells[ii] do
								local cell = self.table[i].cells[ii][iii]
								cell:setVisible(false)
							end
						end
					end
				else
					if #self.table[i].cells[ii] >= 2 then
						for iii = 2, #self.table[i].cells[ii] do
							local cell = self.table[i].cells[ii][iii]
							cell:setVisible(false)
						end
					end
				end
			else
				for _,vv in ipairs(self.table[i].cells[ii] or {}) do
					vv:setVisible(false)
				end
			end
		end

		if self.isFold[i] and isShowBtn then
			self.table[i].offsetHeight = math.max(0, cellCount - showCount) * cellHeight
		end

		if isShowBtn then
			if nil == self.table[i].btn then
				self.table[i].btn = MailBattleReportAttributeBtn.create(function()
					self.isFold[i] = not self.isFold[i]
					self:refresh()
					if self.isFold[i] then
						self.parent:refresh(0)
					else
						self.parent:refresh(self.table[i].offsetHeight)
					end
				end)
				self:addChild(self.table[i].btn)
			end
			self.table[i].btn:setFoldLabel(self.isFold[i])
			self.table[i].btn:setPositionY(-self.v_height)
			self.v_height = self.v_height + self.table[i].btn:getHeight()
		end

		self.v_height = self.v_height + 5
	end

	self.nodeRule:setSkillHeight(skillHeight)
end

function MailBattleReportDetailLayer:getHeight(  )
    return self.v_height + 10
end

-- ---------------------------------------------------
function MailBattleReportNode.create(mailInfo, dict)
	local node = MailBattleReportNode.new()
	node:initNode(mailInfo, dict)
	return node
end

function MailBattleReportNode:initNode(mailInfo, dict)
    local _data = dictToLuaTable(dict)
    -- dump(_data, "MailBattleReportNode:initNode", 10)

	if mailInfo == nil or _data == nil then
		Dprint('MailBattleReportNode:initNode [mailInfo is nil]')
		return
	end
	CCLoadSprite:call("loadDynamicResourceByName", "magic_face")
	MailManager:setMailInfo(mailInfo)

	local _attUser = dictToLuaTable(mailInfo:getProperty("attUser"))
	local _attReport = arrayToLuaTable(mailInfo:getProperty("attReport"))
	local _defUser = dictToLuaTable(mailInfo:getProperty("defUser"))
	local _defReport = arrayToLuaTable(mailInfo:getProperty("defReport"))

    -- dump(_attUser, "MailBattleReportNode:initNode mailInfo attUser", 10)
    -- dump(_attReport, "MailBattleReportNode:initNode mailInfo attReport", 10)
    -- dump(_defUser, "MailBattleReportNode:initNode mailInfo defUser", 10)
    -- dump(_defReport, "MailBattleReportNode:initNode mailInfo defReport", 10)

    local _ownerUid
    if mailInfo:getProperty("checkMail") then
        _ownerUid = mailInfo:getProperty("shareUid")
    else
        _ownerUid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    end
	local _isAtk = atoi(_data.isatkHelp) > 0 or _attUser.uid == _ownerUid
	self.initHeight = _data.listHeight	
    self.v_height = self.initHeight
	--影子战斗
	local isShadow = mailInfo:getProperty("isShadow")
	if not string.isNilOrEmpty(isShadow) then
		local lbl = cc.Label:create()
		lbl:setSystemFontSize(20)
		lbl:setColor(cc.c3b(0,0,0))
		lbl:setString('shadow Fight'..isShadow)
		lbl:setAnchorPoint(cc.p(0, 1))
		lbl:setPositionY(-self.v_height)
		lbl:setPositionX(10)
		self:addChild(lbl)
		self.v_height = self.v_height + lbl:getContentSize().height
	end
    -- 概述
    self.layerSummary = MailBattleReportSummaryLayer.create(_data, _isAtk, mailInfo, _attUser, _defUser)
	self.layerSummary:setPositionY(-self.v_height)
	self.layerSummary:setTag(LAYER_TAG.SUMMARY)
	self:addChild(self.layerSummary)
    self.v_height = self.v_height + self.layerSummary:getHeight()
	local _names = self.layerSummary:getNames()

	-- 英雄&龙&阵法&魔法
	--
	if not CCCommonUtilsForLua:isFunOpenByKey("old_sever_new_report") then
		self.layerExtra = MailBattleReportExtraLayer.create(_data, _isAtk, mailInfo, _attReport, _defReport)
		self.layerExtra:setPositionY(-self.v_height)
		self.layerExtra:setTag(LAYER_TAG.EXTRA)
		self:addChild(self.layerExtra)
		self.v_height = self.v_height + self.layerExtra:getHeight()
	end

    -- 部队属性
    self.layerAttribute = MailBattleReportAttributeLayer.create(self, _data, _isAtk, mailInfo)
	self.layerAttribute:setPositionY(-self.v_height)
	self.layerAttribute:setTag(LAYER_TAG.ATTRBUTE)
    self:addChild(self.layerAttribute)
    self.v_height = self.v_height + self.layerAttribute:getHeight()

	-- 战斗详情
	self.layerDetail = MailBattleReportDetailLayer.create(self, _data, _isAtk, _names, mailInfo, _attUser, _defUser)
	self.layerDetail:setPositionY(-self.v_height)
	self.layerDetail:setTag(LAYER_TAG.DETAIL)
	self:addChild(self.layerDetail)
	self.v_height = self.v_height + self.layerDetail:getHeight()
end

function MailBattleReportNode:refresh(offset)
    self.v_height = self.initHeight
	if self.layerSummary then
		self.layerSummary:setPositionY(-self.v_height)
		self.v_height = self.v_height + self.layerSummary:getHeight()
	end

	if self.layerExtra then
		self.layerExtra:setPositionY(-self.v_height)
		self.v_height = self.v_height + self.layerExtra:getHeight()
	end

	if self.layerAttribute then
		self.layerAttribute:setPositionY(-self.v_height)
		self.v_height = self.v_height + self.layerAttribute:getHeight()
	end

	if self.layerDetail then
		self.layerDetail:setPositionY(-self.v_height)
		self.v_height = self.v_height + self.layerDetail:getHeight()
	end

	local _dict = CCDictionary:create()
	_dict:setObject(CCString:create(tostring(offset)), "offset")
	_dict:setObject(CCString:create(tostring(self.v_height)), "height")
    CCSafeNotificationCenter:postNotification("BattleReportMailPopUpView::onChangeState", _dict)
end

function MailBattleReportNode:getHeight(  )
    return self.v_height
end

--设置属性信息显示与否
function MailBattleReportNode:setAttributeNodeVisible(visible)
	local attrbuteNode = self:getChildByTag(LAYER_TAG.ATTRBUTE)
	local detailNode = self:getChildByTag(LAYER_TAG.DETAIL)
	local isVisible = attrbuteNode:isVisible()
	if isVisible == visible or not attrbuteNode or not detailNode then
		return
	end
	local offsetY = attrbuteNode:getPositionY()
	attrbuteNode:setVisible(visible)
	if visible then
		offsetY = offsetY - attrbuteNode:getHeight()
		detailNode:setPositionY(offsetY)
	else
		detailNode:setPositionY(offsetY)
	end
end

return {
	MailBattleReportNode = MailBattleReportNode,
	MailBattleReportSummaryLayer = MailBattleReportSummaryLayer,
	MailBattleReportAttributeLayer = MailBattleReportAttributeLayer,
}
