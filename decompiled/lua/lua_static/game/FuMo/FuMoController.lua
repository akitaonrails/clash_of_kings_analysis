

local FuMoController = class("FuMoController")

--------------------------- 附魔 ---------------------------
-- isOnekey:是否是一键附魔
local FuMoCmd = class("FuMoCmd", LuaCommandBase)
function FuMoCmd.create(callBack,avatarId,isOnekey)
	-- dump("FuMoCmd.create+++")
    local ret = FuMoCmd.new()
    ret.avatarId = avatarId
    ret._callBack = callBack
    ret:initWithName(isOnekey and "skin.onekeyenchant" or "skin.enchant")
    ret:putParam("avatarId", CCString:create(avatarId))
    return ret
end

    -- "_cok_"        = "202137000071"
    -- "addingTime"   = "1533202348"
    -- "avatarExp"    = "50"
    -- "avatarLevel"  = "3" --附魔后的等级
    -- "avatarMaxExp" = "250"
    -- "infoDic" = {
    --     "avatarId" = "12000107"
    -- }
function FuMoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    -- dump(tbl, "FuMoCmd:handleReceive+++")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
	if not not FuMoNewMgr.getInstance():getFuMoNewQuery():checkOpen() then
    	DressIntroductionController:processFuMoSkills(tbl.enchant_skills) --所有皮肤附魔的buffer
	end
    local avatarList = DressIntroductionController.avatarList
	-- dump(avatarList,"reqFuMo avatarList+++")
	-- dump(self.avatarId,"reqFuMo self.avatarId+++")
	if avatarList or #avatarList > 0 then
		for k,v in pairs(avatarList) do 
			if v.avatar == self.avatarId then 
				-- dump("update fu mo lv+++")
				v.avatarExp = tbl.avatarExp
				v.avatarLevel = tbl.avatarLevel
				break
			end
		end
	end
    return true
end


function FuMoController:reqOneKeyFuMo(avatarId)
	local function callBackFunc( tbl )
		self.tblFuMoBackData = tbl
		CCSafeNotificationCenter:postNotification("Msg.FuMo.Back")
	end
	local cmd = FuMoCmd.create(callBackFunc, avatarId, true)
	cmd:send()
end 

function FuMoController:reqFuMo(avatarId)
	local function callBackFunc( tbl )
		-- dump(tbl,"reqFuMo callBackFunc+++")
		self.tblFuMoBackData = tbl
		CCSafeNotificationCenter:postNotification("Msg.FuMo.Back")
	end
	-- dump(avatarId,"reqFuMo+++")
	local cmd = FuMoCmd.create(callBackFunc, avatarId)
	cmd:send()
end 


--------------------------- 重生 ---------------------------
-- itemIndex 0,金币；1：重生石;nil:默认为金币
local RebornCmd = class("RebornCmd", LuaCommandBase)
function RebornCmd.create(callBack,avatarId,itemIndex)
    local ret = RebornCmd.new()
    ret._callBack = callBack
    ret:initWithName("skin.rebirth")
    ret:putParam("avatarId", CCString:create(avatarId))
    if itemIndex ~= nil then 
    	ret:putParam("useType", CCInteger:create(itemIndex))
    end
    return ret
end

function RebornCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    -- dump(tbl, "RebornCmd:handleReceive+++")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
	if not FuMoNewMgr.getInstance():getFuMoNewQuery():checkOpen() then
    	DressIntroductionController:processFuMoSkills(tbl.enchant_skills) --所有皮肤附魔的buffer
	end
    return true
end

function FuMoController:reqReborn(avatarId,itemIndex)
	local function callBackFunc( tbl )
		self.tblRebornBackData = tbl
		CCSafeNotificationCenter:postNotification("Msg.FuMo.Reborn.Back")
	end
	-- dump(avatarId,"reqReborn+++")
	local cmd = RebornCmd.create(callBackFunc, avatarId, itemIndex)
	cmd:send()
end 
-----------------------------------------

function FuMoController:ctor()
	-- dump("FuMoController:ctor+++")
	self:init()
end

