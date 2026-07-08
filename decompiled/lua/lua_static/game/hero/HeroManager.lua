HeroManager = HeroManager or {}

NewHeroSkillInfoXmlBase = class("NewHeroSkillInfoXmlBase")
-- 英雄专有技能
NewHeroBaseSkillInfo = class("NewHeroBaseSkillInfo", NewHeroSkillInfoXmlBase)
-- 英雄主动技能
NewHeroActiveSkillInfo = class("NewHeroActiveSkillInfo", NewHeroSkillInfoXmlBase)
NewHeroInfo = class("NewHeroInfo")

local HeroBreachCmd = class("HeroBreachCmd", LuaCommandBase)
local HeroUpStarCmd = class("HeroUpStarCmd",  LuaCommandBase)
local HeroSkillUpLevel = class("HeroSkillUpLevel", LuaCommandBase)

--下一次技能激活状态开关
local NEXT_SKILL_SWITCH = false
local NEXT_SKILL_TYPE = 19

-- Hero状态
HeroState = 
{
    Free = 1, -- 空闲
	Garrison = 2, -- 驻守
	March = 3, -- 出征
    Captured = 4, -- 被俘虏
    Dead = 5, -- 死亡
    Office = 6, -- 任职
}

-- HeroUseItemType
HeroUseItemType = 
{
	HeroExp = 1, -- 经验道具
	HeroChip = 2, -- 碎片道具
}

-- Hero天赋类型
HeroTalentType = 
{
	Battle = 1, -- 战斗类
	Develop = 2, -- 发展类
	Auxiliary = 3, -- 辅助类
}

-- Hero侮辱类型
HeroInsultType =
{
	Lash = 1, -- 鞭打
	Enslave = 2, -- 奴役
	Abuse = 3, -- 辱骂
	ForcedConfession = 4, -- 逼供
}

-- 觉醒等级
HeroAwakeLevel = {
    LV_NONE = -1,
    LV_0 = 0,
    LV_1 = 1,
    LV_2 = 2,
}

-- Hero技能表 SkillInfo
-- SkillInfo["600000"] = Hero主动技能 <key,value>表
--------------技能ID

-- Hero主动技能 v
-- v.endTime = 技能冷却结束时间戳
-- v.state = 技能状态 0未使用 1激活中
-- v.actTime = 激活时间
-- v.ownerId = 英雄ID

-- Hero表 HeroInfo
-- HeroInfo["600000"] = Hero数据 <key,value>表
-------------英雄ID

-- Hero数据 v
-- v.obtain = 是否拥有
-- v.exp = 经验
-- v.level = 等级
-- v.quality = 品质
-- v.talentPoint = 天赋点
-- v.state = 状态 (if v.state == HeroState.Free then.....)
-- v.capturerUid = 掠夺者uid
-- v.reviveTime = 复活时间
-- v.killTime = 被处决时间
-- v.buildUuid = 驻守建筑Uuid
-- v.efffect = Hero属性表

-- Hero属性表 v
-- v[0] = Hero属性 <i,value>表 需要遍历

-- Hero属性 v
-- v.effectId = 作用号
-- v.effectNum = 作用值
-- v.startTime = 作用开始时间
-- v.endTime = 作用结束时间

-- Hero天赋表 TalentInfo
-- TalentInfo["600000"] = Hero天赋数据表 <key,value>表
---------------英雄ID

-- Hero天赋数据表 v
-- v["600000"] = Hero天赋等级 <key,value>表
------天赋ID

-- Hero俘虏数据表 PrisonerInfo
-- v["600000"] = Hero俘虏数据 <key, value>表 key为ownerUid和generalId拼接

-- Hero俘虏数据 v
-- v.ownerUid = 英雄拥有者uid
-- v.generalId = 英雄ID
-- v.robTime = 俘虏时间
-- v.killTime = 处决时间
-- v.insultTime = 侮辱CD时间
-- v.ownerAlliance = 英雄拥有者联盟简称
-- v.ownerName = 英雄拥有者名

-- 侮辱CD时间 v
-- v[HeroInsultType.Lash] = 鞭打CD时间
-- v[HeroInsultType.Enslave] = 奴役CD时间
-- v[HeroInsultType.Abuse] = 辱骂CD时间
-- v[HeroInsultType.ForcedConfession] = 逼供CD时间



function NewHeroSkillInfoXmlBase:ctor( id )
	-- body
	self.id = id
	-- statusId
	if self:getType() == NEXT_SKILL_TYPE then
		self.statusId = self:getStatusId()
	end
end

function NewHeroSkillInfoXmlBase:getName(  )
	return getLang(CCCommonUtilsForLua:call("getPropById", self.id, "name"))
end

function NewHeroSkillInfoXmlBase:getDescription(  )
	return getLang(CCCommonUtilsForLua:call("getPropById", self.id, "description"))
end

function NewHeroSkillInfoXmlBase:getType(  )
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "type"))
end

function NewHeroSkillInfoXmlBase:getStatusId( )
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "para1"))
end

function NewHeroSkillInfoXmlBase:getMaxLevel(  )
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "max_lv"))
end

function NewHeroSkillInfoXmlBase:getIconStr(  )
	return CCCommonUtilsForLua:call("getPropById", self.id, "icon") .. ".png"
end

function NewHeroSkillInfoXmlBase:getHeroId(  )
	return CCCommonUtilsForLua:call("getPropById", self.id, "general")
end

function NewHeroSkillInfoXmlBase:getFrame(  )
	return CCCommonUtilsForLua:call("getPropById", self.id, "frame")
end
function NewHeroSkillInfoXmlBase:getHeroInfo(  )
	return HeroManager.getHeroInfoById(self:getHeroId())
end


function NewHeroBaseSkillInfo:ctor( skillId )
	NewHeroSkillInfoXmlBase.ctor(self, skillId)
end

function NewHeroBaseSkillInfo:getLevel(  )
	local info = HeroManager.getHeroInfoById(self:getHeroId())
	if nil == info then
		return 1
	end
	return info:getBaseSkillLevel(self.id)
end

function NewHeroBaseSkillInfo:isObtain(  )
	-- 跟英雄的星级有关
	local heroInfo = HeroManager.getHeroInfoById(self:getHeroId())
	if nil == heroInfo then
		return false
	end
	local star = self:getObtainStarOfHero()
	local nowStar = heroInfo:getCurStar()
	return nowStar >= star
end

function NewHeroBaseSkillInfo:getObtainStarOfHero(  )
	local heroInfo = HeroManager.getHeroInfoById(self:getHeroId())
	if nil == heroInfo then
		return 10000
	end
	local maxStar = heroInfo:getMaxStar()
	for i=1,maxStar do
		local t = heroInfo:getBaseSkillIdsByStar(i)
		for j=1,#t do
			if t[j] == self.id then
				return i
			end
		end
	end
	return 10000
end

function NewHeroBaseSkillInfo:getPreDescription(  )
	return getLang(CCCommonUtilsForLua:call("getPropById", self.id, "description1"))
end

function NewHeroBaseSkillInfo:getBaseValue(  )
	local base = CCCommonUtilsForLua:call("getPropById", self.id, "base") or 0
	local baseArray = string.split(base, ';')
	if baseArray and #baseArray>1 then
		base = baseArray[1]
	end
	return math.tonumber(base)
end

function NewHeroBaseSkillInfo:getAddPerLevel(  )
	local add = string.split(CCCommonUtilsForLua:call("getPropById", self.id, "add"),";")
	return math.tonumber(add[1])
end

function NewHeroBaseSkillInfo:getNowValue(  )
	-- body
	local level = self:getLevel()
	return self:getValueByLevel(level)
end

function NewHeroBaseSkillInfo:getValueByLevel( lv )
	if lv == 0 then
		return 0
	end
	return self:getBaseValue() + (lv - 1) * self:getAddPerLevel()
end

function NewHeroSkillInfoXmlBase:getAddDescriptionByLevel( level )
	return self:getSign() .. tostring(self:getValueByLevel(level)) .. self:getTail()
end

function NewHeroBaseSkillInfo:getTail(  )
	local sign = CCCommonUtilsForLua:call("getPropById", self.id, "type_value")
	if sign == "0" then
		return "%"
	end
	return ""
end

function NewHeroBaseSkillInfo:getSign(  )
	local sign = CCCommonUtilsForLua:call("getPropById", self.id, "sign")
	if sign == "1" then
		return "+"
	end
	return "-"
end

-- 升到level的下一等级所需要的道具id和数量
function NewHeroBaseSkillInfo:getUpCostIdAndNumByLevel( level )
	-- body
	if level <= 0 or level >= self:getMaxLevel() then
		return {}, {}
	end

	local item = CCCommonUtilsForLua:call("getPropById", self.id, "item")
	local num = CCCommonUtilsForLua:call("getPropById", self.id, "num")
	if item == "" or num == "" then
		return {}, {}
	end
	local itemTbl = string.splitNSep(item,";|")
    local numTbl = string.splitNSep(num, ";|")    
	if #numTbl ~= #itemTbl then
		return {}, {}
	end
    if #itemTbl < level then
        return {}, {}
    end
	return itemTbl[level], numTbl[level]
end


function NewHeroActiveSkillInfo:ctor( id )
	-- body
	NewHeroSkillInfoXmlBase.ctor(self, id)
end

function NewHeroActiveSkillInfo:getDesStr(  )
	local ret = ""
	
	local description1 = CCCommonUtilsForLua:call("getPropById", self.id, "description1")
	local value = self:getValueWhenActive()
	value = tostring(value)
	if value ~= "" then
		value = value .. self:getTail()
	end
	-- 查找文本中是否有替换符
	if string.find(getLang(description1), '{0}') then
		ret = getLang(description1, value)
	else
		if self.id=='54095' or self.id=='54096' or self.id=='54097' then
			ret = ret .. getLang(description1)
		else
			ret = ret .. getLang(description1) .. value
		end
	end

	-- 5502544    ,持续{0}小时
	local lastTime = CCCommonUtilsForLua:call("getPropById", self.id, "description1_duration")
	if lastTime ~= "" then
		lastTime = math.tonumber(lastTime)
		lastTime = tostring(lastTime)
		ret = ret  .. getLang("5502544", lastTime)
	end

	-- 5502545    ,冷却时间{0}小时
	local cd_time = self:getCDTimeWhenActive()
	-- debug
	if cd_time > 0 then
		cd_time = cd_time / (60 * 60)
		local roundcdtime = math.floor(cd_time)
		if roundcdtime - cd_time == 0 then
			cd_time = tostring(cd_time)
		else
			cd_time = string.format("%.1f", cd_time)
		end
		ret = ret .. getLang("5502545", cd_time)
	end

	return ret
end

function NewHeroActiveSkillInfo:getTail(  )
	-- body
	local tail = CCCommonUtilsForLua:call("getPropById", self.id, "type_value")
	if tail == "0" then
		return "%"
	end
	return ""
end

-- 激活时的作用值 这个值跟是否真正激活没有关系 是一个静态值
function NewHeroActiveSkillInfo:getValueWhenActive(  )
	-- body
	local base = CCCommonUtilsForLua:call("getPropById", self.id, "base")
	if base ~= "" then
		base = string.split(base, ";")
		if #base > 0 then
			base = base[1]
		else
			base = ""
		end
	else
		return ""
	end
	base = math.tonumber(base)
	-- 增加作用号的作用
	local effId = math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "base_effect"))
	if effId == 0 then
		return base
	end

	local heroId = self:getHeroId()
	local heroInfo = self:getHeroInfo()
	if nil == heroInfo then
		return base
	end

	base = base + heroInfo:getStaticEffValueOnEquipAndSuit(effId) 
	return base
end

-- 激活后的cd时间 这个值跟是否真正激活没有关系 是一个静态值
function NewHeroActiveSkillInfo:getCDTimeWhenActive(  )
	-- body
	local cd_time = math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "cd_time"))
	cd_time = cd_time * 60
	-- 增加作用号的作用
	local effId = math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "cdtime_effect"))
	if effId == 0 then
		return cd_time
	end

	local heroId = self:getHeroId()
	local heroInfo = self:getHeroInfo()
	if nil == heroInfo then
		return cd_time
	end

	local value = heroInfo:getStaticEffValueOnEquipAndSuit(effId)
	cd_time = cd_time * (1 - value / 100)
	cd_time = math.max(cd_time, 0)
	cd_time = math.floor(cd_time)
	return cd_time
end

function NewHeroActiveSkillInfo:isObtain(  )
	local skillTable = HeroManager.getHeroSkillInfo()
	if skillTable and skillTable[self.id] then
		local heroTalentInfo = HeroManager.getHeroTalentInfo(skillTable[self.id].ownerId)
		local skillInfoReplace = CCCommonUtilsForLua:getPropByIdGroup("general_skill", self.id, "replace")
		if heroTalentInfo and skillInfoReplace ~= "" then
			if heroTalentInfo[self.id] == nil then
				return false
			end
			local tbl = string.split(skillInfoReplace, ";")
			for _,replaceId in ipairs(tbl) do
				--高级技能存在且已经学会
				if heroTalentInfo[replaceId] ~= nil then
					return false
				end
			end
		end		
		return true
	end
	return false
end

function NewHeroActiveSkillInfo:isActive(  )
	-- body
	--计时
	if NEXT_SKILL_SWITCH and self.statusId then
		local nowTime = GlobalData:call("getWorldTime")
		local endTime = GlobalData:call("getEndTimeByStatus", self.statusId)

		return endTime > nowTime
	end

	local now = getTimeStamp()
	local actEndTime = self:getActEndtime()
	return actEndTime > now
end

function NewHeroActiveSkillInfo:getActEndtime(  )
	-- body
	local skillTable = HeroManager.getHeroSkillInfo()
	if skillTable and skillTable[self.id] then
		return math.tonumber(skillTable[self.id].actTime)
	end
	return 0
end

function NewHeroActiveSkillInfo:isInCD(  )
	-- body
	local now = getTimeStamp()
	local endTime = self:getCDEndTime()
	return endTime > now
end

function NewHeroActiveSkillInfo:getCDEndTime(  )
	-- body
	local skillTable = HeroManager.getHeroSkillInfo()
	if skillTable and skillTable[self.id] then
		return math.tonumber(skillTable[self.id].endTime)
	end
	return 0
end

function NewHeroActiveSkillInfo:isCancel()
	-- 是否能取消
	local skillTable = HeroManager.allSkillIds
	if table.isNilOrEmpty(skillTable) then
		HeroManager.getAllActiveSkillIds()
	end
	if skillTable and skillTable[self.id] then
		return skillTable[self.id].cancel_skill=='1'
	end
	return false
end

function NewHeroInfo:ctor( data )
	self.breach = ""
	self.baseSkillLevelMp = {}
	self.skillEffect = {}
	self.shisPos = -1
	self.m_heroBadge = '0' -- 装备的信物
    self.awakeLevel = HeroAwakeLevel.LV_NONE
	self.m_nightPet = '0' -- 关联的宠物
	self.skinsEffect = {}
    
	if data.id ==  "53160002" then 
		Dprint("")
	end 
	self.m_wear_hero_badge = (data.wear_hero_badge ~= nil  and   data.wear_hero_badge ~= "") and true or false 
	self.m_wear_tactics_book = (data.wear_tactics_book ~= nil  and   data.wear_tactics_book ~= "") and true or false
	--self.
end


function NewHeroInfo:getShisPos(  )
	--石中剑位置
	return self.shisPos
end

function NewHeroInfo:getHeroBadge()
	-- 装备的信物id
	return self.m_heroBadge
end

function NewHeroInfo:setHeroBadge(uuid)
	-- 装备的信物id
	self.m_heroBadge = uuid
end

function NewHeroInfo:getNightPet()
	-- body
	return self.m_nightPet
end

function NewHeroInfo:setNightPet(nightPet)
	-- petid
	self.m_nightPet = nightPet
end

-- 这个函数的返回值与英雄是否驻扎无关
function NewHeroInfo:getStaticEffValueOnEquipAndSuit( num )
	-- body
	if num == 0 then
		return 0
	end
	
	local ret = 0
	local suitMap = {}

	for i=0,5 do
        local equipUuid = EquipmentController:call("FindOnEquipBySite", tonumber(i), tostring(self.id))
        if equipUuid ~= "" then
            local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", (equipUuid))
            if equipInfo then
            	ret = ret + equipInfo:call("getEffectValueByNum", num)
            	if equipInfo:call("isSuitEquip") then
            		local suitId = equipInfo:call("getSuitId")
	            	suitMap[suitId] = suitMap[suitId] or 0
	            	suitMap[suitId] = math.tonumber(suitMap[suitId]) + 1
            	end
            end
        end
    end
    -- dump(suitMap, "suitMap")
    for k,v in pairs(suitMap) do
    	local sinfo = EquipmentController:call("getSuitInfoById", k)
    	if sinfo then
    		for i=1,3 do
    			local needCnt = i * 2
    			if v >= needCnt then
    				local dinfo = sinfo:call("getSuitBuffInfoByNeedCnt", needCnt)
    				if dinfo and dinfo:call("isAppliedToHero", self.id) then
    					ret = ret + dinfo:call("getEffectValueByNum", num)
    				end
    			end
    		end
    	end
    end

    return ret
end

function NewHeroInfo:getBaseStar(  )
	-- body
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "base_star"))
end

function NewHeroInfo:isObtain(  )
	return self.obtain == true
end

function NewHeroInfo:getMaxStar(  )
	-- body
	return math.max(1, math.tonumber(self.star_max_level))
end

function NewHeroInfo:getStar(  )
	return self:getCurStar()
end

function NewHeroInfo:getCurStar(  )
	local ret = math.tonumber(self.star)
	if ret == 0 then
		return self:getBaseStar()
	end
	return ret
end

-- 返回字符串
function NewHeroInfo:getNextStarUnlockSkillId(  )
	local nowStar = self:getCurStar()
	local maxStar = self:getMaxStar()
	if nowStar >= maxStar then
		return ""
	end

	local nextStar = nowStar + 1

	return self:getUnlockSkillIdByStar(nextStar)
end

function NewHeroInfo:getUnlockSkillIdByStar( star )
	local str = "base_skill_" .. tostring(star)
	-- todo
	if nil == self[str] or "" == self[str] then
		return ""
	end

	local t = string.split(self[str], ";")
	return t[1]
end

