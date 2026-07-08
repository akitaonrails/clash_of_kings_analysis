--[[
	英雄图鉴
	2018.5.2	Awen
 ]]--

HeroBuffManager = HeroBuffManager or {}

--------------------------- 获取数据 ---------------------------
local HeroBuffGetEffectCmd = class("HeroBuffGetEffectCmd", LuaCommandBase)
function HeroBuffGetEffectCmd.create(callBack)
	-- Dprint("HeroBuffGetEffectCmd.create+++")
    local ret = HeroBuffGetEffectCmd.new()
    ret.callBack = callBack
    ret:initWithName("hero.introduction")
    return ret
end

function HeroBuffGetEffectCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict,false)
	-- dump(tbl, "HeroBuffGetEffectCmd:handleReceive")
    if type(tbl) == "boolean" then
        return tbl
    end

    if self.callBack then
    	self.callBack(tbl)
    end
    
    return true
end

--------------------------- HeroBuffManager ---------------------------
function HeroBuffManager:getEffectValueByNum( num )
	if self.effectTable then
		local value = self.effectTable[tostring(num)] or 0
		return value
	end

	return 0
end

function HeroBuffManager:getEffectValue(  )
	local function callBack(tbl)
		if tbl then
			self.effectTable = tbl.skills or {}
			local luaEffectCtr = DataController.LuaEffectController
			luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.HeroDress,self.effectTable)
		end
	end

	local cmd = HeroBuffGetEffectCmd.create(callBack)
	cmd:send()
end

function HeroBuffManager:init(  )
	Dprint('HeroBuffManager:init')

	self.xmlData = nil
	if self.xmlData == nil then
		local data = CCCommonUtilsForLua:getGroupByKey("hero_buff")
		self.xmlData = {}
		for k,v in pairs(data) do
			if v.skill_dialog then
				self.xmlData[#self.xmlData + 1] = {exp=v.exp, level=v.level, skill_dialog=v.skill_dialog}
			end
		end
		table.sort( self.xmlData, function ( a,b )
			if a and b then
				local numberA = tonumber(a.level) or 0
				local numberB = tonumber(b.level) or 0
				return numberA < numberB
			end

			return false
		end )
	end
end

function HeroBuffManager:initConfig( dataConfig )
	-- Dprint('HeroBuffManager:initConfig 1')
    if dataConfig then
		local hero_buff = dataConfig:objectForKey('hero_buff')
		if hero_buff then
			local data = tolua.cast(hero_buff, "CCDictionary")
			if data then
				data = dictToLuaTable(data)
				if data then
					-- dump(data, 'HeroBuffManager:initConfig 2')
					self.k1 = tonumber(data.k1)	or 1 -- K1=每级10分
					self.kStar = {}
					if data.k2 then
						self.kStar = string.split(data.k2, '|')
					end
					self.k3 = tonumber(data.k3)	or 1	-- K3=等级封顶
				end
			end
			self:getEffectValue()
		end
	end
end

function HeroBuffManager:getScore( level, star )
	-- Dprint('HeroBuffManager:getScore', level, star)
	if CCCommonUtilsForLua:isFunOpenByKey('hero_buff') then
		if self.k1 and self.k3 and self.kStar then
			level = tonumber(level) or 1
			if level > self.k3 then
				level = self.k3
			end
			star = tonumber(star) or 1
			if star > #self.kStar then
				star = #self.kStar
			end
			-- Dprint('HeroBuffManager:getScore',self.k1,star)
			-- dump(self.kStar, 'HeroBuffManager:getScore')
			local count = #self.kStar
			if count>=1 and star<=count then 
				local ret = level * self.k1 * self.kStar[star]
				-- Dprint('HeroBuffManager:getScore', ret)
				return ret
			end
		end
	end
	
	return 0
end

-- 获取英雄图鉴列表
function HeroBuffManager:getList(  )
	self:init()
	return self.xmlData
end

-- 获得最大积分
function HeroBuffManager:getMaxExp(  )
	self:init()
	if self.xmlData then
		local max = 0
		for k,v in pairs(self.xmlData) do
			local exp = tonumber(v.exp) or 0
			if exp > max then
				max = exp
			end
		end
		return max
	else
		return 0
	end
end

-- 设置当前buff
function HeroBuffManager:setCurBuff( curscore )
	self:init()
	self.curBuff = nil
	if self.xmlData then
		for k,v in pairs(self.xmlData) do
			local exp = tonumber(v.exp) or 0
			if curscore >= exp then
				self.curBuff = v
			else
				break
			end
		end
	end
end

-- 获取当前buff
function HeroBuffManager:getCurBuff(  )
	return self.curBuff
end

-- 获得下一级配置
function HeroBuffManager:getNextBuff( curscore )
	self:init()
	for k,v in pairs(self.xmlData) do
		-- Dprint('HeroBuffManager:getNextBuff',v.exp,curscore)
		if tonumber(v.exp) > tonumber(curscore) then
			-- dump(v,'HeroBuffManager:getNextBuff')
			return v
		end
	end

	return nil
end

-- 获得当前总加成
function HeroBuffManager:getCurTotalBuff( curscore )
	self:init()
	local data = {}
	for k,v in pairs(self.xmlData) do
		if tonumber(v.exp) <= tonumber(curscore) then
			if v.skill_dialog then
				local list = string.split(v.skill_dialog, '|')
				if list then
					for i=1,#list do
						local config = string.split(list[i], ';')
						if config and #config>=3 then
							if data[config[1]] then
								data[config[1]].value = data[config[1]].value + tonumber(config[2])
							else
								data[config[1]] = {id=config[1],value=tonumber(config[2]),icon=config[3]}
							end
						end
					end
				end
			end
		end
	end

	-- dump(data,'HeroBuffManager:getCurTotalBuff')
	return data	
end

-- 清空作用号列表
function HeroBuffManager:purge(  )
	self.effectTable = nil
	self.getEffectFromServerStamp = nil
end

return HeroBuffManager