function FuMoController:init()
	-- dump("FuMoController:init+++")
	if self.xmlDataDressAttributTbl == nil then
		self.xmlDataDressAttributTbl = {}
		local dress_attribute = CCCommonUtilsForLua:getGroupByKey("dress_attribute") --buf表
	    -- dump(dress_attribute, "dress_attribute is+++: ")
	    for k,v in pairs(dress_attribute) do 
	    	local key = v.dress_type.."_"..v.dress_group --100_2
	    	if not self.xmlDataDressAttributTbl[key] then 
	    		self.xmlDataDressAttributTbl[key] = {}
	    	end
	    	local itemCount = #self.xmlDataDressAttributTbl[key]
	    	self.xmlDataDressAttributTbl[key][itemCount+1] = v
	    end 
	    -- dump(self.xmlDataDressAttributTbl, "xmlDataDressAttributTbl is+++: ")
	end

	if self.xmlDataDressIndexTbl == nil then
		self.xmlDataDressIndexTbl = {}
		local dress_index = CCCommonUtilsForLua:getGroupByKey("dress_index")
		-- dump(dress_index, "dress_index is+++: ")
		for k,v in pairs(dress_index) do 
			if v.goods_id then
				self.xmlDataDressIndexTbl[v.goods_id] = v
			end
		end
		-- dump(self.xmlDataDressIndexTbl, "xmlDataDressIndexTbl is2+++: ")
	end
end

function FuMoController:getSkinStatusId(goodsId)
	local avatarList = DressIntroductionController.avatarList
	-- dump(avatarList, "avatarList+++")
	if not avatarList or #avatarList == 0 then 
		return 0
	end
	for k,v in pairs(avatarList) do 
		if v.goodsId == goodsId then 
			return tonumber(v.avatar)
		end
	end
	return 0
end

--获取皮肤的附魔Lv
function FuMoController:getSkinLv(goodsId)
	local avatarList = DressIntroductionController.avatarList
	if not avatarList or #avatarList == 0 then 
		return 0
	end
	for k,v in pairs(avatarList) do 
		if v.goodsId == goodsId then 
			return tonumber(v.avatarLevel)
		end
	end
	return 0
end

--获取皮肤当前exp
function FuMoController:getSkinScore(goodsId)
	local avatarList = DressIntroductionController.avatarList
	if not avatarList or #avatarList == 0 then 
		return 0
	end
	for k,v in pairs(avatarList) do 
		if v.goodsId == goodsId then 
			return tonumber(v.avatarExp)
		end
	end
	return 0
end

--本级满时需要的exp
function FuMoController:getNextSkinScore(goodsId)
	local avatarList = DressIntroductionController.avatarList
	if not avatarList or #avatarList == 0 then 
		return -1
	end
	for k1,v1 in pairs(avatarList) do 
		if v1.goodsId == goodsId then 
			local goodsInfo = self.xmlDataDressIndexTbl[goodsId]
			if not goodsInfo then 
				return -2
			end
			local skillKey = goodsInfo.dress_type.."_"..goodsInfo.dress_group
			local data = self.xmlDataDressAttributTbl[skillKey]
			if not data then 
				return -3
			end
			for k2,v2 in pairs(data) do 
				if v2.level == v1.avatarLevel then 
					return tonumber(v2.exp) -- -1表示已经是最大等级
				end
			end
		end
	end
	return 0
end

function FuMoController:resetSkinScore(goodsId)
	local avatarList = DressIntroductionController.avatarList
	if not avatarList or #avatarList == 0 then 
		return
	end
	for k,v in pairs(avatarList) do 
		if v.goodsId == goodsId then 
			v.avatarExp = "0"
			v.avatarLevel = "1"
			break
		end
	end
end

function FuMoController:getSkinScoreByLv(goodsId,lv)
	-- dump(goodsId,"FuMoController:getNeedMoJinCount1+++")
	-- dump(lv,"FuMoController:getNeedMoJinCount2+++")
	local retExp = "100"
	local goodsInfo = self.xmlDataDressIndexTbl[goodsId]
	if not goodsInfo then 
		return retExp
	end
	local skillKey = goodsInfo.dress_type.."_"..goodsInfo.dress_group
	local data = self.xmlDataDressAttributTbl[skillKey]
	if not data then 
		return retExp
	end
	for k,v in pairs(data) do 
		if v.level == lv then 
			retExp = v.exp
			break
		end
	end
	return retExp
end