-- 获取升到下一星所需的道具id和数量
function NewHeroInfo:getNextStarCostIdAndNum(  )
	local nowStar = self:getCurStar()
	local maxStar = self:getMaxStar()
	if nowStar >= maxStar then
		return 0, 0
	end
	-- local nextStar = nowStar + 1

	local star_goods = self.star_goods
	if nil == star_goods or "" == star_goods then
		return 0, 0
	end

	star_goods = string.split(star_goods, "|")
	local cnt = #star_goods
	if nowStar > cnt then
		return 0, 0
	end

	local t = string.split(star_goods[nowStar], ";")
	if #t ~= 2 then
		return 0, 0
	end

	return math.tonumber(t[1]), math.tonumber(t[2])
end

-- 获取上一次突破的等级
function NewHeroInfo:getLastBreach(  )
	local nowLevel = self:getLevel()
	self.breach = self.breach or ""
	self.breach_level = self.breach_level or ""
	if "" == self.breach_level then
		return 0
	end
	if "" == self.breach then
		local breach_level = string.split(self.breach_level, ";")
		-- local breach_level = string.split(self.bre)
		for i=1,#breach_level do
			if tonumber(breach_level[i]) >= nowLevel then
				if i == 1 then
					return 0
				else
					return tonumber(breach_level[i - 1])
				end
			end
		end
		return 0
	else
		local breach = string.split(self.breach, ";")
		return math.tonumber(breach[#breach])
	end
end

-- 获取下一次突破的等级
function NewHeroInfo:getNextBreach(  )
	if CCCommonUtilsForLua:call("isFunOpenByKey", "breach_up") == false then
		return self:getMaxLevel()
	end

	local level = self:getLevel()

	local breach_level = self.breach_level or ""
	if breach_level == "" then
		return self:getMaxLevel()
	else
		breach_level = string.split(breach_level, ";")
		local lastBreach = self:getLastBreach()
		-- dump(breach_level, "breach_level")
		for i,v in ipairs(breach_level) do
			if math.tonumber(v) > lastBreach then
				return math.tonumber(v)
			end
		end
		return self:getMaxLevel()
	end
end

-- 获取下一次突破所需要的道具id和数量
function NewHeroInfo:getNextBreachCostIdAndNum(  )
	-- body
	local nextLevel = self:getNextBreach()
	if nextLevel == self:getMaxLevel() then
		return 0, 0
	end
	local i = 1
	local breach_level = self.breach_level or ""
	if breach_level == "" then
		return 0, 0
	end
	breach_level = string.split(breach_level, ";")
	local idx = 0
	for i,v in ipairs(breach_level) do
		if nextLevel == math.tonumber(v) then
			idx = i
		end
	end
	if idx == 0 then
		return 0, 0
	end
	local breach_goods = self.breach_goods or ""
	if breach_goods == "" then
		return 0, 0
	end
	breach_goods = string.split(breach_goods, "|")
	if #breach_goods < idx then
		return 0, 0
	end
	local v = breach_goods[idx]
	v = string.split(v, ";")
	if #v ~= 2 then
		return 0, 0
	end
	return math.tonumber(v[1]), math.tonumber(v[2])
end

function NewHeroInfo:getLevel(  )
	local ret = math.tonumber(self.level)
	if ret == 0 then
		ret = 1
	end
	return ret
end

-- 获取最大等级
function NewHeroInfo:getMaxLevel(  )
	local maxLv = math.tonumber(self.max_level) 
	if self.awakeLevel > HeroAwakeLevel.LV_NONE then
		local awakeConfig = HeroManager.getHeroAwakeConfig(self.id, self.awakeLevel)
		if awakeConfig then 
			maxLv = atoi(awakeConfig.max_level_awaken)
		end
	end
	return maxLv
end

-- 获取所有的baseskillinfo
function NewHeroInfo:getAllBaseSkillInfo(  )
	local ret = {}
	if self.base_skill and self.base_skill ~= "" then
		local t = string.split(self.base_skill, ";")
		for i,v in ipairs(t) do
			ret[#ret + 1] = NewHeroBaseSkillInfo.new(v)
		end
	end

	local pre = "base_skill_"
	local max = self:getMaxStar()
	for i=2,max do
		local key = pre .. tostring(i)
		if self[key] and self[key] ~= "" then
			ret[#ret + 1] = NewHeroBaseSkillInfo.new(self[key])
		end
	end
	-- dump(ret, "ret")
	return ret
end

-- 获取某一个已经获取的baseskill当前的等级
function NewHeroInfo:getBaseSkillLevel( skillId )
	skillId = tostring(skillId)
	if nil ~= self.baseSkillLevelMp[skillId] then
		return self.baseSkillLevelMp[skillId]
	end
	return 1
end

function NewHeroInfo:getBaseSkillIdsByStar( star )
	local ret = {}
	if star == 1 then
		if self.base_skill and self.base_skill ~= "" then
			ret = string.split(self.base_skill, ";")
		end
	else
		local str = "base_skill_" .. tostring(star)
		if nil ~= self[str] and "" ~= self[str] then
			ret[#ret + 1] = self[str]
		end
	end
	-- dump(ret, "ret")
	return ret

end

-- 英雄技能生效的逻辑
function NewHeroInfo:updateServerEffect(data)
	local curTime = getTimeStamp()
	local effTmp = data.buff
	if type(effTmp) == "table" and #effTmp > 0 then
		local effectTable = {}
		self.effect = effectTable
		self.effectTbl = {}			-- 为兼容其他地方使用，旧有的effect先不修改，新增一个map表来存储英雄属性
		for i,tab in ipairs(effTmp) do
			local effEle = {}
			effEle.effectId = tonumber(tab.effectid) or 0
			effEle.effectNum = tonumber(tab.effectvalue) or 0
			effEle.startTime = (tonumber(tab.begintime) or 0) / 1000
			effEle.endTime = (tonumber(tab.endtime) or 0) / 1000
			if curTime < effEle.endTime then 
				table.insert(effectTable, effEle)
				-- 同一个英雄身上同一个作用号会有多组，原因未知所以这边还得再套一层，
				if self.effectTbl[effEle.effectId] == nil then
					self.effectTbl[effEle.effectId] = {}
				end
				table.insert(self.effectTbl[effEle.effectId], effEle)
			end
		end
	end

	-- 英雄主动技能
	self.skillEffect = {}
	if data.buffUsable then
		for index, skill in pairs(data.buffUsable or {}) do
			local effEle = {}
			effEle.effectId = tonumber(skill.effectid) or 0
			effEle.effectNum = tonumber(skill.effectvalue) or 0
			effEle.startTime = (tonumber(skill.begintime) or 0) / 1000
			effEle.endTime = (tonumber(skill.endtime) or 0) / 1000

			if curTime < effEle.endTime then 
				local data = self.skillEffect[effEle.effectId] or {}
				data[#data + 1] = effEle
				self.skillEffect[effEle.effectId] = data
			end
		end
	end
	if HeroManager.heroSkillBuff == nil then
		HeroManager.heroSkillBuff = {}
	end

	-- 存储英雄的主动技能id，提高查询效率
	if table_is_empty(self.skillEffect) then
		HeroManager.heroSkillBuff[self.id] = nil
	else
		HeroManager.heroSkillBuff[self.id] = self.skillEffect
	end
end

-- 英雄官职生效

function NewHeroInfo:updateHeroOffice(v)
	if v.heroOffice then
		self.singleHeroOfficeInfo = {}
		self.singleHeroOfficeInfo.officeId = ""
		if v.heroOffice.officeId then
			self.singleHeroOfficeInfo.officeId = v.heroOffice.officeId
		end
		self.singleHeroOfficeInfo.position = 0
		if v.heroOffice.position then
			self.singleHeroOfficeInfo.position = tonumber(v.heroOffice.position)
		end
		self.singleHeroOfficeInfo.startTime = 0
		if v.heroOffice.startTime then
			self.singleHeroOfficeInfo.startTime = tonumber(v.heroOffice.startTime) / 1000
		end
		
		local officeInfo = HeroManager:getHeroOfficeInfo()
		if officeInfo and #officeInfo > 0 then
			for b,d in pairs(officeInfo) do
				if tonumber(d.id) == tonumber(self.singleHeroOfficeInfo.officeId) then
					-- 文明声望是否满足副官位置的解锁
					if not (self.singleHeroOfficeInfo.position == 2 and HeroManager:isOfficeUnlockInCurCivilization(d) == false) then
						d.heroOrderList[self.singleHeroOfficeInfo.position] = self.id
					end
				 -- 	d.occupyNum = d.occupyNum + 1
					if tonumber(self.singleHeroOfficeInfo.position) == 1 then
						d.master = self.id
					elseif tonumber(self.singleHeroOfficeInfo.position) == 2 then
						d.adjutant = self.id
					elseif tonumber(self.singleHeroOfficeInfo.position) == 3 then
						d.executive = self.id
					end
				end
			end
		end
	end
end

-- 服务器英雄信息下发到客户端
function NewHeroInfo:updateServerData( v )
	self.obtain = true
	self.exp = tonumber(v.exp)
	self.level = tonumber(v.level)
	self.quality = tonumber(v.quality)
	self.talentPoint = tonumber(v.talentpoint)
	self.state = tonumber(v.state)
	self.capturerUid = tostring(v.predatoruid)
	self.reviveTime = tonumber(v.relivetime) / 1000
	self.killTime = tonumber(v.killtime) / 1000
	self.shisPos = tonumber(v.shisPos or -1) --石中剑选择的位置，-1表示没有选择
	self.m_heroBadge = v.heroBadge or '0' --信物
	self.m_nightPet = v.nightPet or '0' --宠物

    -- 英雄觉醒 awakeLevel（int） -1 还没觉醒初始化  0 ： 觉醒  1 ： 1阶觉醒    2 ： 2阶觉醒
    self.awakeLevel = tonumber(v.awakeLevel) or HeroAwakeLevel.LV_NONE
	-- 英雄的所有生效属性的皮肤id
	self.skinsEffect = {}
	if string.isNilOrEmpty(v.skinsEffectAll) == false then
		for i,v in ipairs(string.split(v.skinsEffectAll, ";") or {}) do
			self.skinsEffect[v] = true
		end
	end
	-- baseskilllist:putSFSArray  (数组中解析id(int),level(int)) 专有技能等级
	-- breach:putUtfString 格式为10;20;30存的是已经突破的等级
	-- star:putInt 当前星级别
	-- 当前英雄的等级阶段已经突破的等级
	self.breach = v.breach or self.breach or ""
	self.star = math.tonumber(v.star)
	local baseskilllist = v.baseskilllist or {}
	self.baseSkillLevelMp = self.baseSkillLevelMp or {}
	for i,v in ipairs(baseskilllist) do
		if v.id and v.level then
			self.baseSkillLevelMp[v.id] = math.tonumber(v.level)
		end
	end

	if v.robtime then
		self.robtime = tonumber(v.robtime) / 1000
	end
	if v.predatoruid and v.ownername then
		self.predatoruid = v.predatoruid
		self.ownername = v.ownername
	end
	if v.pointid then
		self.pointid = v.pointid
	end
	if v.alliancename then
		self.alliancename = v.alliancename
	end
	self.buildUuid = tostring(v.buildinguuid)
	--洗练

	self.propertyList = {}
	if v.refinepropertylist then
		local property = v.refinepropertylist
		if type(property) == "table" and #property > 0 then
			local propertyListTable = {}
			for i,v in ipairs(property) do
				local propertyTable = {}
				propertyTable.index = tonumber(v.index)
				propertyTable.id = tonumber(v.id)
				propertyTable.value = tonumber(v.value)
				propertyTable.maxvalue = tonumber(v.maxvalue)
				if v.lock then
					propertyTable.isLock = true
				else
					propertyTable.isLock = false
				end
				table.insert(propertyListTable,propertyTable)
			end
			self.propertyList = propertyListTable
			-- dump(tt.propertyList,"HeroManager propertyList  with heroid is "..heroId)
		end	
	end
	self.canBack =false
	self.canbackrefinepropertylist = {}
	if v.canbackrefinepropertylist then
		self.canBack = true
		local property = v.canbackrefinepropertylist
		if type(property) == "table" and #property > 0 then
			local propertyListTable = {}
			for i,v in ipairs(property) do
				local propertyTable = {}
				propertyTable.index = tonumber(v.index)
				propertyTable.id = tonumber(v.id)
				propertyTable.value = tonumber(v.value)
				propertyTable.maxvalue = tonumber(v.maxvalue)
				table.insert(propertyListTable,propertyTable)
			end
			self.canbackrefinepropertylist = propertyListTable
			-- dump(tt.canbackrefinepropertylist,"HeroManager canbackrefinepropertylist  with heroid is "..heroId)
		end
	end
	self.growvalue = false
	if v.growvalue and tonumber(v.growvalue ) > 0 then
		self.growvalue = true
	end
	--buff
	self:updateServerEffect(v)

	--heroOffice
	self:updateHeroOffice(v)
end


-- 添加消息:英雄突破
-- newgeneral.breach 
-- 客户端传递参数
-- id : getInt 英雄ID
-- 返回参数
-- breach :putUtfString 格式为10;20;30存的是已经突破的等级


function HeroBreachCmd:ctor( heroId )
	self.super.ctor(self, "newgeneral.breach")
	self:putParam("id", CCInteger:create(math.tonumber(heroId)))
	self.heroId = heroId
end

function HeroBreachCmd:handleReceive( dict )
	-- body
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.breach" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroBreachCmd.create no params...")
		return true
	end
	if params:objectForKey("errorCode") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(params:valueForKey("errorCode"):getCString()))
		return true
	end

	local data = HeroManager.getHeroInfoById(self.heroId)
	if nil ~= data then
		data.breach = params:valueForKey("breach"):getCString()
	end

	-- CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	CCSafeNotificationCenter:call("postNotification", "hero_info_back_breach")
	return true
end


-- 添加消息：英雄升星
-- newgeneral.star
-- 客户端传递参数
-- id : getInt 英雄ID
-- 返回参数
-- star :putInt 当前星级别
function HeroUpStarCmd:ctor( heroId )
	self.super.ctor(self, "newgeneral.star")
	self:putParam("id", CCInteger:create(tonumber(heroId)))
	self.heroId = heroId
end

function HeroUpStarCmd:handleReceive( dict )
	-- body
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.star" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroUpStarCmd.create no params...")
		return true
	end
	if params:objectForKey("errorCode") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(params:valueForKey("errorCode"):getCString()))
		return true
	end

	local data = HeroManager.getHeroInfoById(self.heroId)
	if nil ~= data then
		data.star = params:valueForKey("star"):intValue()
	end
	params = dictToLuaTable(params)
	-- dump(params, "params ... ")
	local infoDic = {}
	infoDic.id = self.heroId
	params.infoDic = infoDic
	HeroManager.refreshRefine(params)
	-- CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	CCSafeNotificationCenter:call("postNotification", "hero_info_back_upstar", CCString:create(self.heroId))
	return true
end

-- 添加消息：主动技能升级
-- newgeneral.baseskillup
-- 客户端传递参数
-- id : getInt 英雄ID
-- baseskillid : getInt 技能ID
-- 返回参数
-- id:putInt 技能ID
-- level：putInt 技能等级

function HeroSkillUpLevel:ctor( heroId, skillId, itemId )
	self.super.ctor(self, "newgeneral.baseskillup")
	self:putParam("id", CCInteger:create(tonumber(heroId)))
	self:putParam("baseskillid", CCInteger:create(tonumber(skillId)))
	self:putParam("itemId", CCString:create(tonumber(itemId)))
	
	self.heroId = heroId
	self.skillId = skillId
end
function HeroSkillUpLevel:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.baseskillup" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroSkillUpLevel.create no params...")
		return true
	end
	if params:objectForKey("errorCode") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(params:valueForKey("errorCode"):getCString()))
		return true
	end

	local data = HeroManager.getHeroInfoById(self.heroId)
	if nil ~= data then
		local id = params:valueForKey("id"):getCString()
		local level = params:valueForKey("level"):intValue()
		if "" ~= id and level > 0 then
			data.baseSkillLevelMp[id] = level
		end
	end
	params = dictToLuaTable(params)
	-- dump(params, "params ... ")
	local infoDic = {}
	infoDic.id = self.heroId
	params.infoDic = infoDic
	HeroManager.refreshRefine(params)
	-- CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	CCSafeNotificationCenter:call("postNotification", "hero_info_back_upskill", CCString:create(self.skillId))
	return true
end


--------------------------- 洗练返回上一步 Start ---------------------------
local HeroRefineBackCmd = class("HeroRefineBackCmd", LuaCommandBase)
function HeroRefineBackCmd.create(heroId)
	local ret = HeroRefineBackCmd.new()
	ret:initWithName("newgeneral.refinerollback")
	ret:putParam("id", CCInteger:create(heroId))
	return ret
end

function HeroRefineBackCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.refinerollback" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroRefineBackCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local params = dictToLuaTable(params)
	if nil ~= params.errorCode and params.errorCode ~= "" then
		dump("HeroRefineBackCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(params.errorCode))
		return true
	end
	-- dump(params,"HeroRefineBackCmd:handleReceive: ")
	HeroManager.refreshRefine(params)
	-- CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	CCSafeNotificationCenter:call("postNotification", "hero_info_back_refresh")
	return true
end
--------------------------- 洗练返回上一步 End ---------------------------


--------------------------- 洗练属性 Start ---------------------------
-- goodsType：消耗的道具类型，nil-英雄碎片，1-洗练使用通用道具，2-洗练使用专用道具
local HeroRefineSXCmd = class("HeroRefineSXCmd", LuaCommandBase)
function HeroRefineSXCmd.create(heroId, times, goodsType, isFree)
	local ret = HeroRefineSXCmd.new()
	ret:initWithName("newgeneral.refinevalue")
	ret:putParam("id", CCInteger:create(heroId))
	ret:putParam("batch", CCInteger:create(tonumber(times)))
	if atoi(goodsType) > 0 then
		ret:putParam("type", CCInteger:create(goodsType))
	end
	if isFree then
		ret:putParam("free", CCInteger:create(1))
	end
	return ret
end

function HeroRefineSXCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.refinevalue" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroRefineSXCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local params = dictToLuaTable(params)
	if nil ~= params.errorCode and params.errorCode ~= "" then
		dump("HeroRefineSXCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(params.errorCode))
		return true
	end
	-- dump(params,"HeroRefineSXCmd:handleReceive: ")
	HeroManager.refreshRefine(params)
	HeroManager.setRefineCanUseNum(atoi(params.freeNum))
	CCSafeNotificationCenter:call("postNotification", "hero_refine_SX")
	return true
end
--------------------------- 洗练属性 End ---------------------------


--------------------------- 洗练词缀 Start ---------------------------
local HeroRefineCZCmd = class("HeroRefineCZCmd", LuaCommandBase)
function HeroRefineCZCmd.create(heroId)
	local ret = HeroRefineCZCmd.new()
	ret:initWithName("newgeneral.refinetype")
	ret:putParam("id", CCInteger:create(heroId))
	return ret
end

function HeroRefineCZCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.refinetype" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroRefineCZCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local params = dictToLuaTable(params)
	if nil ~= params.errorCode and params.errorCode ~= "" then
		dump("HeroRefineCZCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(params.errorCode))
		return true
	end
	-- dump(params,"HeroRefineCZCmd:handleReceive: ")
	HeroManager.refreshRefine(params)
	CCSafeNotificationCenter:call("postNotification", "hero_refine_CZ")
	return true
end
--------------------------- 洗练词缀 End ---------------------------


--------------------------- 洗练激活 Start ---------------------------
local HeroRefineActiveCmd = class("HeroRefineActiveCmd", LuaCommandBase)
function HeroRefineActiveCmd.create(heroId)
	local ret = HeroRefineActiveCmd.new()
	ret:initWithName("newgeneral.activaterefine")
	ret:putParam("id", CCInteger:create(heroId))
	return ret
end

function HeroRefineActiveCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.activaterefine" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroRefineActiveCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local params = dictToLuaTable(params)
	if nil ~= params.errorCode and params.errorCode ~= "" then
		dump("HeroRefineActiveCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(params.errorCode))
		return true
	end
	-- dump(params,"HeroRefineActiveCmd:handleReceive: ")
	HeroManager.refreshRefine(params)
	CCSafeNotificationCenter:call("postNotification", "hero_refine_active")
	return true
end
--------------------------- 洗练激活 End ---------------------------

--------------------------- 洗练上锁 Start ---------------------------
local HeroRefineLockCmd = class("HeroRefineLockCmd", LuaCommandBase)
function HeroRefineLockCmd.create(heroId, cellIndex,lock)
	local ret = HeroRefineLockCmd.new()
	ret:initWithName("newgeneral.refinelock")
	ret:putParam("id", CCInteger:create(heroId))
	ret:putParam("index", CCInteger:create(cellIndex))
	ret:putParam("lock", CCInteger:create(lock))
	return ret
end

function HeroRefineLockCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.refinelock" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroRefineLockCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local params = dictToLuaTable(params)
	if nil ~= params.errorCode and params.errorCode ~= "" then
		dump("HeroRefineLockCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(params.errorCode))
		return true
	end
	-- dump(params,"HeroRefineLockCmd:handleReceive: ")
	HeroManager.refreshRefine(params)
	CCSafeNotificationCenter:call("postNotification", "hero_info_lock_refresh")
	return true
end
--------------------------- 洗练上锁 End ---------------------------

--------------------------- 使用技能 Start ---------------------------
local HeroUseSkillCmd = class("HeroUseSkillCmd", LuaCommandBase)
function HeroUseSkillCmd.create(heroId,skillId, points, resType)
	local ret = HeroUseSkillCmd.new()
	ret:initWithName("newgeneral.skilluse")
	ret:putParam("id", CCInteger:create(tonumber(heroId)))
	ret:putParam("skillId", CCString:create(tostring(skillId)))
	if points then
		local tbl = {}
		tbl[1] = points
		local arr = luaToArray(tbl)
		ret:putParam("points",arr)
		ret:putParam("resType", CCInteger:create(resType))
		ret.needNotify = true
	end
	return ret
end
-- [awen] 魔镜技能专用 typename:透传的名称
function HeroUseSkillCmd.create2(heroId,skillId,typeName)
	local ret = HeroUseSkillCmd.new()
	ret:initWithName("newgeneral.skilluse")
	ret:putParam("id", CCInteger:create(tonumber(heroId)))
	ret:putParam("skillId", CCString:create(tostring(skillId)))
	ret:putParam("typeName",CCString:create(typeName))
	return ret
end

-- [圣诞英雄在地图上放礼盒]
function HeroUseSkillCmd.create3(heroId, skillId, pointId)
	local ret = HeroUseSkillCmd.new()
	ret:initWithName("newgeneral.skilluse")
	ret:putParam("id", CCInteger:create(tonumber(heroId)))
	ret:putParam("skillId", CCString:create(tostring(skillId)))
	ret:putParam("pointId",CCInteger:create(atoi(pointId)))
	return ret
end

-- [镖车助力]
function HeroUseSkillCmd.create4(heroId, skillId, uid)
	local ret = HeroUseSkillCmd.new()
	ret:initWithName("newgeneral.skilluse")
	ret:putParam("id", CCInteger:create(tonumber(heroId)))
	ret:putParam("skillId", CCString:create(tostring(skillId)))
	ret:putParam("uid",CCString:create(uid))
	return ret
end

function HeroUseSkillCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.skilluse" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroUseSkillCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	-- dump(tbl, 'HeroUseSkillCmd:handleReceive')
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroUseSkillCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end
	HeroManager.initHeroInfo(params)
	CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	if self.needNotify then
		CCSafeNotificationCenter:call("postNotification", "msg_post_use_skill_result")
	end

	-- [awen] 需要特殊处理的技能
	if tbl.infoDic then
		local skill_id = tbl.infoDic.skillId
		if skill_id == '54096' then --54096：魔镜技能，使用后需要打开魔镜结果框
			local lua_path = "game.mirro.MirroSelectView"
			PopupViewController:addPopupView(Drequire(lua_path):create2(dict))
		elseif skill_id == '54144' then --54144: 圣诞精灵技能 发现一个橙色联盟宝藏
			CCSafeNotificationCenter:postNotification("MSG_NEW_SKILL_PUSHPOP")
			local dic = CCDictionary:create()
			dic:setObject(CCString:create("AllianceDailyPublishView"), "name")
			dic:setObject(CCString:create("true"), "forceUpdate")
			LuaController:call("openPopViewInLua", dic)
			AllianceDailyController:call("startGetSendQuests", true)
		elseif skill_id == "54303" then --54303:镖师威慑
			CCSafeNotificationCenter:postNotification("msg.escort.speed", params)
    	elseif skill_id == '54102' then --54102：圣光普照，使用后需要更新兵营和医院
    		if tbl.army then
		    	local armylist = GlobalData:call("shared"):getProperty("armyList")
			    for k,v in pairs(tbl.army) do
			    	if armylist[v.id] then
			    		armylist[v.id]:setProperty("free", tonumber(v.free))
			    	end
			    end
			end

	    	local treatList = GlobalData:call("shared"):getProperty("treatList")
			if tbl.cureArmy then
				for k,v in pairs(tbl.cureArmy) do
					if treatList[v.id] then
						treatList[v.id]:setProperty("heal", tonumber(v.cureValue))
			    	end
				end
			end			
			if tbl.deadArmy then
				-- 先清空本地伤兵，再覆盖新数据
				for k,v in pairs(treatList) do
			        if tonumber(v:getProperty("dead")) > 0 then
			        	v:setProperty("dead", 0)
			        end
			    end
				for k,v in pairs(tbl.deadArmy) do
					if treatList[v.id] then
						treatList[v.id]:setProperty("dead", tonumber(v.deadNum))
			    	end
				end
			end

			CCSafeNotificationCenter:postNotification("armyNumChange")
			CCSafeNotificationCenter:postNotification("msg_troops_change")
			CCSafeNotificationCenter:postNotification("go.to.healthing")

			-- 完成本地队列
			local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", FUN_BUILD_HOSPITAL)
			local qid = 0
			if qType ~= -1 then
    			qid = QueueController:call("getMinTimeQidByType", qType)

				local qInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
				local qInfo = qInfos[qid]
				if qInfo then
	                qInfo:setProperty('finishTime', 0)
	                qInfo:setProperty('startTime', 0)
	                qInfo:setProperty('totalTime', 0)
	                qInfo:setProperty('canHelp', false)
	                qInfo:setProperty('key', '')
	                
	                CCSafeNotificationCenter:postNotification("msg_queue_remove")
				end
			end
		elseif skill_id == '54168' 
			or skill_id == '54169'
			or skill_id == '54170' then 
			--1星技能:减少当前正在建造的建筑时间24小时,冷却时间1天。
			--2星技能:减少当前正在研究的科技时间24小时,冷却时间1天。
			--3星技能:减少当前正在训练的士兵时间24小时,冷却时间1天。
			-- dump(tbl, "HeroUseSkillCmd:handleReceive")
			local qArr = params:objectForKey("qArr")
			if qArr then
				qArr = tolua.cast(qArr, "CCArray")
				if qArr then
					local count = qArr:count()
					for index = 0, count - 1 do
						local qInfo = qArr:objectAtIndex(index)
						if qInfo then
							QueueController:call("endCCDQueue", qInfo)
						end
					end
				end
			end
		elseif skill_id == '54143'
			or skill_id == '5522315'
			then -- 英雄技能放置NPC礼盒成功后发送消息到联盟
			local skillMsg = {
				['54143'] = '4249922',
				['5522315'] = '683805',
			}
			local pointId = tbl.infoDic.pointId
			local point = WorldController:call('getPointByIndex', atoi(pointId))
			local param = {{
				type = 0,
				text = table.concat({"(",point.x,",",point.y,")"}),
				textColor = "0:0:255",
			},} 
			local chat = Drequire("game.controller.ChatSharedController")
			chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, skillMsg[skill_id] or '683805', 
				param, "HeroSkillPutNPC", tostring(pointId))
    	end
	end
	return true
end
--------------------------- 使用技能 End ---------------------------

----------------- 取消技能 start -----------------
local NewGeneralCancelSkillCommand = class('NewGeneralCancelSkillCommand', LuaCommandBase)
function NewGeneralCancelSkillCommand:ctor(heroId, skillId)
	-- 取消英雄技能
	self.super.ctor(self, "newgeneral.cancelSkill")
	self:putParam("id", CCInteger:create(tonumber(heroId)))
	self:putParam("skillId", CCString:create(tostring(skillId)))
	self.m_skillId = skillId
	self.m_heroId = heroId
end

function NewGeneralCancelSkillCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
		if tbl then
			-- 报错刷新一下界面
			CCSafeNotificationCenter:call("postNotification", "msg_cancelskillcmd_back", CCString:create(self.m_skillId))
		end
        return tbl
	end
	-- deal
	HeroManager.initHeroInfo(params)
	CCSafeNotificationCenter:call("postNotification", "msg_cancelskillcmd_back", CCString:create(self.m_skillId))
	return true
end
----------------- 取消技能 end -----------------

--------------------------- 购买碎片 Start ---------------------------
local HeroBuyFragmentCmd = class("HeroBuyFragmentCmd", LuaCommandBase)
function HeroBuyFragmentCmd.create(heroId, buyCountType,buyNum)
	local ret = HeroBuyFragmentCmd.new()
	ret:initWithName("newgeneral.buy")
	ret:putParam("generalId", CCInteger:create(heroId))
	ret:putParam("buyCountType", CCInteger:create(buyCountType))
	ret:putParam("buyCount", CCInteger:create(buyNum))
	return ret
end

function HeroBuyFragmentCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.buy" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		-- dump("HeroBuyFragmentCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local params = dictToLuaTable(params)
	if nil ~= params.errorCode and params.errorCode ~= "" then
		-- dump("HeroBuyFragmentCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(params.errorCode))
		return true
	end
	-- dump(params,"HeroBuyFragmentCmd:handleReceive: ")
	if params.generalBuyList then
		HeroManager.refreshFragmet(params.generalBuyList)
	end

	local itemId = tonumber(params.itemId)
	local count = tonumber(params.count)
	local toolInfo = ToolController:call("getToolInfoForLua", itemId)
	if toolInfo == nil then
	else
		local toolNum = toolInfo:call("getCNT")
		toolInfo:call("setCNT", toolNum + count)
	end
	
	if params.gold ~= nil then
		-- dump(params.gold, "HeroBuyFragmentCmd refresh gold ")
		local nowGold = tonumber(params.gold)
		local playerInfo = GlobalData:call("getPlayerInfo")
		if playerInfo ~= nil then
			playerInfo:setProperty("gold", nowGold)
			CCSafeNotificationCenter:postNotification("city_resources_update")
		end
	end

	CCSafeNotificationCenter:call("postNotification", "hero_fregment_refresh")
	return true
end
--------------------------- 购买碎片 End ---------------------------

--------------------------- 添加经验 Start ---------------------------
local HeroAddExpCmd = class("HeroAddExpCmd", LuaCommandBase)
function HeroAddExpCmd.create(heroId, goodUuid, count)
	local ret = HeroAddExpCmd.new()
	ret:initWithName("newgeneral.addexp")
	ret:putParam("id", CCInteger:create(heroId))
	ret:putParam("goods", CCString:create(goodUuid))
	ret:putParam("count", CCInteger:create(count))
	ret.heroId = heroId
	return ret
end

function HeroAddExpCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.addexp" then
		return false
	end


	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroAddExpCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		-- dump("HeroAddExpCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end
	local oldLevel = HeroManager.getHeroProperty(self.heroId, "level")
	HeroManager.initHeroInfo(params)
	local nowLevel = HeroManager.getHeroProperty(self.heroId, "level")
	local expitem = params:objectForKey("expitem")
	if expitem ~= nil then
		expitem = tolua.cast(expitem, "CCDictionary")
		expitem = dictToLuaTable(expitem)
		dump(expitem, "HeroAddExpCmd refresh expitem ")
		if expitem ~= nil then
			local itemId = tonumber(expitem.itemId)
			local count = tonumber(expitem.count)
			local toolInfo = ToolController:call("getToolInfoForLua", itemId)
			if toolInfo == nil then
			else
				local oldCount = toolInfo:call("getCNT")
				toolInfo:call("setCNT", count)
				local name = CCCommonUtilsForLua:call("getNameById", tostring(self.heroId))
				local para = tonumber(toolInfo:getProperty("para2"))
				local getExp = (oldCount - count) * para
				if oldLevel and nowLevel and tonumber(nowLevel) > tonumber(oldLevel) then
					CCCommonUtilsForLua:call("flyHint", "", "", getLang("169731",name,CC_CMDITOA(getExp),nowLevel))--等级提升
				else
					CCCommonUtilsForLua:call("flyHint", "", "", getLang("169730",name,CC_CMDITOA(getExp)))--经验提升
				end
				CCSafeNotificationCenter:call("postNotification", "msg_refreash_tool_data", CCInteger:create(itemId))
			end
		end
	end
	CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	return true
end
--------------------------- 添加经验 End ---------------------------



--------------------------- 英雄招募 Start ---------------------------
local HeroRecruitCmd = class("HeroRecruitCmd", LuaCommandBase)
function HeroRecruitCmd.create(heroId)
	local ret = HeroRecruitCmd.new()
	ret:initWithName("newgeneral.recruit")
	ret:putParam("id", CCInteger:create(heroId))
	return ret
end

function HeroRecruitCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.recruit" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroRecruitCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroRecruitCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end
	HeroManager.initHeroInfo(params)

	-- dict = dictToLuaTable(dict)	
	if tbl.itemId and tbl.count then --211127
		local itemId = tbl.itemId
		local count = tbl.count
		itemId = tonumber(itemId)
		count = tonumber(count)
		local toolInfo = ToolController:call("getToolInfoForLua", itemId)
		if toolInfo == nil then
		else
			toolInfo:call("setCNT", count)
		end
	end	
	-- 招募到新英雄时播放动画
	if isFunOpenByKey("general_draw_new") then
		require("game.hero.recruit.HeroRecruitController").getInstance():openResultView(tbl)
	elseif CCCommonUtilsForLua:isFunOpenByKey("new_story_guide") then
		for i, v in ipairs(tbl.generallist or {}) do
			if v.id then
				HeroLuckDrawController:openRewardHero(tostring(v.id), true)
			end
		end
	end

	CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	return true
end
--------------------------- 英雄招募 End ---------------------------



--------------------------- 激活天赋 Start ---------------------------
local HeroActiveTalentCmd = class("HeroActiveTalentCmd", LuaCommandBase)
function HeroActiveTalentCmd.create(heroId,talentId,full)
	local ret = HeroActiveTalentCmd.new()
	ret:initWithName("newgeneral.activatetalent")
	ret:putParam("id", CCInteger:create(heroId))
	ret:putParam("talentid", CCInteger:create(talentId))
	ret:putParam("full", CCInteger:create(full))
	return ret
end

function HeroActiveTalentCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.activatetalent" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroActiveTalentCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroActiveTalentCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end
	HeroManager.initHeroInfo(params)
	CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	return true
end
--------------------------- 激活天赋 End ---------------------------



--------------------------- 重置天赋 Start ---------------------------
local HeroResetTalentCmd = class("HeroResetTalentCmd", LuaCommandBase)
function HeroResetTalentCmd.create(heroId,goodUuid)
	local ret = HeroResetTalentCmd.new()
	ret:initWithName("newgeneral.resettalent")
	ret:putParam("id", CCInteger:create(heroId))
	ret:putParam("goods", CCString:create(goodUuid))
	return ret
end

function HeroResetTalentCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newgeneral.resettalent" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroResetTalentCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroResetTalentCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end
	HeroManager.initHeroInfo(params)
	if tbl.infoDic then 
		if tbl.infoDic.id  then 
			HeroManager.resetSkill(tostring(tbl.infoDic.id))
		end 
	end 
	
	local talentitem = params:objectForKey("talentitem")
	if talentitem ~= nil then
		talentitem = tolua.cast(talentitem, "CCDictionary")
		talentitem = dictToLuaTable(talentitem)
		dump(talentitem, "HeroResetTalentCmd refresh talentitem ")
		if talentitem ~= nil then
			local itemId = tonumber(talentitem.itemId)
			local count = tonumber(talentitem.count)
			local toolInfo = ToolController:call("getToolInfoForLua", itemId)
			if toolInfo == nil then
			else
				toolInfo:call("setCNT", count)
			end
		end
	end
	
	if tbl.gold ~= nil then
		dump(tbl.gold, "HeroResetTalentCmd refresh gold ")
		local nowGold = tonumber(tbl.gold)
		local playerInfo = GlobalData:call("getPlayerInfo")
		if playerInfo ~= nil then
			playerInfo:setProperty("gold", nowGold)
			CCSafeNotificationCenter:postNotification("city_resources_update")
		end
	end
	CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	CCSafeNotificationCenter:call("postNotification", "hero_ResetTalent")
	
	return true
end
--------------------------- 重置天赋 End ---------------------------



--------------------------- 获取俘虏数据 Start ---------------------------
local HeroPrisonerInfoCmd = class("HeroPrisonerInfoCmd", LuaCommandBase)
function HeroPrisonerInfoCmd.create()
	local ret = HeroPrisonerInfoCmd.new()
	ret:initWithName("robgeneral.openprison")
	return ret
end

function HeroPrisonerInfoCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "robgeneral.openprison" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroPrisonerInfoCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroPrisonerInfoCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end
	
	HeroManager.initPrisonerInfo(params)
	CCSafeNotificationCenter:call("postNotification", "hero_prisoner_info_refresh")
	return true
end
--------------------------- 获取俘虏数据 End ---------------------------



--------------------------- 侮辱英雄 Start ---------------------------
local HeroInsultCmd = class("HeroInsultCmd", LuaCommandBase)
function HeroInsultCmd.create(ownerUid,generalId,type)
	local ret = HeroInsultCmd.new()
	ret:initWithName("robgeneral.insult")
	ret:putParam("owneruid", CCString:create(ownerUid))
	ret:putParam("generalid", CCString:create(generalId))
	ret:putParam("type", CCString:create(type))
	return ret
end

function HeroInsultCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "robgeneral.insult" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroInsultCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroInsultCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end

	HeroManager.refreshPrisonerInfo(params)
	CCSafeNotificationCenter:call("postNotification", "hero_prisoner_info_refresh")
	return true
end
--------------------------- 侮辱英雄 End ---------------------------



--------------------------- 释放英雄 Start ---------------------------
local HeroFreeCmd = class("HeroFreeCmd", LuaCommandBase)
function HeroFreeCmd.create(ownerUid,generalId)
	local ret = HeroFreeCmd.new()
	ret:initWithName("robgeneral.free")
	ret:putParam("owneruid", CCString:create(ownerUid))
	ret:putParam("generalid", CCString:create(generalId))
	return ret
end

function HeroFreeCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "robgeneral.free" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroFreeCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroFreeCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end
	
	local ownerUid = ""
	if tbl.owneruid ~= nil and tbl.owneruid ~= "" then
		dump(tbl.owneruid, "HeroFreeCmd.owneruid is ")
		ownerUid = tbl.owneruid
	end

	local generalId = ""
	if tbl.generalid ~= nil and tbl.generalid ~= "" then
		dump(tbl.generalid, "HeroFreeCmd.generalid is ")
		generalId = tbl.generalid
	end

	local key = ownerUid
	key = key..generalId
	local prisonerInfo = HeroManager.getPrisonerInfo()
	if prisonerInfo ~= nil then
		prisonerInfo[key] = nil
	end
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("164923"))
	CCSafeNotificationCenter:call("postNotification", "hero_prisoner_info_refresh")
	return true
end
--------------------------- 释放英雄 End ---------------------------



--------------------------- 处决英雄 Start ---------------------------
local HeroKillCmd = class("HeroKillCmd", LuaCommandBase)
function HeroKillCmd.create(ownerUid,generalId)
	local ret = HeroKillCmd.new()
	ret:initWithName("robgeneral.kill")
	ret:putParam("owneruid", CCString:create(ownerUid))
	ret:putParam("generalid", CCString:create(generalId))
	return ret
end

function HeroKillCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "robgeneral.kill" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroKillCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroKillCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end
	
	local ownerUid = ""
	if tbl.owneruid ~= nil and tbl.owneruid ~= "" then
		dump(tbl.owneruid, "HeroKillCmd.owneruid is ")
		ownerUid = tbl.owneruid
	end

	local generalId = ""
	if tbl.generalid ~= nil and tbl.generalid ~= "" then
		dump(tbl.generalid, "HeroKillCmd.generalid is ")
		generalId = tbl.generalid
	end

	local key = ownerUid
	key = key..generalId
	local prisonerInfo = HeroManager.getPrisonerInfo()
	if prisonerInfo ~= nil then
		prisonerInfo[key] = nil
	end
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("164924"))
	CCSafeNotificationCenter:call("postNotification", "hero_prisoner_info_refresh")
	return true
end
--------------------------- 处决英雄 End ---------------------------



--------------------------- 英雄自杀 Start ---------------------------
local HeroSuicideCmd = class("HeroSuicideCmd", LuaCommandBase)
function HeroSuicideCmd.create(generalId)
	local ret = HeroSuicideCmd.new()
	ret:initWithName("robgeneral.suicide")
	ret:putParam("id", CCString:create(generalId))
	return ret
end

function HeroSuicideCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "robgeneral.suicide" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroSuicideCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroSuicideCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end	

	HeroManager.initHeroInfo(params)
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("164925"))
	CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	return true
end
--------------------------- 英雄自杀 End ---------------------------

--------------------------- 英雄复活时间校正 Start ---------------------------
local HeroCheckReliveCmd = class("HeroCheckReliveCmd", LuaCommandBase)
function HeroCheckReliveCmd.create(generalId)
	local ret = HeroCheckReliveCmd.new()
	ret:initWithName("robgeneral.checkrelive")
	ret:putParam("generalid", CCString:create(generalId))
	return ret
end

function HeroCheckReliveCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "robgeneral.checkrelive" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroCheckReliveCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroCheckReliveCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end	

	HeroManager.initHeroInfo(params)
	CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	return true
end

--------------------------- 释放所有英雄 Start ---------------------------
local HeroReleaseAllCmd = class("HeroReleaseAllCmd", LuaCommandBase)
function HeroReleaseAllCmd.create()
	local ret = HeroReleaseAllCmd.new()
	ret:initWithName("robgeneral.releaseall")
	return ret
end

function HeroReleaseAllCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "robgeneral.releaseall" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end

	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end

	if PrisonerInfo ~= nil then

		for index, value in ipairs(PrisonerInfo) do
			PrisonerInfo[index] = nil;
		end
	end
	-- PrisonerInfo = {}
	-- HeroManager.refreshPrisonerInfo()
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("164923"))
	CCSafeNotificationCenter:call("postNotification", "hero_prisoner_info_refresh")
	return true
end
--------------------------- 释放所有英雄 End ---------------------------

--------------------------- 英雄复活时间校正 End ---------------------------

function HeroManager.getHeroInfo()
     -- "53501" = {
         -- "attFrame"           = "8"   
         -- "background"         = "hero_bg_1"   背景
         -- "base_skill"         = "53902;53903"  基本技能
         -- "battle"             = "1"
         -- "body"               = "hero_body_1"   形象，动态下载
         -- "desc"               = "169655"      说明
         -- "garrison"           = "1"		是否驻守
         -- "general_ab"         = "88206;88207;88208"    天赋数据
         -- "goods_id"           = "211453"   碎片？
         -- "id"                 = "53501"    英雄id
         -- "loot"               = "1" 
         -- "loot_level"         = "5"		
         -- "lord_exp"           = "1"
         -- "march_pic"          = "hero_02_"
         -- "max_level"          = "48"
         -- "moveFrame"          = "8"
         -- "name"               = "169654"   名字
         -- "need_pieces"        = "211127;6000"   需要碎片
         -- "obtain"             = false   是否拥有
         -- "pic"                = "hero_head_1"   头像id
         -- "power"              = "0"     战力
         -- "refine_card"        = "20"    洗练
         -- "refine_effect"      = "1;1000|2;1000|3;1000|4;1000|5;1000"  
         -- "refine_effect_lock" = "1;1000|2;3000|3;7000|4;15000"
         -- "refine_num"         = "1;1|2;1|3;1|4;0|5;0"
         -- "sale_id"            = "53600"   碎片购买id
         -- "talent"             = "2" 		天赋？
         -- "title"              = "169653"   名字2
         -- "unlock_goods_num"   = "1;0|2;0|3;1"   洗练解锁相关
         -- "unlock_level"       = "1;1|2;1|3;30"  
		 -- "unlock_star"        = "1;1|2;1|3;1"  
		 -- "unlock_awaken_level"       = "1;-1|2;-1|3;-1|4:1|5:1"  
         -- "subtype"            = "0|1|2|3"    	[Awen]英雄系分类	0:通用	1:战斗	2:发展	3:辅助
         -- "show"               = "0|1"			[Awen]控制英雄是否显示，0隐藏，1显示。如果没有该属性也显示英雄
         -- "skill_show"         = "0|1|2|3"		[Awen]技能属性	0：专有技能+ 主动技能	1：专有技能 	2：主动技能 	3：什么都没有直接进天赋
         -- "scale"              = "1"				[Awen]英雄主界面，身体图的缩放比例
         -- "x_offset"           = "0"				[Awen]英雄主界面，身体图的x偏移
         -- "y_offset"           = "0"				[Awen]英雄主界面，身体图的y偏移
         -- "general_random_normal"		= "36008022"	通用洗炼道具
         -- "general_random_special"	= "36008022"	专用洗炼道具
     -- }
	return HeroManager.HeroInfo
end

function HeroManager:updateOfficeData()
	local officeInfo = HeroManager:getHeroOfficeInfo()
	if officeInfo and #officeInfo > 0 then
		for b,d in pairs(officeInfo) do
			local data = {d.master,d.adjutant,d.executive}
		    d.occupyNum = 0
			for _,v in pairs(data) do 
				if v and  v ~= "" then 
					d.occupyNum = d.occupyNum + 1
				end 
			end 
		end
	end
	
end 
function HeroManager.getHeroInfoById( heroId )
	if heroId == nil then
		return nil
	end
	heroId = tostring(heroId)
	return HeroManager.HeroInfo[heroId]
end

function HeroManager.getHeroSkillInfo()
	return HeroManager.SkillInfo
end

function HeroManager.getHeroEffectInfo(id)
	if HeroManager.HeroInfo == nil then
		return nil
	end
	local tt = HeroManager.HeroInfo[id]
	if tt == nil then
		return nil
	end

	return tt.effect
end

function HeroManager.getHeroMaxLevel(heroId, awakeLevel)
	local maxLevel = 0
	if HeroManager.HeroInfo and HeroManager.HeroInfo[heroId] then 
		local heroInfo = HeroManager.HeroInfo[heroId]
		if heroInfo.awakeLevel > HeroAwakeLevel.LV_NONE then 
			local awakeConfig = HeroManager.getHeroAwakeConfig(heroId, heroInfo.awakeLevel)
			maxLevel = atoi(awakeConfig.max_level_awaken)
		else
			maxLevel = atoi(heroInfo.max_level)
		end
	else
		if awakeLevel and awakeLevel > HeroAwakeLevel.LV_NONE then
			local awakeConfig = HeroManager.getHeroAwakeConfig(heroId, awakeLevel)
			maxLevel = atoi(awakeConfig.max_level_awaken)
		else
			maxLevel = tonumber(CCCommonUtilsForLua:getPropById(heroId,"max_level"))
		end
	end
	return maxLevel
end

function HeroManager.getHeroEffectTableInfo(id)
	if HeroManager.HeroInfo == nil then
		return nil
	end
	local tt = HeroManager.HeroInfo[id]
	if tt == nil then
		return nil
	end

	return tt.effectTbl
end

function HeroManager.getHeroSkillEffectInfo(id)
	if HeroManager.HeroInfo == nil then
		return nil
	end
	local tt = HeroManager.HeroInfo[id]
	if tt == nil then
		return nil
	end

	return tt.skillEffect or {}
end


function HeroManager.getHeroTalentIsObsolete(id)
	local  talent = HeroManager.getHeroTalentInfo(id)
	if talent == nil then
		return false 
	end
	 
	for  k,v in pairs(talent) do
		 local obsolete =  CCCommonUtilsForLua:getPropByIdGroup("general_skill", k, "obsolete")
		 if obsolete and obsolete == "1" then
			return true
		 end
	end
	return false
end 

function HeroManager.getHeroTalentInfo(id)
	if HeroManager.TalentInfo == nil then
		return nil
	end
	if HeroManager.TalentInfo[id] == nil then
		return nil
	end

	local tt = HeroManager.TalentInfo[id]
	return tt
end

function HeroManager.getHeroInheritSkillInfo(heroId)
	if HeroManager.InheritSkillInfo == nil then
		return nil
	end
	if HeroManager.InheritSkillInfo[heroId] == nil then
		return nil
	end

	local tt = HeroManager.InheritSkillInfo[heroId]
	return tt
end

function HeroManager.getPrisonerInfo()
	if HeroManager.PrisonerInfo == nil then
		HeroManager.PrisonerInfo = {}
	end
	return HeroManager.PrisonerInfo
end

function HeroManager.getDataConfig()
	return HeroManager.dataConfig
end

function HeroManager.getHeroServerInfo()
	utils.requestServer('newgeneral.getInfo', nil, nil, function ( tbl )
		-- dump(tbl, "newgeneral.getInfo tbl is:")
		HeroManager.refreshInfo(tbl.generallist or {})
		require("game.hero.HeroSkinManager").getInstance():initData(tbl.generallist)

		HeroManager.refreshFragmet(tbl.generalBuyList)

		HeroManager.loadServerData = true
		NCPetController:getInstance():getPetModel():bindHeroPet()
	end,true)
end

function HeroManager.requestHeroBadgeAndBook(type,heroId,bageId)
		local  requestParam = nil 

		if  type == 1  then 
		  requestParam = {
				{"type",CCInteger:create(type)},
				{"heroId",CCString:create(heroId)},
				{"badgeUuid",CCString:create(bageId)}
			}

		else 
			requestParam = {
				{"type",CCInteger:create(type)},
				{"heroId",CCString:create(heroId)}
			}
		end 
		
	utils.requestServer('heroBadge.herNew',requestParam, nil, function ( tbl )
		-- dump(tbl, "newgeneral.getInfo tbl is:")
		 gNotifierCenter:trigger("heroBadge.herNew",tbl)
	end,true)
end
function HeroManager.initHeroInfo(dict)
	if nil == dict then
		return
	end

	local generalList = dict:objectForKey("generallist")
	if generalList ~= nil then
		generalList = tolua.cast(generalList, "CCArray")
		generalList = arrayToLuaTable(generalList)
		if generalList ~= nil then
			-- dump(generalList, "HeroManager.initHeroInfo generalList is ")
			
			HeroManager.refreshInfo(generalList)
			require("game.hero.HeroSkinManager").getInstance():initData(generalList)
		end
	end

	local generalBuyList = dict:objectForKey("generalBuyList")
	if generalBuyList ~= nil then
		generalBuyList = tolua.cast(generalBuyList, "CCArray")
		generalBuyList = arrayToLuaTable(generalBuyList)
		if generalBuyList ~= nil then
			-- dump(generalBuyList, "HeroManager.initHeroInfo generalBuyList is ")
			HeroManager.refreshFragmet(generalBuyList)
		end
	end
end

function HeroManager.refreshFragmet( generalBuyList )


	if generalBuyList == nil then
		return
	end

	HeroManager.HeroFragmentTable = {}

	for i,v in ipairs(generalBuyList) do
		local heroId = tostring(v.generalId)
		---1时代表没有数据
		local buyCountType1 = -1
		local buyCountType2 = -1
		local buyCountType3 = -1
		local buyCountType4 = -1
		if v.buyCountType1 then
			buyCountType1 = v.buyCountType1
		end
		if v.buyCountType2 then
			buyCountType2 = v.buyCountType2
		end
		if v.buyCountType3 then
			buyCountType3 = v.buyCountType3
		end
		if v.buyCountType4 then
			buyCountType4 = v.buyCountType4
		end

		local fragmentInfo = {}
		table.insert(fragmentInfo, {buyCountType_1 = buyCountType1,buyCountType_2 = buyCountType2, buyCountType_3 = buyCountType3, buyCountType_4 = buyCountType4})
		table.insert(HeroManager.HeroFragmentTable,{fragment_Info = fragmentInfo, hero_Id = heroId})
		-- dump(fragmentInfo, "fragmentInfo from refreshInfo =")
	end

	--dump(HeroManager.HeroFragmentTable, "HeroFragmentTable from refreshInfo =")
end

function HeroManager.initHeroDataConfigData(dict, dataConfig)
	if dict == nil then
		return
	end
	if dataConfig ~= nil then
		--office
		local heroOfficeConfig = dataConfig:objectForKey("general_official")
		if nil ~= heroOfficeConfig then
			heroOfficeConfig = tolua.cast(heroOfficeConfig, "CCDictionary")
			if nil ~= heroOfficeConfig then
				-- objectForKey("k"..tostring(i+1)):floatValue() 会出现小数点后面不准确的情况
				local config = dictToLuaTable(heroOfficeConfig)
				HeroManager.heroOfficeMult = {}
				for i = 1, 9 do
					HeroManager.heroOfficeMult[i] = tonumber(config["k"..(i+1)]) or 0
				end
				HeroManager.heroOfficeMult1 = HeroManager.heroOfficeMult[1]
				HeroManager.heroOfficeMult2 = HeroManager.heroOfficeMult[2]
				HeroManager.heroOfficeMult3 = HeroManager.heroOfficeMult[3]
				-- dump(HeroManager.heroOfficeMult, "HeroManager.heroOfficeMult is: ")
			end
		end
		local heroDataConfig = dataConfig:objectForKey("general_buy")
		if nil ~= heroDataConfig then
			heroDataConfig = tolua.cast(heroDataConfig, "CCDictionary")
			if nil ~= heroDataConfig then
				heroDataConfig = dictToLuaTable(heroDataConfig)
				if nil ~= heroDataConfig then
					-- dump(heroDataConfig, "HeroManager.initHeroDataConfigData heroDataConfig is ")
					HeroManager.dataConfig = heroDataConfig
				end
			end
		end
		local heroXlRefineData = dataConfig:objectForKey("general_random_effect")
		if heroXlRefineData then
			heroXlRefineData = tolua.cast(heroXlRefineData, "CCDictionary")
			if heroXlRefineData then
				local colorPercent = heroXlRefineData:objectForKey("k7"):getCString()
				heroXlRefineData = heroXlRefineData:objectForKey("k4"):intValue()
				if heroXlRefineData then
					HeroManager.generalRefineCountMax = heroXlRefineData
					HeroManager.refineCountTime = getTimeStamp()
				end
				if colorPercent then
					HeroManager.generalRefineColorPercent = colorPercent
				end
			end
		end

		-- 获取英雄抽卡配置:general_draw
		HeroLuckDrawController:refreshData(dataConfig)
	end
	
	local generalRefineCount = dict:objectForKey("mixedInfo")
	if generalRefineCount then
		generalRefineCount = tolua.cast(generalRefineCount, "CCDictionary")
		-- 获取英雄抽卡配置
		HeroLuckDrawController:refreshData(generalRefineCount)
		if generalRefineCount then
			generalRefineCount = generalRefineCount:objectForKey("generalRefineCount"):intValue()--dictToLuaTable(generalRefineCount)
			if generalRefineCount then
				HeroManager.generalRefineCount = generalRefineCount
			end
		end
	end
	if not HeroManager.generalRefineCountMax then
		HeroManager.generalRefineCountMax = 0
	end
	if not HeroManager.generalRefineCount then
		HeroManager.generalRefineCountMax = 0
	end
	if not HeroManager.generalRefineColorPercent then
		HeroManager.generalRefineColorPercent = ""
	end
	if HeroManager.generalRefineCountMax and HeroManager.generalRefineCount then
		HeroManager.generalRefineCanUse = HeroManager.generalRefineCountMax - HeroManager.generalRefineCount
	end
end
function HeroManager.getRefineCanUseNum( )
	if ActivityController:call("checkIsToday", HeroManager.refineCountTime) == false then--不是当天，需要重置
		HeroManager.generalRefineCanUse = HeroManager.generalRefineCountMax
	end
	return HeroManager.generalRefineCanUse
end
function HeroManager.setRefineCanUseNum(num )
	num = math.max(num , 0)
	HeroManager.generalRefineCanUse = num
	HeroManager.generalRefineCount = HeroManager.generalRefineCountMax - HeroManager.generalRefineCanUse
end
function HeroManager.initHeroInfoFromXML()
	if HeroManager.HeroInfo ~= nil then
		return
	end
	-- HeroManager:initHeroOfficeInfo()
	-- 使用新街口
	HeroManager:initHeroOfficeInfoNew()
    
    -- 初始化觉醒配置
    HeroManager:initHeroAwakeConfig()
    HeroManager.initHeroAwakeHeadFrame()
	
    local heroTable = CCCommonUtilsForLua:getGroupByKey("general_base")
	HeroManager.HeroInfo = {}
	for k,v in pairs(heroTable) do
		v.obtain = false
		local info = NewHeroInfo.new(v)
		setmetatableindex(v, info)
		info = v
		-- [Awen]英雄属性里没有show，或者有 show并且值为1时才显示英雄
		if info.show == nil or info.show == "1" then
			if v.newhero_open_server 
			and v.newhero_open_server_test
			and not utils.isFunOpenByServer(v.newhero_open_server, v.newhero_open_server_test) then
				--部分大区不开的控制
			else
				HeroManager.HeroInfo[info.id] = info
			end
		end
	end
	-- HeroManager.HeroInfo = heroTable
	-- dump(HeroManager.HeroInfo, "HeroInfo table from XML = ")
end

function HeroManager.dealHeroSwitch( ... )
	-- 处理前期未生效的开关
	if HeroManager.HeroInfo == nil then
		return
	end
	local bOpen = CCCommonUtilsForLua:isFunOpenByKey("general_base_show")
	if not bOpen then
		return
	end
	local heroTable = CCCommonUtilsForLua:getGroupByKey("general_base")
	for k,v in pairs(heroTable) do
		local info = v
		if info.show == nil or info.show == "1" then
			if info.show_function and info.show_function == '1' and bOpen then
				--部分大区不开的控制
				HeroManager.HeroInfo[info.id] = nil --删除
			end
		end
	end
end

function HeroManager.refreshInfo(tbl)
	if HeroManager.HeroInfo == nil then
		return
	end

	if tbl == nil then
		return
	end

	HeroManager.HeroCapturedNum = 0

	for i,v in ipairs(tbl) do
		local heroId = tostring(v.id)
		-- dump(v,"HeroManager::refreshInfo server HeroInfo with heroId is "..heroId)
		if tonumber(v.state) == HeroState.Captured then -- 如果英雄被抓卸下所有装备
			HeroManager.HeroCapturedNum = HeroManager.HeroCapturedNum + 1
			for i=0,5 do
		        local equipUuid = EquipmentController:call("FindOnEquipBySite", tonumber(i), tostring(heroId))
		        if equipUuid ~= "" then
		        	local mInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", equipUuid)
		        	mInfo:call("setBeOn", false)
		        	mInfo:call("setHeroId", "")
		        	EquipmentController:call("getInstance"):call("MakeEffectValue")
		        end
	        end
	    end
		local info = HeroManager.HeroInfo[heroId]
		if nil ~= info then
			info:updateServerData(v)
			HeroManager.refreshSkillInfo(heroId, v)
			HeroManager.refreshTalentInfo(heroId, v)
		else
		end
	end
     HeroManager.updateOfficeData()
	--dump(HeroManager.HeroInfo, "HeroInfo table from refreshInfo =")
end

function HeroManager.refreshSkillInfo(heroId, tbl)
	if type(tbl) ~= "table" then
		return
	end

	if type(tbl.skillInfo) ~= "table" or #tbl.skillInfo == 0 then
		return
	end


	if HeroManager.SkillInfo == nil then
		local skill = {}
		HeroManager.SkillInfo = skill
	end

	-- dump(tbl.skillInfo, "HeroManager::SkillInfo from server is ")
	for i,v in pairs(tbl.skillInfo) do
		if type(v) == "table" then
			local itemId = tostring(v.skillId)
			if itemId ~= "" then
				local skEle = {}
				HeroManager.SkillInfo[itemId] = skEle
				skEle.endTime = tonumber(v.endTime) / 1000
				if skEle.endTime > 3000000000 then
					skEle.endTime = 0
				end
				skEle.state = tonumber(v.state)
				skEle.actTime = tonumber(v.actTime) / 1000
				if skEle.actTime > 3000000000 then
					skEle.actTime = 0
				end
				skEle.ownerId = heroId
			end
		end
	end
	-- dump(HeroManager.SkillInfo, "SkillInfo table from refreshInfo with heorId is "..heroId)
end

function HeroManager.refreshRefine( params)
	if not params.infoDic or not params.infoDic.id then
		return
	end


	local tt = HeroManager.HeroInfo[tostring(params.infoDic.id)]
	if not tt then
		return
	end
	--洗练

	if params.refinepropertylist then
		tt.propertyList = {}
		local property = params.refinepropertylist
		if type(property) == "table" and #property > 0 then
			local propertyListTable = {}
			for i,v in ipairs(property) do
				local propertyTable = {}
				propertyTable.index = tonumber(v.index)
				propertyTable.id = tonumber(v.id)
				propertyTable.value = tonumber(v.value)
				propertyTable.maxvalue = tonumber(v.maxvalue)
				if v.lock then
					propertyTable.isLock = true
				else
					propertyTable.isLock = false
				end
				table.insert(propertyListTable,propertyTable)
			end
			tt.propertyList = propertyListTable
			-- dump(tt.propertyList,"HeroManager propertyList  with heroid is ".. tostring(params.infoDic.id))
		end	
	end
		
	tt.canBack =false
	tt.canbackrefinepropertylist = {}
	if params.canbackrefinepropertylist then
		tt.canBack = true
		local property = params.canbackrefinepropertylist
		if type(property) == "table" and #property > 0 then
			local propertyListTable = {}
			for i,v in ipairs(property) do
				local propertyTable = {}
				propertyTable.index = tonumber(v.index)
				propertyTable.id = tonumber(v.id)
				propertyTable.value = tonumber(v.value)
				propertyTable.maxvalue = tonumber(v.maxvalue)
				table.insert(propertyListTable,propertyTable)
			end
			tt.canbackrefinepropertylist = propertyListTable
			-- dump(tt.canbackrefinepropertylist,"HeroManager canbackrefinepropertylist  with heroid is "..tostring(params.infoDic.id))
		end
	end
	tt.growvalue = false
	if params.growvalue and tonumber(params.growvalue ) > 0 then
		tt.growvalue = true
	end
	--buff
	dump(params.buff, "HeroManager::refreshInfo begin to refresh effectInfo params.buff is: ")
	if params.buff then
		tt:updateServerEffect(params)


		-- local effTmp = params.buff
		-- if type(effTmp) == "table" and #effTmp > 0 then
		-- 	local effectTable = {}
		-- 	tt.effect = effectTable
		-- 	for i,tab in ipairs(effTmp) do
		-- 		if type(tab) == "table" then
		-- 			local effEle = {}
		-- 			effEle.effectId = tonumber(tab.effectid)
		-- 			effEle.effectNum = tonumber(tab.effectvalue)
		-- 			effEle.startTime = tonumber(tab.begintime) / 1000
		-- 			effEle.endTime = tonumber(tab.endtime) / 1000
		-- 			table.insert(effectTable, effEle)
		-- 		end
		-- 	end
		-- end
		-- dump(tt.effect, "HeroManager::effectTable with heroId is ")
	end

	--处理道具、金币剩余	
	if params.gold ~= nil then
		-- dump(params.gold, "HeroBuyFragmentCmd refresh gold ")
		local nowGold = tonumber(params.gold)
		local playerInfo = GlobalData:call("getPlayerInfo")
		if playerInfo ~= nil then
			playerInfo:setProperty("gold", nowGold)
			CCSafeNotificationCenter:postNotification("city_resources_update")
		end
	end
	if params.goods and params.goods.itemId and params.goods.count then
		local itemId = tonumber(params.goods.itemId)
		local count = tonumber(params.goods.count)
		local toolInfo = ToolController:call("getToolInfoForLua", itemId)
		if toolInfo == nil then
		else
			local toolNum = toolInfo:call("getCNT")
			toolInfo:call("setCNT", count)
		end		
	end
end
function HeroManager.refreshTalentInfo(heroId, tbl)
	if type(tbl) ~= "table" then
		return
	end

	if HeroManager.TalentInfo == nil then
		HeroManager.TalentInfo = {}
	end

	local talentList = {}
	HeroManager.TalentInfo[heroId] = talentList

	if type(tbl.talent) == "table" or #tbl.talent > 0 then
		--dump(tbl.talent, "HeroManager.refreshTalentInfo dump talentInfo from server ")
		for i,v in ipairs(tbl.talent) do
			local talentId = tostring(v.id)
			local level = tonumber(v.level)
			talentList[talentId] = level
		end
	end

	if HeroManager.InheritSkillInfo == nil then
		HeroManager.InheritSkillInfo = {}
	end
	local inheritSkillList = {}
	HeroManager.InheritSkillInfo[heroId] = inheritSkillList
	local hasInherit = not table.isNilOrEmpty(tbl.inherit_skill)
	if hasInherit then
		if table.isNilOrEmpty(HeroManager.inheritSkillConfig) then 
			HeroManager.getInheritSkillXmlData()
		end
		for i,v in ipairs(tbl.inherit_skill) do
			for _, vv in pairs (HeroManager.inheritSkillConfig) do
				if vv.new_skill_id == v.id then
					local tmp = clone(vv)
					tmp.progress = v.progress
					tmp.level = v.level
					inheritSkillList[vv.skill_id] = tmp
				end
			end
		end
	end
	--dump(talentList, "TalentInfo table from refreshInfo with heroId is "..heroId)
end

function HeroManager.initPrisonerInfo(dict)
	if dict == nil then
		return
	end

	local prisonerList = dict:objectForKey("prisonlist")
	if prisonerList == nil then
		return
	end

	prisonerList = tolua.cast(prisonerList, "CCArray")
	if prisonerList == nil then
		return
	end

	prisonerList = arrayToLuaTable(prisonerList)
	if prisonerList == nil then
		return
	end

	--dump(prisonerList, "cjy HeroManager.refreshPrisonerInfo: ")
	HeroManager.PrisonerInfo = {}
	for i = 1, #prisonerList do
		local prisoner = prisonerList[i]
		HeroManager.analyzePrisonerInfo(prisoner)		
	end
	--dump(HeroManager.PrisonerInfo, "HeroManager.refreshPrisonerInfo dump PrisonerInfo ")
end

function HeroManager.refreshPrisonerInfo(dict)

	if dict == nil then
		return
	end

	local prisonerList = dict:objectForKey("prisonlist")
	if prisonerList == nil then
		return
	end

	prisonerList = tolua.cast(prisonerList, "CCArray")
	prisonerList = arrayToLuaTable(prisonerList)
	--dump(prisonerList, "HeroManager.refreshPrisonerInfo: ")

	if type(prisonerList) ~= "table" or #prisonerList == 0 then
		return
	end

	if HeroManager.PrisonerInfo == nil then
		HeroManager.PrisonerInfo = {}
	end

	for i=1,#prisonerList do
		local prisoner = prisonerList[i]
		HeroManager.analyzePrisonerInfo(prisoner)	
	end

	--dump(HeroManager.PrisonerInfo, "HeroManager.refreshPrisonerInfo dump PrisonerInfo ")
end

function HeroManager.analyzePrisonerInfo(prisoner)
	if prisoner ~= nil and type(prisoner) == "table" then
		local prisonerInfo = {}
		prisonerInfo.ownerUid = tostring(prisoner.owneruid)
		prisonerInfo.generalId = tostring(prisoner.generalid)
		prisonerInfo.robTime = tonumber(prisoner.robtime) / 1000
		prisonerInfo.killTime = tonumber(prisoner.killtime) / 1000
		prisonerInfo.ownerAlliance = tostring(prisoner.alliancename)
		prisonerInfo.ownerName = tostring(prisoner.ownername)
		prisonerInfo.insultTime = {}
		prisonerInfo.insultTime[HeroInsultType.Lash] = 0
		prisonerInfo.insultTime[HeroInsultType.Enslave] = 0
		prisonerInfo.insultTime[HeroInsultType.Abuse] = 0
		prisonerInfo.insultTime[HeroInsultType.ForcedConfession] = 0
		local oplist = prisoner.oplist
		if oplist ~= nil and type(oplist) == "table" and #oplist > 0 then
			for i=1,#oplist do
				local insultType = tonumber(oplist[i].type)
				local insultCd = tonumber(oplist[i].time) / 1000
				prisonerInfo.insultTime[insultType] = insultCd
			end
		end
		
		local key = prisonerInfo.ownerUid
		key = key..prisonerInfo.generalId
		HeroManager.PrisonerInfo[key] = prisonerInfo
	end
end
	
function HeroManager.purge()
	HeroManager.HeroInfo = nil
	HeroManager.SkillInfo = nil
	HeroManager.TalentInfo = nil
	HeroManager.InheritSkillInfo = nil
	HeroManager.PrisonerInfo = nil
	HeroManager.OfficeInfo = nil
	HeroManager.effectList = {}
	HeroManager.unLockPosNum = {}
	HeroManager.loadServerData = false
end

function HeroManager.heroRefineLock(heroId, cellIndex,lock)
	if type(heroId) ~= "number" then
		return
	end
	if type(cellIndex) ~= "number" then
		return
	end
	if type(lock) ~= "number" then
		return
	end
	local HeroRefineLockCmd = HeroRefineLockCmd.create(heroId, cellIndex,lock)
	HeroRefineLockCmd:send()
end

function HeroManager.heroRefineBack(heroId)
	if type(heroId) ~= "number" then
		return
	end
	local HeroRefineBackCmd = HeroRefineBackCmd.create(heroId)
	HeroRefineBackCmd:send()
end

-- goodsType：消耗的道具类型，nil-英雄碎片，1-洗练使用通用道具，2-洗练使用专用道具 
function HeroManager.heroRefineSX(heroId, times, goodsType, isFree)
	if type(heroId) ~= "number" then
		return
	end
	local HeroRefineSXCmd = HeroRefineSXCmd.create(heroId, times, goodsType, isFree)
	HeroRefineSXCmd:send()
end
function HeroManager.heroRefineCZ(heroId)
	if type(heroId) ~= "number" then
		return
	end
	local HeroRefineCZCmd = HeroRefineCZCmd.create(heroId)
	HeroRefineCZCmd:send()
end
function HeroManager.heroRefineActive(heroId)
	if type(heroId) ~= "number" then
		return
	end
	local HeroRefineActiveCmd = HeroRefineActiveCmd.create(heroId)
	HeroRefineActiveCmd:send()
end

function HeroManager.useSkill(heroId, skillId)
	if type(heroId) ~= "number" then
		return
	end
	if type(skillId) ~= "string" or skillId == "" then
		return
	end

	if skillId=='54097' then --【awen】英雄：魔神，技能：魔眼
		local view = Drequire("game.Spy.PlayerSearchView"):create(212054, heroId, skillId)
    	PopupViewController:addPopupView(view)
		return
	elseif skillId == '54096' then--【awen】英雄：魔神，技能：魔镜
		local cmd = HeroUseSkillCmd.create2(heroId, skillId, getLang('310001'))
		cmd:send()
		return
	elseif skillId == "86252"   		-- 木铁
		or skillId == "86260"
		or skillId == "86270"
		then

		HeroManager.onUseAddResSkill(heroId, skillId, 5)
		return
	elseif skillId == "86202"		-- 梁银
		or skillId == "86214"
		or skillId == "86221"
		then

		HeroManager.onUseAddResSkill(heroId, skillId, 6)
		return
	elseif skillId == "54143" 
		or skillId == "5522315" then -- 英雄技能放置一个NPC礼盒
		if isCrossServerNow() then
			LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
			return
		end
		HeroManager.onUseAddMonsterSkill(heroId, skillId)
		return 
	end

	local UseSkillCmd = HeroUseSkillCmd.create(heroId, skillId)
	UseSkillCmd:send()
end

function HeroManager.cancelUseSkill(heroId, skillId)
	local cmd = NewGeneralCancelSkillCommand:create(heroId, skillId)
	cmd:send()
end

-- 【awen】英雄技能【斩草】：单人攻城胜利可以使敌方急救帐篷内8%的伤兵死亡
function HeroManager.onPushHeroSkillHospital( dict )
	dict = dictToLuaTable(dict)
	dump(dict, 'HeroManager.onPushHeroSkillHospital')
	if dict == nil then
		return
	end
	
	local treatList = GlobalData:call("shared"):getProperty("treatList")
	if dict.array then
		for k,v in pairs(dict.array) do
			if treatList[v.armyId] then
				treatList[v.armyId]:setProperty("dead", tonumber(v.dead))
			else
	    	end
		end
	end

	CCSafeNotificationCenter:postNotification("armyNumChange")
	CCSafeNotificationCenter:postNotification("msg_troops_change")
	CCSafeNotificationCenter:postNotification("go.to.healthing")
end

function HeroManager.buyHeroFragment(heroId, buyCountType,buyNum)
	if type(heroId) ~= "number" then
		return
	end
	if type(buyCountType) ~= "number" then
		return
	end
	if type(buyNum) ~= "number" then
		return
	end
	local buyFragmentCmd = HeroBuyFragmentCmd.create(heroId, buyCountType,buyNum)
	buyFragmentCmd:send()
end

function HeroManager.addHeroExp(heroId, goodUuid, count)
	if type(heroId) ~= "number" then
		return
	end
	if type(goodUuid) ~= "string" or goodUuid == "" then
		return
	end
	if type(count) ~= "number" then
		return
	end
	SoundController:call("playEffects", "ui_exp_v7")
	local AddExpCmd = HeroAddExpCmd.create(heroId, goodUuid, count)
	AddExpCmd:send()
end

function HeroManager.recruitHero(heroId)
	if type(heroId) ~= "number" then
		return
	end
	local recruitCmd = HeroRecruitCmd.create(heroId)
	recruitCmd:send()
end

function HeroManager.activeTalent(heroId,talentId,full)
	if type(heroId) ~= "number" then
		return
	end
	if type(talentId) ~= "number" then
		return
	end
	if type(full) ~= "number" then
		return
	end
	local activeTalentCmd = HeroActiveTalentCmd.create(heroId,talentId,full)
	activeTalentCmd:send()
end

function HeroManager.resetTalent(heroId,isFree)
	if type(heroId) ~= "number" then
		return
	end
	local goodUuid = ""
	local toolInfo = ToolController:call("getToolInfoForLua", 200040)
	if toolInfo == nil or toolInfo:call("getCNT") <= 0  then
	else
		goodUuid = toolInfo:getProperty("uuid")
	end
	
	if isFree then 
		goodUuid = ""
	end 
	local resetTalentCmd = HeroResetTalentCmd.create(heroId,goodUuid)
	resetTalentCmd:send()
end

function HeroManager.requestPrisonerInfo()

	local requestCmd = HeroPrisonerInfoCmd.create()
	requestCmd:send()
end

function HeroManager.insultHero(ownerUid,generalId,insultType)
	if type(ownerUid) ~= "string" then
		return
	end
	if type(generalId) ~= "string" then
		return
	end
	if type(insultType) ~= "string" then
		return
	end

	local insultCmd = HeroInsultCmd.create(ownerUid,generalId,insultType)
	insultCmd:send()
end

function HeroManager.freeHero(ownerUid,generalId)
	if type(ownerUid) ~= "string" then
		return
	end
	if type(generalId) ~= "string" then
		return
	end

	local freeCmd = HeroFreeCmd.create(ownerUid,generalId)
	freeCmd:send()
end

function HeroManager.killHero(ownerUid,generalId)
	if type(ownerUid) ~= "string" then
		return
	end
	if type(generalId) ~= "string" then
		return
	end

	local killCmd = HeroKillCmd.create(ownerUid,generalId)
	killCmd:send()
end

function HeroManager.suicideHero(generalId)
	if type(generalId) ~= "string" then
		return
	end

	local suicideCmd = HeroSuicideCmd.create(generalId)
	suicideCmd:send()
end

function HeroManager.ReleaseAllHero()
	local prisonerInfo = HeroManager.getPrisonerInfo()
	if prisonerInfo == nil or table_is_empty(prisonerInfo) == 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", _lang("301172"))
	end
	local releaseAllCmd = HeroReleaseAllCmd.create()
	releaseAllCmd:send()
end

function HeroManager.heroCheckRelive(generalId)
	if type(generalId) ~= "string" then
		return
	end

	local checkReliveCmd = HeroCheckReliveCmd.create(generalId)
	checkReliveCmd:send()
end

function HeroManager.getHeroProperty(heroId, propertyId)
	if HeroManager.HeroInfo == nil then
		return nil
	end

	local heroInfo = HeroManager.HeroInfo[tostring(heroId)]
	if heroInfo == nil then
		return nil
	end

	local property = heroInfo[propertyId]
	return property
end


-- 驻守相关
local NEWGENERAL_GARRISON = "newgeneral.garrison"
local NEWGENERAL_CANCLEGARRISON = "newgeneral.canclegarrison"

local lastCommandKey=""

local HeroGarrisonCmd = class("HeroGarrisonCmd", LuaCommandBase)
function HeroGarrisonCmd.create(id,buildinguuid,commandKey)
	local ret = HeroGarrisonCmd.new()
	ret:initWithName(commandKey)
	lastCommandKey=commandKey
	dump(id,buildinguuid,"HeroGarrisonCmdHeroGarrisonCmdHeroGarrisonCmd")
	ret:putParam("id", CCInteger:create(id))
	ret:putParam("buildinguuid", CCString:create(buildinguuid))
	return ret
end


function HeroGarrisonCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= lastCommandKey then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroGetCmd.create no params...")
		return true
	end


	local dic = tolua.cast(params, "CCDictionary")
	if nil == dic then
		return true
	end
	local error = dictToLuaTable(dic)
	if nil ~= error.errorCode and error.errorCode ~= "" then
		dump(error.errorCode,"HeroGarrisonCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(error.errorCode))
		return true
	end

	params = params:objectForKey("generallist")
	if params ~= nil then
		local generalList = tolua.cast(params, "CCArray")
		if generalList ~= nil then
			local tbl = arrayToLuaTable(generalList)
			HeroManager.refreshInfo(tbl)
			HeroManager.heroGarrisonCallBack()
		end
	end
	return true
end




function HeroManager:getBuildGarrisonInfo(buildId)
	local tableAll = CCCommonUtilsForLua:getGroupByKey("general_station")
	local buildInfo = nil
	if tableAll then
		for k,v in pairs(tableAll) do
			local build = tostring(v.build)
			if build==buildId then
				buildInfo=v
				break
			end
		end
	end
	local title = buildInfo.description
	local garrisonInfo = {}

	if buildInfo then
		local dialogList = string.split(tostring(buildInfo.dialog), "|")
		local showList = string.split(tostring(buildInfo.show), "|")
		local signList = string.split(tostring(buildInfo.sign), "|")
		local percentList = string.split(tostring(buildInfo.percent), "|")
		for i,v in ipairs(dialogList) do
			local info ={}
			info.dialog=dialogList[i]
			info.show=showList[i]
			info.sign=signList[i]
			info.percent=percentList[i]
			table.insert(garrisonInfo,info)
		end

	end
	
	return garrisonInfo,buildInfo
	
end


function HeroManager.heroGarrison(id,buildingUuid,callBack)
	HeroManager.garrisonCallBack = callBack
	SoundController:call("playEffects", "ui_heroEnter_v9")
	local getCmd = HeroGarrisonCmd.create(id,buildingUuid,NEWGENERAL_GARRISON)
	getCmd:send()
end

function HeroManager.cancleGarrison(id,buildingUuid,callBack)
	HeroManager.garrisonCallBack = callBack
	SoundController:call("playEffects", "ui_heroOut_v9")
	local getCmd = HeroGarrisonCmd.create(id,buildingUuid,NEWGENERAL_CANCLEGARRISON)
	getCmd:send()
end




function HeroManager.heroGarrisonCallBack()
	if HeroManager.garrisonCallBack then
		HeroManager.garrisonCallBack()
		HeroManager.garrisonCallBack = nil
	end
end

function HeroManager.jumpIntoPropertyXL(  )
	local dataList = {}
	function sortById(a,b)
        return tonumber(a.key) < tonumber(b.key)
    end
    function sortByObtain(a,b)
        return a.obtain==true and b.obtain==false
    end

    local heroList = HeroManager:getHeroInfo()
	if heroList == nil then
		return
	end

	local beforeSort = {}
	for k,v in pairs(heroList) do
		beforeSort[#beforeSort + 1] = {key = k, obtain = v.obtain}
	end
    table.sort(beforeSort,sortById)
    table.sort(beforeSort,sortByObtain)

    for i=1,#beforeSort do
    	dataList[#dataList + 1] = beforeSort[i].key
    end
	dataList[#dataList + 1] = "lock"

	local heroInfo = {}
    local heroId = nil
    for i,v in ipairs(dataList) do
    	heroInfo = heroList[v]
    	if heroInfo and heroInfo.obtain and( heroInfo.state == HeroState.Free or heroInfo.state == HeroState.Garrison or heroInfo.state == HeroState.March )then
    		heroId = v
    	end 
    end
	if heroId then
		local lua_path = "game.hero.NewUI_v2.HeroMainView"
        package.loaded[lua_path] = nil
        local view = require(lua_path):create(heroId,dataList,false)
        PopupViewController:addPopupInView(view)

		package.loaded["game.hero.NewUI.NewHeroXLView"] = nil
        local HeroPropertyXLPanel = require("game.hero.NewUI.NewHeroXLView")
        local dataTbl = {}
		dataTbl.heroId = heroId
        propertyPanel = HeroPropertyXLPanel:create(dataTbl)
	    PopupViewController:addPopupInView(propertyPanel)
    else 
		local lua_path = "game.hero.NewUI_v2.HeroListView"
		local view = Drequire(lua_path):create(1)
		PopupViewController:call("addPopupInView", view)
	end
end

function HeroManager.getHeroType(heroId)
	local heroType = 0
	if HeroManager.HeroInfo and HeroManager.HeroInfo[heroId] then
		heroType = tonumber(HeroManager.HeroInfo[heroId].type) or 0
	end

	return heroType
end

function HeroManager.createHeroBody(heroId, height, bePic, noSkin)
	local spriteHero = nil
	
	--【Awen】英雄换装
	if (not noSkin) then
		local _skinId = require("game.hero.HeroSkinManager").getInstance():getEquipSkin(heroId)
		if _skinId then
			local hero_spine = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", _skinId, "hero_spine")
			if hero_spine and hero_spine ~= "" then
				local spine = splitString(hero_spine, "|")
				local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
				local skin_json = rootPath..tostring(spine[1])..".json"
				local skin_file = rootPath..tostring(spine[2])..".atlas"
				local scale = spine[5] and atoi(spine[5]) or 1
				if cc.FileUtils:getInstance():isFileExist(skin_json) then
					local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
					if animationObj then
						animationObj:setAnimation(0, "animation", true)
						animationObj:setContentSize(cc.size(640, 1136))
						animationObj:setScale(scale)
						spriteHero = animationObj
					end
				end
			else
				CCLoadSprite:call("loadDynamicResourceByName", string.format("hero_skin_%s", heroId))
				local _hero = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", _skinId, "hero")
				-- spriteHero = CCLoadSprite:createSprite(string.format("%s.png", _hero))
				local heroBodyName = SpecialDynamicResController:call("getInstance"):call("getSpecialImage", _hero)
				spriteHero = CCLoadSprite:createSprite(string.format("%s.png", heroBodyName))
				if spriteHero then
					spriteHero:setAnchorPoint(cc.p(0.5, 0))
				end
			end
		end
	end
    if (not bePic) and (not spriteHero) then
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_file = rootPath.."sk_hero_spine_"..heroId..".atlas"
        local skin_json = rootPath.."hero_spine_"..heroId..".json"
        if cc.FileUtils:getInstance():isFileExist(skin_json) then
            local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if animationObj then
                animationObj:setAnimation(0, "dj", true)
                animationObj:setContentSize(cc.size(99999, 1136))
                if "53503" == heroId then 				--这个英雄的spine比其他小,特殊处理
                	animationObj:setContentSize(cc.size(99999, 800))
                end
                spriteHero = animationObj
            end
        end
    end

	if not spriteHero then
		local imageName = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",heroId, "body")
        local heroBodyName = string.format("%s.png", imageName)
        local pic_path = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",heroId, "pic_body")
		CCLoadSprite:call("loadDynamicResourceByName", pic_path)
		CCLoadSprite:call("loadDynamicResourceByName", string.format("%s_face", pic_path))

		local heroBodyName = SpecialDynamicResController:call("getInstance"):call("getSpecialImage", imageName)..".png"
        spriteHero = getSafeSprite(heroBodyName, "civilization_hero_china.png")
        spriteHero:setAnchorPoint(cc.p(0.5, 0))
    end
    if height and spriteHero then
        -- 固定英雄高度为700
        local heroHeight = spriteHero:getContentSize().height 
        if heroHeight <= 512 then
        	heroHeight = 500
        end
        spriteHero:setScale((height)/heroHeight)
    end
    return spriteHero
end

--[[ 
* 获取英雄头像 --默认获取的当前时装头像
* heroId --英雄id
* skinId --指定时装id
* isUseClassicPic 是否使用经典头像
--]]
function HeroManager.getHeroHeadPicName(heroId, skinId, isUseClassicPic)
	CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")

	local heroHeadPic = ""
	local heroPicCfg = CCCommonUtilsForLua:getPropById(tostring(heroId), "pic")
	local _headPicName = string.format("%s.png", heroPicCfg)
	if isUseClassicPic then --使用经典
        heroHeadPic = _headPicName
    end
	if string.isNilOrEmpty(skinId) == false and skinId ~= "-1" then --使用指定英雄时装
        local heroHeadSkinPic = string.format("%s_%s.png", heroPicCfg, skinId)
        local cf = CCLoadSprite:call("getSF",heroHeadSkinPic)
        if cf ~= nil then
            heroHeadPic = heroHeadSkinPic
		else
			heroHeadPic = _headPicName
        end
    end
	if string.isNilOrEmpty(heroHeadPic) and CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng") then --使用英雄时装
		--【Awen】英雄换装
		local _heroSkinManager = require("game.hero.HeroSkinManager").getInstance()
		if _heroSkinManager:hasEquipSkin(heroId) then
			heroHeadPic = string.format("%s_%s.png", heroPicCfg, _heroSkinManager:getEquipSkin(heroId))
		else
			heroHeadPic = _headPicName
		end
	end
	local cf = CCLoadSprite:call("getSF",heroHeadPic)
    if cf == nil then
        heroHeadPic = "hero_head_1.png"
    end
	
	return heroHeadPic
end

function HeroManager.createHeroHead(heroId, skinId, isUseClassicPic)
	local heroHeadPic = HeroManager.getHeroHeadPicName(heroId, skinId, isUseClassicPic)
    local spr = CCLoadSprite:createSprite(heroHeadPic)
    spr:setAnchorPoint(cc.p(0.5, 0))
    return spr
end

function HeroManager.onUseAddResSkill(heroId, skillId, resType)
	HeroManager.saveUseSkillHero = heroId
	HeroManager.saveUseSkillId = skillId
	HeroManager.saveUseSkillResType = resType
	-- 0 木 1 银 2 铁 3粮
	WorldController:call("getInstance"):setProperty("openAddResourceType", resType)
	PopupViewController:call("forceClearAll", true)
	local idx = WorldController:call("getIndexByPoint", WorldController:call("getInstance"):getProperty("selfPoint"))
    if SceneController:call("getCurrentSceneId") == 11 then
        local point = WorldController:call("getPointByIndex", tonumber(idx))
        WorldMapView:call("gotoTilePoint", point, true)
    else
        SceneController:call("gotoScene", 11, false, true, tonumber(idx))
    end
end

function HeroManager.onUseAddMonsterSkill(heroId, skillId)
	HeroManager.saveUseSkillHero = heroId
	HeroManager.saveUseSkillId = skillId

	local para = CCCommonUtilsForLua:call("getPropByIdGroup", "general_skill", skillId, "para1")
	local solts = splitString(para, ";")
	local monsterId = #solts > 0 and solts[1] or ""
	WorldController:call("getInstance"):setProperty("realAddMonsterId", monsterId)

	PopupViewController:call("forceClearAll", true)
	local idx = WorldController:call("getIndexByPoint", WorldController:call("getInstance"):getProperty("selfPoint"))
    if SceneController:call("getCurrentSceneId") == 11 then
        local point = WorldController:call("getPointByIndex", tonumber(idx))
        WorldMapView:call("gotoTilePoint", point, true)
    else
        SceneController:call("gotoScene", 11, false, true, tonumber(idx))
    end
end

function HeroManager.useHeroSkillBySaveData(dict)
	local tbl = dictToLuaTable(dict)
	local resType = 0
	if HeroManager.saveUseSkillResType == 5 then
		resType = math.random(1, 2) == 1 and 0 or 2
	else
		resType = math.random(1, 2) == 1 and 1 or 3
	end
	
	local UseSkillCmd = HeroUseSkillCmd.create(HeroManager.saveUseSkillHero, HeroManager.saveUseSkillId, tbl.points, resType)
	UseSkillCmd:send()
end

function HeroManager.startPutMonster(data)
	if data.pointId then
		local UseSkillCmd = HeroUseSkillCmd.create3(HeroManager.saveUseSkillHero, HeroManager.saveUseSkillId, atoi(data.pointId))
		UseSkillCmd:send()
	end
end

function HeroManager.escortThreaten(...)
	local UseSkillCmd = HeroUseSkillCmd.create4(...)
	UseSkillCmd:send()
end

function HeroManager.startTupo( heroId )
	local cmd = HeroBreachCmd.new(heroId)
	cmd:send()
end

function HeroManager.startUpStar( heroId )
	-- body
	local cmd = HeroUpStarCmd.new(heroId)
	cmd:send()
end

function HeroManager.startUpBaseSkill( skillId , itemId)
	-- body
	local heroId = CCCommonUtilsForLua:call("getPropById", skillId, "general")
	local cmd = HeroSkillUpLevel.new(heroId, skillId, itemId)
	cmd:send()
end

function HeroManager.getActiveSkillInfoById(id)
	if nil == id then
		return nil
	end
	id = tostring(id)
	return NewHeroActiveSkillInfo.new(id)
end

-- 获取所有的主动技能id
function HeroManager.getAllActiveSkillIds(  )
	if HeroManager.allSkillIds == nil then
		HeroManager.allSkillIds = {}
		local skillInfoData = CCCommonUtilsForLua:getGroupByKey("general_skill")
		for k,v in pairs(skillInfoData) do
			local skillType = atoi(v.type)
			if skillType ~= 0 and skillType ~= 2 then
				local heroInfo = HeroManager.getHeroInfoById(v.general)
				if heroInfo and atoi(v.learn_lv) <= atoi(heroInfo:getMaxLevel()) then
					HeroManager.allSkillIds[k] = v
				end
			end
		end
	end
	local tmp_data = HeroManager.allSkillIds

	local skillTable = HeroManager.getHeroSkillInfo()
    local delete_ids = {}

    for k,v in pairs(tmp_data) do
		local delete_high_ids = {}
    	if v and v.replace then
			local heroTalentInfo = HeroManager.getHeroTalentInfo(v.general)
    		local tbl = string.split(v.replace, ";")
    		for _,id in ipairs(tbl) do
				if skillTable and skillTable[id] and heroTalentInfo and heroTalentInfo[id] then
    				-- 如果高级技能存在，且已经学会,丢弃自己
    				delete_ids[k] = true
    			else
    				-- 如果高级技能没学会，则丢弃高级技能
    				delete_ids[id] = true
					table.insert(delete_high_ids, id)
    			end
    		end
    	end

    	-- -- 传承开启且完成传承，用传承技能变成被动技能，删除主动技能
	    if CCCommonUtilsForLua:isFunOpenByKey("hero_talent_skill_inheritance") then 
	    	if v then 
				local newSkillId = HeroManager.getInheritSkillId(v.general, k)
				if k ~= newSkillId then 
					delete_ids[k] = true

					-- 没有传承技能的高级技能显示一个出来
					for _, v_h in ipairs(delete_high_ids) do
						local new_high_id = HeroManager.getInheritSkillId(v.general, v_h)
						if new_high_id == v_h then
							delete_ids[v_h] = false
							break
						end
					end
				end
			end
	    end
    end

    local ret = {}
    for k,v in pairs(tmp_data) do
    	if v and delete_ids[k] ~= true then
    		ret[#ret + 1] = k
    	end
    end

    table.sort(ret, function ( id1, id2 )
    	local obtain1 = 0
    	local obtain2 = 0

    	if skillTable and skillTable[id1] then
    		obtain1 = 1
    	end
    	if skillTable and skillTable[id2] then
    		obtain2 = 1
    	end

    	return obtain1 > obtain2
	end)
	
    return ret
end

function HeroManager.loadDynamicHeroResource()
	if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
		CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
	end
end

function HeroManager:getOfficeNumByOfficeId( officeId )
	local officeNum = 0
    local officeInfo = HeroManager:getHeroOfficeInfo()
	if officeInfo then
		for k,v in pairs(officeInfo) do
			if tonumber(v.id) == tonumber(officeId) and v.pos_num then
				officeNum = tonumber(v.pos_num)
				break
			end
		end
	end
    return officeNum
end

function HeroManager:getOfficeOccupyNumByOfficeId( officeId )
    local garrisonNum = 0
    local officeInfo = HeroManager:getHeroOfficeInfo()
	if officeInfo then
		for k,v in pairs(officeInfo) do
			if tonumber(v.id) == tonumber(officeId) then
				for i=1,#v.heroOrderList do
					if v.heroOrderList[i] and v.heroOrderList[i] ~= "" then
				        garrisonNum = garrisonNum + 1
				    end
				end
				break

			    -- if v.master and v.master ~= "" then
			    --     garrisonNum = garrisonNum + 1
			    -- end
			    -- if v.adjutant and v.adjutant ~= "" then
			    --     garrisonNum = garrisonNum + 1
			    -- end
			    -- if v.executive and v.executive ~= "" then
			    --     garrisonNum = garrisonNum + 1
			    -- end
			end
		end
	end
    return garrisonNum
end

--[[
	获取某一官职的已解锁职位的数量
]]
function HeroManager:getOfficeUnlockPosNumByOfficeId( officeId )
	if not (self.unLockPosNum and self.unLockPosNum[officeId]) then
		HeroManager:updateOfficeUnlockPosNum()
	end

	return self.unLockPosNum[officeId]
end

--[[
	更新所有官职的解锁职位数量
]]
function HeroManager:updateOfficeUnlockPosNum()
	self.unLockPosNum = {}

    local officeInfo = HeroManager:getHeroOfficeInfo()
	if officeInfo then
		for k, singleData in pairs(officeInfo) do
			local unlockNum = 0
		    if singleData.pos_unlock then 
		        local unLockTbl = string.split(singleData.pos_unlock , "|")--="1;0;0|2;1;15|3;2;20"
		        local tmpSubTypes = {}
		        local bOpen = CCCommonUtilsForLua:isFunOpenByKey("new_general_office")
		        if singleData.subType then -- subType是后加的配置，可能没有，默认0全部显示
		            tmpSubTypes = string.split(singleData.subType, '|')
		        end
		        if unLockTbl and #unLockTbl > 0 then
		            for k,v in pairs(unLockTbl) do
		            	if not (bOpen==false and tmpSubTypes[k] and tmpSubTypes[k] ~="0") then
			                local dialogTbl = string.split(v , ";")--=2;1;15
			                if dialogTbl and #dialogTbl == 3 and dialogTbl[1] and dialogTbl[2] and dialogTbl[3] then
		                        -- 1--城堡等级
		                        -- 2--文明等级
		                        -- 3--领主等级
		                        if tonumber(dialogTbl[2]) == 1 then
		                            local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
		                            mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
		                            if mainCityLv >= tonumber(dialogTbl[3]) then
		                            	unlockNum = unlockNum + 1
		                            end
		                        elseif tonumber(dialogTbl[2]) == 2 then
		                            local curPrestige = CivilizationController:getCivilizationPrestige()
		                            local curCivType = CivilizationController:getCivilizationType()
		                            if curCivType ~= 0 and curCivType > 0 then
		                                local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
		                                if level >= tonumber(dialogTbl[3]) then
		                                	unlockNum = unlockNum + 1
		                                end
		                            end
		                        elseif tonumber(dialogTbl[2]) == 3 then
		                            local playerInfo = globalData:getProperty("playerInfo")
		                            local level = playerInfo:getProperty("level")
		                            if level >= tonumber(dialogTbl[3]) then
										unlockNum = unlockNum + 1
		                            end
		                        else
		                        	unlockNum = unlockNum + 1
		                        end
			                end
			            end
		            end
		        end
		    end

		    self.unLockPosNum[singleData.id] = unlockNum
		end
	end
end

function HeroManager:getLabelHeightByOfficeId(infoData)  -- effectData, effectNum)
	if table.isNilOrEmpty(infoData) then
        return 0
    end
	local labelAddHeight = 0
	if not infoData.effectNum then
		local tbl = HeroManager:getLabelData(1, infoData.id)
		infoData.effectNum = #tbl
	end
	labelAddHeight = math.max((infoData.effectNum - 2.5) , 0) * 22
	return labelAddHeight
end

-- 原来的英雄官职初始化函数，已废弃
function HeroManager:initHeroOfficeInfo(  )
	-- local general_official_new = isFunOpenByKey('general_official_new')
	-- if general_official_new then
	-- 	self:initHeroOfficeInfoNew()
	--	return
	-- end

	local officeInfo = {}	
	local xmlData = CCCommonUtilsForLua:getGroupByKey("general_official")
	local bOpen = isFunOpenByKey('general_official_show')
	local effectList = {}
	for k,v in pairs(xmlData) do
		--判断官职生效
		--[[
		show_function=1
		function_on.xml
		新加开关,general_official_show控制显示的服务器
		]]
		if v.show_function and v.show_function == '1' and (not bOpen) then
			--不生效
		else
	    	v.master = ""
	    	v.adjutant = ""
	    	v.executive = ""
	    	v.occupyNum = 0

	    	v.unlockPersonTbl = string.split(v.unlock_person_num , "|") or {}
	    	v.effectShowTbl = {}
	    	local effectStr = v.effect_show
	    	v.heroOrderList = {}
	    	local heroNum = tonumber(v.pos_num)
	    	for j=1,heroNum do
	    		v.heroOrderList[j]=""
	    	end
	    	local tempShowEffectTbl = string.split(effectStr, "|") -- "761;131|764;131|763;131|762;131|66|66|66|66|453|73" 
	    	if #v.unlockPersonTbl == #tempShowEffectTbl then
		    	for b,d in pairs(tempShowEffectTbl) do
		    		local showEffectSmallTbl = string.split(d, ";") -- "761;131"
		    		table.insert(v.effectShowTbl , showEffectSmallTbl)

		    		-- 构建效果索引
		    		for i, effectId in pairs(showEffectSmallTbl) do
			    		local effectKey = tonumber(effectId)
			    		if effectKey then
			    			local tbl = effectList[effectKey] or {}
			    			tbl[#tbl + 1] = {officeInfo = v, unlock_person_num = tonumber(v.unlockPersonTbl[b]) }
			    			effectList[effectKey] = tbl
			    		end
			    	end

		    	end
				table.insert(officeInfo , v)
			else
				dump("HeroManager:initHeroOfficeInfo tempShowEffectTbl ~= unlockPersonTbl id:", v.id)
		    end
		end
	end
    function sortById(a,b)
        return tonumber(a.order) > tonumber(b.order)
    end
    table.sort(officeInfo,sortById)
	HeroManager.OfficeInfo = officeInfo
	HeroManager.effectList = effectList

	-- dump(HeroManager.OfficeInfo, "HeroManager.OfficeInfo is: ", 10)
	-- dump(HeroManager.effectList, "HeroManager.effectList is: ", 10)
	-- dump(officeInfo, 'HeroManager.OfficeInfo')
end

function HeroManager:parseOfficeEffect( str )
	local showEffectSmallTbl = {}
	local effectAdd = string.split(str, "+")-- "764+761;131"
	for _,e in pairs(effectAdd) do
		local effect = string.split(e, ";")
		for _, one in pairs(effect) do
			showEffectSmallTbl[#showEffectSmallTbl+1] = one
		end
	end
	return showEffectSmallTbl
end

function HeroManager:initHeroOfficeInfoNew()
	-- 官职作用号解析新的逻辑，支持+/;
	-- +官职作用号之间相加 ;官职作用号之间取最大值–
	local officeInfo = {}	
	local xmlData = CCCommonUtilsForLua:getGroupByKey("general_official")
	local bOpen = isFunOpenByKey('general_official_show')
	local effectList = {}
	for k,v in pairs(xmlData) do
		--判断官职生效
		--[[
		show_function=1
		function_on.xml
		新加开关,general_official_show控制显示的服务器
		]]
		if v.show_function and v.show_function == '1' and (not bOpen) then
			--不生效
		else
			v.master = ""
	    	v.adjutant = ""
	    	v.executive = ""
	    	v.occupyNum = 0

	    	v.unlockPersonTbl = string.split(v.unlock_person_num , "|") or {}
	    	v.effectShowTbl = {}
	    	local effectStr = v.effect_show
	    	if v.effect_show3 and v.effect_show3 ~= "" then
	    		effectStr = v.effect_show3
	    	end
	    	v.heroOrderList = {}
	    	local heroNum = tonumber(v.pos_num)
	    	for j=1,heroNum do
	    		v.heroOrderList[j]=""
	    	end
	    	local tempShowEffectTbl = string.split(effectStr, "|") -- "761;131|764;131|763;131|762;131|66|66|66|66|453|73" 
	    	if #v.unlockPersonTbl == #tempShowEffectTbl then
		    	for b,d in pairs(tempShowEffectTbl) do
		    		local showEffectSmallTbl = self:parseOfficeEffect(d) -- "764+761;131"
		    		table.insert(v.effectShowTbl , showEffectSmallTbl)

		    		-- 构建效果索引
		    		for i, effectId in pairs(showEffectSmallTbl) do
			    		local effectKey = tonumber(effectId)
			    		if effectKey then
			    			local tbl = effectList[effectKey] or {}
			    			tbl[#tbl + 1] = {officeInfo = v, unlock_person_num = tonumber(v.unlockPersonTbl[b]) }
			    			effectList[effectKey] = tbl
			    		end
			    	end

		    	end
				table.insert(officeInfo , v)
			else
				dump("HeroManager:initHeroOfficeInfo tempShowEffectTbl ~= unlockPersonTbl id:", v.id)
		    end
		end
	end
    function sortById(a,b)
        return tonumber(a.order) > tonumber(b.order)
    end
    table.sort(officeInfo,sortById)
	HeroManager.OfficeInfo = officeInfo
	HeroManager.effectList = effectList
	-- dump(HeroManager.OfficeInfo, "HeroManager.OfficeInfo");
	-- dump(HeroManager.effectList, "HeroManager.effectList")
end

function HeroManager:getHeroOfficeInfo()
	return HeroManager.OfficeInfo, HeroManager.effectList or {}
end

function HeroManager:getMyEffectValue(effectData)
    if effectData == "" then
        return 0
    end
    local general_official_new = isFunOpenByKey('general_official_new')
    if general_official_new then
    	return self:getMyEffectValueNew(effectData)
    end

    local effectList = string.split(effectData, ";")
    local effectNum=0
    for i,v in ipairs(effectList) do
        local num = CCCommonUtilsForLua:call("getEffectValueByNum", tonumber(v))
        local buildValue = FunBuildController:call("getBuildingEffectByType",tostring(v))
        effectNum=effectNum+num+buildValue
    end
    return effectNum
end

function HeroManager:getMyEffectValueNew(effectData)
	local effectNum=0
	local effectList = string.split(effectData, "+")--求和
	for i,v in ipairs(effectList) do
		local num = 0
		local list = string.split(v, ";")--求最大
		for p,q in ipairs(list) do
			local numEffect = CCCommonUtilsForLua:call("getEffectValueByNum", tonumber(q))
        	local buildValue = FunBuildController:call("getBuildingEffectByType",tostring(q))
        	local nowValue = numEffect+buildValue
        	num = math.max(num, nowValue)
		end

        effectNum=effectNum+num
    end
    return effectNum
end

function HeroManager:getLabelData( isShowOrigin , officeId )
    local labelData = {}
    local officeCellData = nil
    local officeData = HeroManager:getHeroOfficeInfo()
    for k,v in pairs(officeData) do
        if tonumber(officeId) == tonumber(v.id) then
            officeCellData = v
            break
        end
    end

    if officeCellData and officeCellData.effect_show 
	and officeCellData.effect_dec 
	and officeCellData.unlock_person_num 
	and officeCellData.effect_sign 
	and officeCellData.effect_percent 
		then
		local effectStr = officeCellData.effect_show
    	local general_official_new = isFunOpenByKey('general_official_new')
    	if general_official_new and officeCellData.effect_show3 and officeCellData.effect_show3 ~= "" then
    		effectStr = officeCellData.effect_show3
		end
        local effectTbl = string.split(effectStr, "|")
        local effectDesTbl = string.split(officeCellData.effect_dec , "|")
        local unlockPersunNumTbl = string.split(officeCellData.unlock_person_num , "|")
        local effectSignTbl = string.split(officeCellData.effect_sign , "|")
        local effectPercentTbl = string.split(officeCellData.effect_percent , "|")
        if effectTbl and effectDesTbl and unlockPersunNumTbl and effectSignTbl and effectPercentTbl then
			for i=1,#effectPercentTbl do
				if effectDesTbl[i] ~= "hide" then
					local cellData = {}
					if effectTbl[i] then
						cellData.m_effectShow = effectTbl[i]
					end
					if effectDesTbl[i] then
						cellData.effectDesc = effectDesTbl[i]
					end
					if unlockPersunNumTbl[i] then
						cellData.unlockPersonNum = unlockPersunNumTbl[i]
					end
					if effectSignTbl[i] then
						cellData.effectSign = effectSignTbl[i]
					end
					if effectPercentTbl[i] then
						cellData.effectPercent = effectPercentTbl[i]
					end
					if officeCellData.master and officeCellData.master ~= "" then
						cellData.master = officeCellData.master
					end
					if officeCellData.adjutant and officeCellData.adjutant ~= "" then
						cellData.adjutant = officeCellData.adjutant
					end
					if officeCellData.executive and officeCellData.executive ~= "" then
						cellData.executive = officeCellData.executive
					end
					cellData.heroOrderList = officeCellData.heroOrderList
					cellData.id = officeCellData.id
					cellData.isShowOrigin = isShowOrigin
					cellData.selectedHeroId = self.m_nowSelectedHeroId
					cellData.changedHeroId = self.m_nowChangedHeroId
					table.insert(labelData, cellData)
				end
            end
        end
    end
    return labelData
end

function HeroManager:refreshOfficeInfo( tbl )
    local officeInfo = HeroManager:getHeroOfficeInfo()
    if officeInfo then
        for k,v in pairs(officeInfo) do
        	v.master = ""
        	v.adjutant = ""
        	v.executive = ""
        	v.occupyNum = 0
        	for i=1,#v.heroOrderList do
        		v.heroOrderList[i] = ""
        	end
            for b,d in pairs(tbl) do
                if tonumber(d.id) == tonumber(v.id) then
                	for i=1,#v.heroOrderList do
                		if d.i then
                			v.heroOrderList[i] = d.i
                			v.occupyNum = v.occupyNum + 1
                		end
		        	end
                    if d.master then
                        v.master = d.master
                        v.heroOrderList[1] = d.master
                        v.occupyNum = v.occupyNum + 1
                    end
                    if d.adjutant then
						v.adjutant = d.adjutant
						if self:isOfficeUnlockInCurCivilization(v) then
							-- 文明声望是否满足副官位置的解锁
							v.heroOrderList[2] = d.adjutant
						end
						v.occupyNum = v.occupyNum + 1
                    end
                    if d.executive then
                        v.executive = d.executive
                        v.heroOrderList[3] = d.executive
                        v.occupyNum = v.occupyNum + 1
                    end
                    break;
                end
            end
        end
    end
    return officeInfo
end

-- 这个逻辑好诡异，怎么这都是返回0 或者nil，而且别处没有地方进行调用，估计是废函数
function HeroManager:updateHeroSkillEffect(heroId, effectId)
	local effectNum=0
    local heroEffectInfo = HeroManager.getHeroEffectInfo(tostring(heroId))
    if not heroEffectInfo or #heroEffectInfo <= 0 then
        return effectNum
    end
end

function HeroManager:updateHeroEffectList(heroId, effectData) -- 1 2 3
    local effectNum=0
    local heroEffectInfo = HeroManager.getHeroEffectInfo(tostring(heroId))
    if not heroEffectInfo or #heroEffectInfo <= 0 then
        return effectNum
    end
    local curTime = getTimeStamp()
    for k,j in ipairs(heroEffectInfo) do
        local endT = tonumber(j.endTime)
        if endT > curTime then
            if effectData==tonumber(j.effectId) then
                effectNum = effectNum + tonumber(j.effectNum)
            end
        end
    end
    return effectNum
end

function HeroManager:getHeroEffectInfoByIdNum(heroId, effectId)
    local heroEffectInfo = HeroManager.getHeroEffectTableInfo(tostring(heroId))
    if table.isNilOrEmpty(heroEffectInfo) then
        return 0
    end

    local effectData = heroEffectInfo[effectId]
    if effectData then
    	local effectNum = 0
    	local curTime = getTimeStamp()
    	for k, effect in pairs(effectData) do
	    	if effect.endTime > curTime then
				effectNum = effectNum + effect.effectNum
			else
				effectData[k] = nil
	    	end
	    end

	    return effectNum
    end

    return 0
end

function HeroManager:getHeroOfficeBuff(effectData)
	-- dump(HeroManager.heroOfficeMult, "getHeroOfficeBuff start")
	if HeroManager.heroOfficeMult1 == nil then
		return 0
	end
	effectData = atoi(effectData)
	if effectData <= 0 then
		return 0
	end
	
    local effectNum = 0
    -- 主动逻辑处理
	local curTime = getTimeStamp()
    for i, heroEffect in pairs(HeroManager.heroSkillBuff or {}) do
    	local skillEffect = heroEffect[effectData]
	    if skillEffect then
	    	for i, effect in pairs(skillEffect) do
	    		if curTime < tonumber(effect.endTime) then
					effectNum = effectNum + effect.effectNum
				else
					skillEffect[i] = nil
		    	end
	    	end
	    end
	end
	-- dump(officeData, "getHeroOfficeBuff effect 0")
	-- 为了节省运算量，就不拿开关控制了
    local effectList = HeroManager.effectList or {}
    local officeData = effectList[effectData]
    -- 此处是判断此作用号是否在英雄列表中，在才计算
    if officeData == nil then
    	return effectNum
    end
	-- dump(officeData, "getHeroOfficeBuff effect")
    for i, data in pairs(officeData) do
    	local v = data.officeInfo
    	local nums = tonumber(v.occupyNum) or 0
    	if nums > 0 and nums >= data.unlock_person_num then
            for i = 1, #v.heroOrderList do
				if v.heroOrderList[i] ~= "" then
					effectNum = effectNum + self:getHeroEffectInfoByIdNum(v.heroOrderList[i] , effectData) * HeroManager.heroOfficeMult[i]
				end
            end
            return effectNum
    	end
    end
    return effectNum
end

function HeroManager.postIsHeroUnlockInList( dict )
	local heroList = HeroManager:getHeroInfo()
	if heroList == nil then
		return ;
	end
	for k,v in pairs(heroList) do
		if not v.obtain then
            local noCiv = true  -- 没有文明
            if CivilizationController:getFunOpen() then
                -- 未获取的，且存在文明条件的
                local faction = tonumber(v.faction) or 0
                if faction ~= 0 then
                    noCiv = false	
                    local curCivType = CivilizationController:getCivilizationType()  -- 当前文明类型
                    if faction == curCivType then
                    	local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()  -- 当前文明等级
                    	local needLevel = tonumber(v.reputation_level) or 1
                    	if curLevel >= needLevel then
                            -- 已达成
                            dict:setObject(CCString:create("1"), "unlock")
	            			return
                        end
                    end		
                end
            end
            if noCiv then
				local heroNeedPieces = string.split(tostring(v.need_pieces), ";")
	            local totalNum = heroNeedPieces[2]

	            local itemInfo = ToolController:call("getToolInfoForLua", tonumber(heroNeedPieces[1]))
	            local haveNum = 0
	            if itemInfo ~= nil then
	                haveNum = itemInfo:call("getCNT")
	            end
	            if tonumber(haveNum) >= tonumber(totalNum) then
	            	dict:setObject(CCString:create("1"), "unlock")
	            	return
	            end
	        end
		end

		if CCCommonUtilsForLua:call("isFunOpenByKey", "hero_awaken") 
		and v.obtain then
			local canAwake = HeroManager.isHeroCanAwake(k)
			if canAwake then
				dict:setObject(CCString:create("1"), "unlock")
				return
			end
		end
	end
end

function HeroManager.isUnlockHero( )
	local heroList = HeroManager:getHeroInfo()
	for k,v in pairs(heroList) do
		if not v.obtain then
            local noCiv = true  -- 没有文明
            if CivilizationController:getFunOpen() then
                -- 未获取的，且存在文明条件的
                local faction = tonumber(v.faction) or 0
                if faction ~= 0 then
                    noCiv = false	
                    local curCivType = CivilizationController:getCivilizationType()  -- 当前文明类型
                    if faction == curCivType then
                    	local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()  -- 当前文明等级
                    	local needLevel = tonumber(v.reputation_level) or 1
                    	if curLevel >= needLevel then
                            -- 已达成
	            			return true
                        end
                    end		
                end
            end
            if noCiv then
				local heroNeedPieces = string.split(tostring(v.need_pieces), ";")
	            local totalNum = heroNeedPieces[2]

	            local itemInfo = ToolController:call("getToolInfoForLua", tonumber(heroNeedPieces[1]))
	            local haveNum = 0
	            if itemInfo ~= nil then
	                haveNum = itemInfo:call("getCNT")
	            end
	            if tonumber(haveNum) >= tonumber(totalNum) then
	            	return true
	            end
	        end
		end
	end
end

-- 判断官职在当前文明声望等级下是否解锁
function  HeroManager:isOfficeUnlockInCurCivilization(officeInfo)
	local isUnlock = true
	if officeInfo.pos_unlock then
		local unLockTbl = string.split(officeInfo.pos_unlock , "|")--="1;0;0|2;1;15|3;2;20"
		if unLockTbl and #unLockTbl > 0 then
			for k,v in pairs(unLockTbl) do
			    local dialogTbl = string.split(v , ";")--=2;1;15
			    if dialogTbl and #dialogTbl == 3 then
				if tonumber(dialogTbl[1]) == 2 then -- 2--副官位置
					if tonumber(dialogTbl[2]) == 2 then -- 2--文明等级
						local curPrestige = CivilizationController:getCivilizationPrestige()
						local curCivType = CivilizationController:getCivilizationType()
						if curCivType ~= 0 and curCivType > 0 then
							
						    local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
						    if level < tonumber(dialogTbl[3]) then
							isUnlock = false
						    end
						end
					end 
				end
			    end
			end
		end
	end
	return isUnlock
end

-- 获得英雄碎片对应的英雄id
function HeroManager:getHeroIdByPieceId(itemId)
	if not HeroManager.pieceHeroMap then
		HeroManager.pieceHeroMap = {}
		local map = HeroManager.pieceHeroMap
		local heroInfos = HeroManager.getHeroInfo()
		for heroId, info in pairs(heroInfos) do
			if info.need_pieces then
				local heroNeedPieces = string.split(tostring(info.need_pieces), ";")
				map[heroNeedPieces[1]] = heroId
			end
		end
	end

	return HeroManager.pieceHeroMap[itemId]
end

-- 获得英雄碎片对应的英雄id
function HeroManager:getHeroIdByXMLPieceId(itemId)
	local xmlData = CCCommonUtilsForLua:getGroupByKey('general_base')
	local heroId = ""
	for i, v in pairs(xmlData) do
		local heroNeedPieces = string.split(tostring(v.need_pieces), ";")
		if heroNeedPieces[1] == itemId then
			heroId = v.id
		end
	end
	return heroId
end


--镖车助力
function HeroManager.isHeroObtainSkill(heroId, skillId)
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	
	if not heroInfo then return false end
	if not heroInfo.obtain then return false end

	local baseData = heroInfo:getAllBaseSkillInfo()
	for _, skill in ipairs(baseData) do
		if skill.id == skillId and skill:isObtain() then
			return true
		end
	end
	
	return false
end

function HeroManager.isSkillInCd(heroId, skillId)
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	
	if not heroInfo then return false end
	if not heroInfo.obtain then return false end

	local activeSkill = HeroManager.getActiveSkillInfoById(skillId)
	if activeSkill and activeSkill:isInCD() then
		return true
	end
	
	return false
end

--获取英雄官职ID 没有返“”
function HeroManager.getHeroOfficeId(heroId)
	local officeInfo = HeroManager:getHeroOfficeInfo()
	if officeInfo then
		for k, v in pairs(officeInfo) do
			for i = 1, #v.heroOrderList do
				if v.heroOrderList[i] and v.heroOrderList[i] == tostring(heroId) then
					return v.id
				end
			end
		end
	end

	return ""
end

function HeroManager.checkNextSkillSwitch()
	NEXT_SKILL_SWITCH = CCCommonUtilsForLua:isFunOpenByKey("next_skill_swtich")
end

function HeroManager.getHeroBgFrame(heroPicBg)
	local pf = CCLoadSprite:call("getSF",heroPicBg)
	if pf == nil then
		CCLoadSprite:call("loadDynamicResourceByName", "newHeroBg_face")
		CCLoadSprite:call("loadDynamicResourceByName", "newHeroBg_1_face")
		CCLoadSprite:call("loadDynamicResourceByName", "newHeroBg_2_face")
		pf = CCLoadSprite:call("getSF",heroPicBg)
	end
	return pf
end

function HeroManager.initHeroAwakeConfig()
    if not table.isNilOrEmpty(HeroManager.m_awakeConfigMap) then
        return
    end

    HeroManager.m_awakeConfigMap = {}
    local awakeConfigs = CCCommonUtilsForLua:getGroupByKey("general_awake")
    local benefitConfigs = CCCommonUtilsForLua:getGroupByKey("general_awake_benefit")
    for key, config in pairs(awakeConfigs) do
        -- <ItemSpec id="40919001" general_id="53593" awake_level="0" condition_level="35" awake_benefit_desc="40962001|40962002|40962004" cost_item="210090;10"
        --      awake_item="210090" awake_skin="181505" awake_spine="hero_spine_53592_181506|sk_hero_spine_53592_181506|320|40|1.05"/>
        local heroId = config.general_id
        if not HeroManager.m_awakeConfigMap[heroId] then
            HeroManager.m_awakeConfigMap[heroId] = {}
        end

        config.awake_level = atoi(config.awake_level)
        local benefitVec = string.split(config.awake_benefit_desc, "|")
        config.benefits = {}
        for _, benefitId in ipairs(benefitVec) do
            -- <ItemSpec id="40962001" icon="science_mil_a_7" dialog="10010075" para1="10"/>
            local temp = benefitConfigs[benefitId]
            if temp then
                temp.id = atoi(temp.id)
                if temp.para and temp.para ~= "" then
                    local params = string.split(temp.para)
                    temp.desc = getLang(temp.dialog, unpack(params))
                else
                    temp.desc = getLang(temp.dialog)
                end
                
                table.insert(config.benefits, temp)
            end
        end

        config.condition_level = atoi(config.condition_level)
        config.awake_item = atoi(config.awake_item)
        config.costItems = {}
        local costs = string.split(config.cost_item, "|")
        for _, itemStr in ipairs(costs) do
            local temp = string.split(itemStr, ";")
            table.insert(config.costItems, {
                itemId = atoi(temp[1]),
                count  = atoi(temp[2]),
            })
        end

        table.sort(config.benefits, function (left, right)
            return left.id < right.id
        end)

        if config.awake_spine and config.awake_spine ~= "" then
            local spineInfo = string.split(config.awake_spine, "|")
            config.posX = atoi(spineInfo[3])
            config.posY = atoi(spineInfo[4])
            config.scale = tonumber(spineInfo[5]) or 1
        else
            config.posX = 0
            config.posY = 0
            config.scale = 1
        end

        HeroManager.m_awakeConfigMap[heroId][config.awake_level] = config
    end
end

-- 觉醒配置
function HeroManager.getHeroAwakeConfig(heroId, awakeLevel)
    if HeroManager.m_awakeConfigMap and HeroManager.m_awakeConfigMap[heroId] then
        return HeroManager.m_awakeConfigMap[heroId][awakeLevel]
    end
end

function HeroManager.updateAwakeLevel(heroId, newLevel)
    local data = HeroManager.getHeroInfoById(heroId)
    if data ~= nil then
        data.awakeLevel = newLevel
    end
end

function HeroManager.createHeroHeadAwake(heroId, awakeLevel)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    --【Awen】英雄换装
    local awakeSkin = nil
    if awakeLevel and awakeLevel > HeroAwakeLevel.LV_NONE then
        local awakeConfig = HeroManager.getHeroAwakeConfig(heroId, awakeLevel)
        awakeSkin = awakeConfig and awakeConfig.awake_skin
    end
	local heroHeadPic = HeroManager.getHeroHeadPicName(heroId, awakeSkin)
    local spr = CCLoadSprite:createSprite(heroHeadPic)
    spr:setAnchorPoint(cc.p(0.5, 0))
    return spr
end

-- 觉醒头像框配置
function HeroManager.initHeroAwakeHeadFrame()   -- type = 1 长方框; type = 2 正方框（战报）
    HeroManager.m_awakeHeadFrameMap = {}  -- <awakeLevel, <type, name>>
    --  k1="hero_awake_frame0;hero_awake_frame0_1|hero_awake_frame1;hero_awake_frame1_1|hero_awake_frame2;hero_awake_frame2_1"
    local headFrameArr = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "hero_awaken", "k1"), "|")
    for index, str in ipairs(headFrameArr) do
        local level = index - 1
        if not HeroManager.m_awakeHeadFrameMap[level] then
            HeroManager.m_awakeHeadFrameMap[level] = {}
        end

        local nameArr = splitString(str, ";")
        for type, name in ipairs(nameArr) do
            HeroManager.m_awakeHeadFrameMap[level][type] = name
        end
    end
end

-- 获取觉醒头像框名
function HeroManager.getHeroAwakeHeadFrame(awakeLevel, type)    -- type = 1 长方框; type = 2 正方框（战报）
    local typeMap = HeroManager.m_awakeHeadFrameMap[awakeLevel]
    if typeMap and typeMap[type]then
        return typeMap[type] .. ".png"
    end
end

-- 天赋是否满足觉醒条件
function HeroManager.isTalentSatisfiedAwakenLevel(skillId, heroId)
	local condition_awaken_level = CCCommonUtilsForLua:getPropByIdGroup("general_skill", skillId, "condition_awaken_level")
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	local awakeLevel = heroInfo and heroInfo.awakeLevel or -1
	return string.isNilOrEmpty(condition_awaken_level) or awakeLevel >= atoi(condition_awaken_level)
end

-- 天赋传承获取新的天赋技能ID
function HeroManager.getInheritSkillId(heroId,skillId)
	local newSkillId = skillId
	if CCCommonUtilsForLua:isFunOpenByKey("hero_talent_skill_inheritance") then
        local inheritSkill = HeroManager.getHeroInheritSkillInfo(heroId)
        if not table.isNilOrEmpty(inheritSkill) 
        and inheritSkill[skillId] 
        and atoi(inheritSkill[skillId].level) == 1 then
            newSkillId = inheritSkill[skillId].new_skill_id
        end
    end
    return newSkillId
end

function HeroManager.getInheritSkillXmlData()
	HeroManager.inheritSkillConfig = {}
	local xmlData = CCCommonUtilsForLua:getGroupByKey("general_skill_inherit")
	for k, v in pairs(xmlData or {}) do
		HeroManager.inheritSkillConfig[v.skill_id] = v
	end
end

function HeroManager.getInheritSkillConfig(skillId)
	if table.isNilOrEmpty(HeroManager.inheritSkillConfig) then 
		HeroManager.getInheritSkillXmlData()
	end
	return HeroManager.inheritSkillConfig[skillId]
end

function HeroManager.reqInheritSkill(heroId, skillId, num)
	local  requestParam = {
		{"generalId",CCInteger:create(atoi(heroId))},
		{"skillId",CCString:create(tostring(skillId))},
		{"num",CCInteger:create(atoi(num))},
	}
	utils.requestServer('newGeneralSkillInherit.inherit', requestParam, nil, function ( tbl )
		-- dump( tbl, 'newGeneralSkillInherit.inherit,,,' , 10)
		if tbl.progress and tbl.level then 
			local tmp = clone(HeroManager.inheritSkillConfig[skillId])
			tmp.progress = tbl.progress
			tmp.level = tbl.level
			if table.isNilOrEmpty(HeroManager.InheritSkillInfo[heroId]) then
				HeroManager.InheritSkillInfo[heroId] = {}
			end
			HeroManager.InheritSkillInfo[heroId][skillId] = tmp
			postNotification("MsgHeroSkillInherit")
		end
	end )
end

function HeroManager.isHeroCanAwake(heroId)
	local canAwake = false
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	local awakeLevel = heroInfo and heroInfo.awakeLevel or -1
	if heroInfo.state ~= HeroState.Captured 
	and heroInfo.state ~= HeroState.Dead then
		local awakeConfig = HeroManager.getHeroAwakeConfig(heroId, awakeLevel+1)
		if awakeConfig and awakeConfig.show == "1" and tonumber(heroInfo.level)  >= tonumber(awakeConfig.condition_level)  then
			local itemEnough = true
			for index, costItem in ipairs(awakeConfig.costItems) do
				local tinfo = ToolController:call("getToolInfoForLua", costItem.itemId)
				if tinfo then
					local curCount = tinfo:call("getCNT")
					itemEnough = itemEnough and costItem.count <= curCount
				end
			end
			canAwake = itemEnough
		end
	end
	return canAwake
end

function HeroManager.getAwakeMaxLevel(heroId)
	local awakeLevel = HeroAwakeLevel.LV_NONE
	for k=HeroAwakeLevel.LV_0, HeroAwakeLevel.LV_2 do
		if HeroManager.getHeroAwakeConfig(heroId, k) then
			awakeLevel = k
		end
	end
    return awakeLevel
end

function HeroManager.getSkinsEffect(heroId)
	if HeroManager.HeroInfo == nil then
		return nil
	end
	local tt = HeroManager.HeroInfo[heroId]
	if tt == nil then
		return nil
	end

	return tt.skinsEffect or {}
end

function HeroManager.updateSkinEffect(heroId, effects)
	if HeroManager.HeroInfo == nil then
		return nil
	end
	local tt = HeroManager.HeroInfo[heroId]
	if tt == nil then
		return nil
	end

	if string.isNilOrEmpty(effects) == false then
		tt.skinsEffect = {}
		for i,v in ipairs(string.split(effects, ";") or {}) do
			tt.skinsEffect[v] = true
		end
	end
end

--重置技能
function HeroManager.resetSkill(heroId)
	local data = CCCommonUtilsForLua:getGroupByKey("general_skill")
	local skillTable = HeroManager.getHeroSkillInfo()
	for k,v in pairs(data) do
		local skillType = 0
    	if v.type ~= nil then
    		skillType = tonumber(v.type)
    	end
    	if skillType ~= 0 and skillType ~= 2 and v.general == heroId then
	    	skillTable[k] = nil
		end 		
  	end

end 
function HeroManager.showGetHeroMethodViewByHeroId(herorId)
	if not herorId then
		return
	end
    herorId = type(herorId) == "string" and herorId or tostring(herorId)
    local need_pieces = CCCommonUtilsForLua:getPropByIdGroup("general_base",herorId, "need_pieces")
    if string.isNilOrEmpty(need_pieces) then
        return
    end

    local str_arr = string.split(need_pieces, ";")
    if table.isNilOrEmpty(str_arr) or #str_arr < 2 then
        return
    end

    local piceId = str_arr[1]

    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:addPopupView(ItemGetMethodView:create(piceId, herorId))
end

local HERO_BG = {
    "BG_yingxiongpinzhibeiban_bai.png",
    "BG_yingxiongpinzhibeiban_cheng.png",
    "BG_yingxiongpinzhibeiban_lv.png",
    "BG_yingxiongpinzhibeiban_lan.png",
    "BG_yingxiongpinzhibeiban_zi.png",
    "BG_yingxiongpinzhibeiban_jin.png",
}
-- 获取英雄品质背景图
function HeroManager.getHeroColorBgByType(heroType)
	return HERO_BG[atoi(heroType) + 1]
end

-- 获取英雄子类型图
function HeroManager.getHeroSubTypePic(subtype)
	return HERO_SUBTYPE[atoi(subtype)+1]
end

return HeroManager