--皮肤强化需要的魔晶数量
function FuMoController:getNeedMoJinCount(goodsId,curLv)
	-- dump(goodsId,"FuMoController:getNeedMoJinCount1+++")
	-- dump(curLv,"FuMoController:getNeedMoJinCount2+++")
	local goodsInfo = self.xmlDataDressIndexTbl[goodsId]
	if not goodsInfo then 
		return 0 
	end
	local skillKey = goodsInfo.dress_type.."_"..goodsInfo.dress_group
	local data = self.xmlDataDressAttributTbl[skillKey]
	if not data then 
		return 0
	end
	for k,v in pairs(data) do 
		if v.level == curLv then 
			return tonumber(v.cost)
		end
	end
	return 0
end 

function FuMoController:isfuMoFunOpen()
	if self.fuMoFunOpen == nil then
		 self.fuMoFunOpen = CCCommonUtilsForLua:isFunOpenByKey("dress_attribute")
	end
	-- dump(self.fuMoFunOpen,"fuMoFunOpen+++")
	-- self.fuMoFunOpen=true
	return self.fuMoFunOpen
end

--皮肤是否可fumo
function FuMoController:isSkinCanFuMo(goodsId)
	if FuMoNewMgr.getInstance():getFuMoNewQuery():checkOpen() then
		return false
	end
	if not self:isfuMoFunOpen() then 
		return false
	end
	local goodsInfo = self.xmlDataDressIndexTbl[goodsId]
	if not goodsInfo then 
		return false 
	end
	return goodsInfo.strengthen_on == "1"
end

function FuMoController:getBufList(goodsId)
	-- dump(goodsId,"FuMoController:getBufList1+++")
	local goodsInfo = self.xmlDataDressIndexTbl[goodsId]
	if not goodsInfo then 
		return nil
	end

	local skillKey = goodsInfo.dress_type.."_"..goodsInfo.dress_group
	local data = self.xmlDataDressAttributTbl[skillKey]
	if not data then 
		return nil
	end
	
	-- dump(skillKey,"skillKey+++")
	-- dump(data,"skillKey data+++")
	local xmlData = {}	
	for k,v in pairs(data) do
		if v.skill_dialog then
			xmlData[#xmlData + 1] = {exp=v.exp, level=v.level, skill_dialog=v.skill_dialog}
		end
	end
	table.sort( xmlData, function ( a,b )
		if a and b then
			local numberA = tonumber(a.level) or 0
			local numberB = tonumber(b.level) or 0
			return numberA < numberB
		end
		return false
	end )
	-- dump(xmlData,"FuMoController:getBufList2+++")
	return xmlData
end

function FuMoController:getNextBuff(goodsId,curLv)
	-- dump(goodsId, "getNextBuff goodsId+++")
	-- dump(curLv, "getNextBuff curLv+++")
	local goodsInfo = self.xmlDataDressIndexTbl[goodsId]
	if not goodsInfo then 
		return nil
	end

	local skillKey = goodsInfo.dress_type.."_"..goodsInfo.dress_group
	local data = self.xmlDataDressAttributTbl[skillKey]
	if not data then 
		return nil
	end
	local xmlData = {}	
	for k,v in pairs(data) do
		if v.skill_dialog then
			xmlData[#xmlData + 1] = {exp=v.exp, level=v.level, skill_dialog=v.skill_dialog}
		end
	end
	table.sort( xmlData, function ( a,b )
		if a and b then
			local numberA = tonumber(a.level) or 0
			local numberB = tonumber(b.level) or 0
			return numberA < numberB
		end
		return false
	end )

	-- dump(xmlData,"xmlData+++")
	for k,v in pairs(xmlData) do
		if tonumber(v.level) > tonumber(curLv) then
			return v
		end
	end
	return xmlData[#xmlData]
end

--重生需要的金币，返回的魔晶
function FuMoController:getRebornGoldMoJin(goodsId, curLv, curscore)
	-- dump(goodsId,"FuMoController:getRebornGoldMoJin+++")
	-- dump(curLv,"FuMoController:getRebornGoldMoJin+++")
	local gold,mojin,percentMoJin = 0,0,100
	local goodsInfo = self.xmlDataDressIndexTbl[goodsId]
	if not goodsInfo then 
		return gold,mojin
	end
	local skillKey = goodsInfo.dress_type.."_"..goodsInfo.dress_group
	local data = self.xmlDataDressAttributTbl[skillKey]
	if not data then 
		return gold,mojin
	end
	for k,v in pairs(data) do 
		if v.level == curLv then 
			-- dump(v, "reborn ret mojin+++")
			-- dump(self.retMoJinPercent, "reborn ret mojin self.retMoJinPercent+++")
			mojin = tonumber(v.tot_cost) + curscore/(tonumber(v.provide))*tonumber(v.cost)
			mojin = mojin * (tonumber(self.retMoJinPercent or "100")/100)
			mojin = math.floor(mojin)
			break
		end
	end
	if self.tblRebornGoldCost[goodsInfo.dress_group] then
		gold = tonumber(self.tblRebornGoldCost[goodsInfo.dress_group]) 
	end
	return gold,mojin
end


function FuMoController:getRebornNeeds(goodsId, curLv, curscore)
	local gold,chongshengshi,mojin = 0,0,0
	local goodsInfo = self.xmlDataDressIndexTbl[goodsId]
	if not goodsInfo then 
		return gold,chongshengshi,mojin
	end

	local skillKey = goodsInfo.dress_type.."_"..goodsInfo.dress_group
	local data = self.xmlDataDressAttributTbl[skillKey]
	if not data then 
		return gold,chongshengshi,mojin
	end

	for k,v in pairs(data) do 
		if v.level == curLv then 
			mojin = tonumber(v.tot_cost) + curscore/(tonumber(v.provide))*tonumber(v.cost)
			mojin = mojin * (tonumber(self.retMoJinPercent or "100")/100)
			mojin = math.floor(mojin)
			break
		end
	end
	if self.tblRebornGoldCost[goodsInfo.dress_group] then
		gold = tonumber(self.tblRebornGoldCost[goodsInfo.dress_group]) 
	end
	if self.tblRebornGoodsCost[goodsInfo.dress_group] then
		chongshengshi = tonumber(self.tblRebornGoodsCost[goodsInfo.dress_group]) 
	end
	return gold,chongshengshi,mojin
end

-- 获得当前总加成
function FuMoController:getCurTotalBuff( goodsId, curLv )
	Dprint('getCurTotalBuff:getCurTotalBuff+++'..(goodsId or '')..','..(curLv or ''))
	local bufList = self:getBufList(goodsId)
	local data = {}
	for k,v in pairs(bufList) do
		if tonumber(v.level) <= tonumber(curLv) then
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

	-- dump(data,'getCurTotalBuff:getCurTotalBuff2+++')
	return data	
end

-- dress_index
-- K1=重生消耗金币
-- K2=重生返还百分之多少魔晶
-- "dress_index data+++" = {
--     "k1" = "1;5000|2;10000" --group_type=1,需要5000金币 
--     "k2" = "80" 
--      K4=皮肤GROUP;数量1|皮肤GROUP2;数量2 --需要重生石的数量
-- }
function FuMoController:initConfigData(dict)
	-- dump("FuMoController:initConfigData+++")
	if not dict then 
		-- dump("error,dict is empty+++")
		return 
	end
	local params = dict:objectForKey("dress_index")
	-- dump(params,"dress_index params+++")
    if params then
    	if not self.tblRebornGoldCost then 
    		self.tblRebornGoldCost = {}
    	end
        local data = dictToLuaTable(params)
		-- dump(data,"dress_index data+++")
		if data.k1 and data.k1 ~= "" then 
			local tmpTbl = string.split(data.k1,"|")
			for k,v in pairs(tmpTbl) do 
				local tmpTbl1 = string.split(v, ";")
				if tmpTbl1 and #tmpTbl1 > 1 then 
					self.tblRebornGoldCost[tmpTbl1[1]] = tmpTbl1[2]
				end
			end
		end

		if not self.tblRebornGoodsCost then 
    		self.tblRebornGoodsCost = {}
    	end
		if data.k4 and data.k4 ~= "" then 
			local tmpTbl = string.split(data.k4,"|")
			for k,v in pairs(tmpTbl) do 
				local tmpTbl1 = string.split(v, ";")
				if tmpTbl1 and #tmpTbl1 >= 2 then 
					self.tblRebornGoodsCost[tmpTbl1[1]] = tmpTbl1[2]
				end
			end
		end
		-- dump(self.tblRebornGoldCost,"self.tblRebornGoldCost+++")
		-- dump(self.tblRebornGoodsCost,"self.tblRebornGoodsCost+++")
		if data.k2 then 
			self.retMoJinPercent = data.k2
		end
    end
end

return FuMoController
