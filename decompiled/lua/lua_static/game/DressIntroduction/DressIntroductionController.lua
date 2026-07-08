
local MAX_BUF_LV = MAX_BUF_LV or 10
local DressIntroductionController = class("DressIntroductionController")

--------------------------- 获取数据 ---------------------------
local DressItemGetInfo = class("DressItemGetInfo", LuaCommandBase)
function DressItemGetInfo.create(callBack)
	-- dump(type, "DressItemGetInfo.create+++")
    local ret = DressItemGetInfo.new()
    ret.isPullDressSkills = nil
    ret.processDressSkillsCallBack = nil
    ret._callBack = callBack
    ret:initWithName("skin.introduction")
    return ret
end

function DressItemGetInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
	-- dump(tbl,"DressItemGetInfo:handleReceive+++",10)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    if self.isPullDressSkills and self.processDressSkillsCallBack then
    	self.processDressSkillsCallBack(tbl)
    end
    return true
end

--------------------------- 只获取buffer数据(图鉴+附魔) ---------------------------
local GetSkinBufferCmd = class("GetSkinBufferCmd", LuaCommandBase)
function GetSkinBufferCmd.create(callBack)
	-- dump("GetSkinBufferCmd.create+++")
    local ret = GetSkinBufferCmd.new()
    ret._callBack = callBack
    ret:initWithName("skin.effect")
    return ret
end

function GetSkinBufferCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
	-- dump(tbl,"GetSkinBufferCmd:handleReceive+++",10)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

----------------------------点亮皮肤------------------------------------
LightDressItemCmdDataBack = "light_dress_item_data_back"
local LightDressItemCmd = class("LightDressItemCmd", LuaCommandBase)
function LightDressItemCmd.create(itemId, uuid, callBack)
	-- dump(itemId, "LightDressItemCmd.create+++")
    local ret = LightDressItemCmd.new()
    ret.uuid = uuid
	ret.itemId = itemId
    ret:putParam("uuid", CCString:create(uuid))
    ret._callBack = callBack
    ret:initWithName("skin.lighten")
    return ret
end

function LightDressItemCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
	-- dump(tbl, "LightDressItemCmd:handleReceive+++")
    if type(tbl) == "boolean" then
    	-- dump("boolean+++")
        return tbl
    end
    if self._callBack then
        self._callBack(self.itemId, self.uuid, tbl)
    end
    return true
end

-- 102137=使用
-- 9200263=全部
-- 9200264=城堡
-- 9200265=翅膀
-- 9200266=特效
-- 9200267=队列
-- 9200268=气泡
-- 9200269=铭牌
--4510232=文明堡垒
function DressIntroductionController:ctor()
	self.msgDataBack = "Dress.Introduction.Data.Back"
	self.dressType_All = 0
	self.dressType_Castle = 1
	self.dressType_Wing = 2 
	self.dressType_Effect = 3
	self.dressType_March = 4
	self.dressType_Bubble = 5
	self.dressType_Nameplate = 6
	self.dressType_CivFortress = 7
	self.dressType_Aura = 8
	self.dressType_Title = 9
	self.dressType_InnerCastle = 10
	self.dressType_SkyCity_Skin = 11
	self.dressType_HeadFrame = 12

	self.dressTblData = {}
	self.dressTblHeaderData = {}
	self.dressTblHeaderData[1]={
	icon = "dresstype_all.png",dialog = "9200263",dtype = self.dressType_All}

	self.dressTblHeaderData[2]={
	icon = "dresstype_castle.png",dialog = "9200264",dtype = self.dressType_Castle}

	self.dressTblHeaderData[3]={
	icon = "dresstype_wing.png",dialog = "9200265",dtype = self.dressType_Wing}

	self.dressTblHeaderData[4]={
	icon = "dresstype_effect.png",dialog = "9200266",dtype = self.dressType_Effect}

	self.dressTblHeaderData[5]={
	icon = "dresstype_queue.png",dialog = "9200267",dtype = self.dressType_March}

	self.dressTblHeaderData[6]={
	icon = "dresstype_bubble.png",dialog = "9200268",dtype = self.dressType_Bubble}

	self.dressTblHeaderData[7]={
	icon = "dresstype_nameplate.png",dialog = "9200269",dtype = self.dressType_Nameplate}

	self.dressTblHeaderData[8]={
	icon = "dresstype_fortress.png",dialog = "4510232",dtype = self.dressType_CivFortress} 

	self.dressTblHeaderData[9]={
	icon = "dresstype_guanghuan.png",dialog = "9442010",dtype = self.dressType_Aura} 	
end

function DressIntroductionController:fireEventRef(newKey, data)
	if newKey == "refreshEffect" then
		self:pullDressSkills()
	end
end

function DressIntroductionController:isDressBufOpen()
	if self.isDressBufFunOpen == nil then
		 self.isDressBufFunOpen = CCCommonUtilsForLua:isFunOpenByKey("dress_buff")
	end
	-- dump(self.isDressBufFunOpen,"isDressBufOpen+++++++++")
	return self.isDressBufFunOpen
end

function DressIntroductionController:getHeaderTblData()
	-- 开关定义的放到这里定义 init中取不到开关
	if isFunOpenByKey('city_title') then
		-- 称号
		self.dressTblHeaderData[10]={
			icon = "dresstype_title.png",dialog = "9900938",dtype = self.dressType_Title} 
	end
	if isFunOpenByKey('inner_city_skin') then
		-- 内城皮肤
		self.dressTblHeaderData[11]={
			icon = "dresstype_title.png",dialog = "9900944",dtype = self.dressType_InnerCastle}
	end

	if isFunOpenByKey('sky_city_skin') then
		-- 家园换岛
		self.dressTblHeaderData[12]={
			icon = "tiankongzhijing_jiayuan_01.png",dialog = "52802739",dtype = self.dressType_SkyCity_Skin}
	end

	local headCfg = self.dressTblData[self.dressType_HeadFrame]
	if headCfg and #headCfg > 0 then 
		self.dressTblHeaderData[13]={icon = "dresstype_headframe.png",dialog = "182071",dtype = self.dressType_HeadFrame}
	end
	return self.dressTblHeaderData
end

-- "dress_buff is+++: " = {
--     "30050100" = {
--         "exp"   = "0"
--         "id"    = "30050100"
--         "level" = "0"
--     }
--     "30050101" = {
--         "exp"    = "100"
--         "id"     = "30050101"
--         "level"  = "1"
--         "skill1" = "155072;1"
--     }
-- }
-- "30050299" = {
--     "id"     = "30050299"
--     "skill1" = "155072;skill2_606201"
--     "skill2" = "155074;skill2_606202"
-- }
function DressIntroductionController:getAllDressBufs()
	if not self:isDressBufOpen() then 
		return {}
	end
	local xmlDataRule = CCCommonUtilsForLua:getGroupByKey("dress_buff")
    -- dump(xmlDataRule, "dress_buff is+++: ")
    self.dressBufXmlData = xmlDataRule

    local skillIcons = {}
    local retBufs = {}
	local allBufs = {}
	local skilFrom, skilTo = 1, 20
	local specIdFrom, specIdTo = 30050100,30050110
    local lastItemKey = -1 		--倒数第一个
    local preLastItemKey = -1 	--倒数第二个
   	for k,v in pairs(xmlDataRule) do
   		-- dump("k:"..k..",lastItemKey:"..lastItemKey..",preLastItemKey:"..preLastItemKey)
   		local currentKey = tonumber(k) 
   		if currentKey > lastItemKey then 
   			preLastItemKey = lastItemKey
   			lastItemKey = currentKey
   		elseif currentKey > preLastItemKey then
   			preLastItemKey = currentKey
   		end
   	end
   	-- dump("lastItemKey:"..lastItemKey..",preLastItemKey:"..preLastItemKey)

   	local lastItem = xmlDataRule[tostring(lastItemKey)]
   	-- dump(lastItem,"lastItem+++")
    if lastItem then 
    	for skillIdx = skilFrom, skilTo do 
    		local skills = lastItem["skill"..skillIdx]
			-- dump(skills,"skills+++")
			if skills and skills ~= "" then
	    		local tbl = string.split(skills,";")
				if tbl and #tbl >=2 then 
					skillIcons[tbl[1]] = tbl[2]
				end
			end
		end 
    end
    -- dump(skillIcons,"skillIcons+++")
    
   	local preLastItem = xmlDataRule[tostring(preLastItemKey)]
   	-- dump(preLastItem,"preLastItem+++")
    if preLastItem then
    	MAX_BUF_LV = tonumber(preLastItem.level)
    	specIdTo = preLastItemKey
    end
    -- dump(MAX_BUF_LV,"MAX_BUF_LV+++")
    self.specIdFrom = specIdFrom
    self.specIdTo = specIdTo

    local function getIcon( skilId )
    	for k,icon in pairs(skillIcons) do
    		if k == skilId then
    			return icon
    		end
    	end
    	return ""
    end 

	local function getSkilDetail( skill1 )
		local retDetail = ""
		if skill1 and skill1 ~= "" then --"155072;1"
			local tbl = string.split(skill1,";")
			if tbl and #tbl >=2 then  
				retDetail = getLang(tbl[1],tbl[2])..";"..getIcon(tbl[1])
			end
		end
		return retDetail
	end

	local function getNewSkilDetail( skill1,skill2 )--"155072;1" "155072;3"
		local retDetail = ""
		local tbl1 = string.split(skill1,";")
		local tbl2 = string.split(skill2,";")
		if tbl1 and #tbl1 >=2 and tbl2 and #tbl2 >=2 then
			local dif = tonumber(tbl2[2]) - tonumber(tbl1[2]) 
			if dif > 0 then
				local newSkil = tbl1[1]..";"..tostring(dif)
				retDetail = getSkilDetail(newSkil)
			end
		end
		return retDetail
	end

	for itemSpecId=specIdFrom, specIdTo do 
		local skillTbl = {}
		for skillIdx = skilFrom, skilTo do 
			skillTbl[skillIdx] = CCCommonUtilsForLua:getPropById(tostring(itemSpecId), "skill"..skillIdx)
		end 
		allBufs[itemSpecId] = skillTbl
	end

	local lv = 0
	retBufs[lv]={}
	for itemSpecId=specIdFrom, specIdTo-1 do
		lv = lv +1		
		retBufs[lv] = {}
		local exp = CCCommonUtilsForLua:getPropById(tostring(itemSpecId+1),"exp")
		for skilNo=skilFrom, skilTo do 
			local skil1 = allBufs[itemSpecId][skilNo]
			local skil2 = allBufs[itemSpecId+1][skilNo]
			if not skil1 or skil1 == "" then 
				if skil2 and skil2 ~= "" then 
					local detail = getSkilDetail(skil2)
					if detail ~= "" then
					  	table.insert(retBufs[lv], detail..";"..exp..";"..lv) --技能;技能icon;积分;当前积分档位
					end
				end
			end
			if skil1 or skil1 ~= "" then 
				if skil2 and skil2 ~= "" then
					if skil1 ~= skil2 then 
						local detail = getNewSkilDetail(skil1,skil2)
						if detail ~= "" then
						  	table.insert(retBufs[lv], detail..";"..exp..";"..lv) --技能;技能icon;积分;当前积分档位
						end
					end
				end
			end
		end
	end
	-- dump(retBufs,"retBufs+++")
	return retBufs
end

function DressIntroductionController:getDressTblData(dtype)
	local data = self.dressTblData[dtype]
	if data and #data > 0 then 
        local rowData = {}
        local newData = {}
        for k,v in pairs(data) do
        	rowData[#rowData+1]=v 
            if math.mod(k,4) == 0 then
                newData[#newData+1] = rowData
                rowData = {}
            end
        end
        if #rowData > 0 then
            newData[#newData+1] = rowData
        end
        data = newData
    end
	return data
end

-- dress_introduction
-- Dispaly排序规则：序号从大到小排序，如果出现序号相同，按ID从大到小排序
-- 全部：显示所有type，排序通过display
-- 城堡：type=1都显示，排序通过display
-- 翅膀：type=2都显示，排序通过display
-- 特效：type=3都显示，排序通过display
-- 队列：type=4都显示，排序通过display
-- 气泡：type=5都显示，排序通过display
-- 铭牌：type=6都显示，排序通过display
-- 文明堡垒：type=7都显示，排序通过display


--  "dress_introduction is+++: " = {
--      "30022000" = {
--          "display"  = "1"
--          "exp"      = "10"
--          "goods_id" = "212790"
--          "id"       = "30022000"
--          "type"     = "1"
         -- "group_goods_id"="xxx" ，goodsid==xxx的皮肤也映射到这个皮肤上
         -- "dialog_id" = "通用的名称" 
--      }
--      "30022001" = {
--          "display"  = "2"
--          "exp"      = "10"
--          "goods_id" = "212784"
--          "id"       = "30022001"
--          "type"     = "1"
--      }
-- }
function DressIntroductionController:init()
	self.allDressBufs = self:getAllDressBufs()
    local xmlDataRule = CCCommonUtilsForLua:getGroupByKey("dress_introduction")
    -- dump(xmlDataRule, "dress_introduction is+++: ")
    self.dressTblData={}
    for i, data in pairs(xmlDataRule) do
    	local dtype = tonumber(data.type)
    	if self.dressTblData[dtype] == nil then 
    		self.dressTblData[dtype] = {}
    	end
    	table.insert(self.dressTblData[dtype], data)
    end

    if #self.dressTblData > 0 then
	    for k,items in pairs(self.dressTblData) do 
	    	table.sort(items, function(a,b) 
	    						return tonumber(a.display) > tonumber(b.display)
	    					  end)
	    end

	    self.dressTblData[self.dressType_All] = {}
		for k1, dressSet in pairs(self.dressTblData) do 
			if k1 ~= self.dressType_All then
				for k2, dress in pairs(dressSet) do 
					table.insert(self.dressTblData[self.dressType_All],dress)
				end
			end
		end
	end
	-- dump(self.dressTblData, "dress data init1+++", 10)
end

function DressIntroductionController:reqLightDressItem(itemId)
	-- dump("DressIntroductionController:reqLightDressItem+++")
	local function callBack(itemId, uuid, data)
		self:processLightItemBackData(itemId, uuid, data)
	end
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	MyPrint("tinfo ", tinfo)
	if nil == tinfo then
		-- dump("error,tinfo nil++++")
		return
	end
	local uuid = tinfo:getProperty("uuid")
	local cmd = LightDressItemCmd.create(itemId, uuid, callBack)
	cmd:send()
end

function DressIntroductionController:processLightItemBackData( itemId, uuid, data )
	-- dump(data, "DressIntroductionController:processLightItemBackData+++",10)
	self.myCurrentScore = tonumber(data.sum_exp)	
	self.myCurrentLv = tonumber(data.level)
	self.myNextTargetScore = tonumber(self:getNextLvScore(self.myCurrentLv)) 	--下档积分
	self.myNextTargetBuf = self:getNextLvBuf(self.myCurrentLv) 		--下档加成
	self.myCurrentTotalBufs = self:getCurrentTotalBufs(self.myCurrentLv)		--当前总加成
	-- dump(self.myNextTargetScore,"next score2:")
	-- dump(self.myNextTargetBuf,"next myNextTargetBuf2:",10)
	-- dump(self.myCurrentTotalBufs,"next myCurrentTotalBufs2:",10)
	local luaEffectCtr = DataController.LuaEffectController
	if data.skills then
		self.allSkills = data.skills		
		luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.DressIntroductionDress,self.allSkills) 
	end
	--【Awen】重置皮肤羁绊加成
	if CCCommonUtilsForLua:isFunOpenByKey("skin_fetters") and data.fetter_skills then
		self.v_fetterSkills = data.fetter_skills or {}
		luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.DressIntroductionFetter,self.v_fetterSkills)
	end

	--城堡自身基础属性
	if CCCommonUtilsForLua:isFunOpenByKey("dress_effect") and data.base_skills then
		self.baseSkills = data.base_skills or {}
		luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.DressIntroductionCastle,self.baseSkills)
	end
	
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	MyPrint("tinfo ", tinfo)
	if nil == tinfo then
		-- dump("error, tinfo nil+++")
		return
	end
	local count = tinfo:call("getCNT")
	-- dump(count,"count+++")
	if count > 0 then
		tinfo:call("setCNT", count-1)
		CCSafeNotificationCenter:call("postNotification", "msg_refreash_tool_data", CCInteger:create(itemId))
	end
	CCSafeNotificationCenter:call("postNotification", LightDressItemCmdDataBack, CCInteger:create(itemId))
end

-- "enchant_skills+++" = {
--     "500532" = {
--         "5134" = "2"
--         "5135" = "2"
--         "5136" = "2"
--     }
--     "500533" = {
--         "5134" = "2"
--         "5135" = "2"
--         "5136" = "2"
--     }
-- }
function DressIntroductionController:processFuMoSkills(fumoBufs)
	self.fumoSkills = {}
	self.orgFumoSkills = fumoBufs or {}
	if fumoBufs and sizen(fumoBufs) > 0 then
		for _, bufArray in pairs(fumoBufs) do
			for skilKey, skiBuf in pairs(bufArray) do  
				if skiBuf then 
					if self.fumoSkills[skilKey] then
						self.fumoSkills[skilKey] = self.fumoSkills[skilKey] + tonumber(skiBuf)
					else
						self.fumoSkills[skilKey] = tonumber(skiBuf)
					end
				end
			end
		end		
		local luaEffectCtr = DataController.LuaEffectController
		luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.DressIntroductionFumo,self.fumoSkills)
	end
end

--删除并重新计算皮肤总buf
function DressIntroductionController:rmFuMoSkills(strStatusId)
	if FuMoNewMgr.getInstance():getFuMoNewQuery():checkOpen() then
		return
	end
	-- dump(strStatusId, "before rmFuMoSkills+++")
	if self.orgFumoSkills and self.orgFumoSkills[strStatusId] then 
		self.orgFumoSkills[strStatusId]=nil
		self:processFuMoSkills(self.orgFumoSkills)
	end
	-- dump(self.orgFumoSkills, "after rmFuMoSkills+++")
end

function DressIntroductionController:pullFuMoSkills()
	if FuMoNewMgr.getInstance():getFuMoNewQuery():checkOpen() then
		return
	end
	-- dump("DressIntroductionController:pullFuMoSkills+++")
	local function callBack(tbl)
		if tbl then 
			-- dump(tbl, "pullFuMoSkills is back+++",10)
			self:processFuMoSkills(tbl.enchant_skills) --皮肤附魔的buffer
		end
	end
	local cmd = GetSkinBufferCmd.create(callBack)
	cmd:send()
end

function DressIntroductionController:pullDressSkills()
	local function callBack(tbl)
		if tbl then 
			-- dump(tbl.skills, "pullDressSkillss is back+++",10)
			self.allSkills = tbl.skills or {}
			local luaEffectCtr = DataController.LuaEffectController
			luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.DressIntroductionDress,self.allSkills)
			self.v_fetterSkills = tbl.fetter_skills or {}
			luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.DressIntroductionFetter,self.v_fetterSkills)
			self.baseSkills = tbl.base_skills or {}
			luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.DressIntroductionCastle,self.baseSkills)
			if FuMoNewMgr.getInstance():getFuMoNewQuery():checkOpen() then
				self:processFuMoSkills({tbl.new_enchant_skills})
			else
				self:processFuMoSkills(tbl.enchant_skills) --皮肤附魔的buffer
			end
			self:init()
			self:processData(tbl)
		end
	end
	local cmd = DressItemGetInfo.create()
	cmd.isPullDressSkills = true 
	cmd.processDressSkillsCallBack = callBack
	cmd:send()
end

function DressIntroductionController:pullDressIntrData()
	-- dump("DressIntroductionController:pullDressIntrData+++")
	self.allData = {}
	local function callBack(data)
		self:processData(data)
	end
	self.reqType = type 
	local cmd = DressItemGetInfo.create(callBack)
	cmd:send()
end

function DressIntroductionController:setPullMsgInit()
	self:pullDressSkills()
	local function callBack()
		self:pullDressSkills()
	end
	DataController.TimeEventController:addTimeListener({
		key = "updateDressEffect",
		offTime = 3600,
		_callBack = callBack,
		beRepeat = 1,
	})
end

function DressIntroductionController:getNextLvScore( currentLv )
	if not self:isDressBufOpen() then 
		return "0"
	end
	if not currentLv then
		return "0"
	end
	local nextLv = currentLv+1
	if currentLv == MAX_BUF_LV then 
		nextLv = currentLv
	end
	if not self.dressBufXmlData then 
		return "911911911910"
	end 
	for k,v in pairs(self.dressBufXmlData) do 
		if tonumber(v.level) == nextLv then 
			return v.exp
		end 
	end
	return "911911911911"
end

function DressIntroductionController:getNextLvBuf( currentLv )
	if not self:isDressBufOpen() then 
		return {}
	end
	-- dump(currentLv,"getNextLvBuf+++")
	-- dump(self.allDressBufs,"self.allDressBufs+++")
	if not currentLv then
		return {}
	end
	local nextLv = currentLv+1
	if self.allDressBufs and self.allDressBufs[nextLv] then 
		return self.allDressBufs[nextLv]
	end
	return {}
end

function DressIntroductionController:getCurrentTotalBufs( currentLv )
	-- dump(currentLv, "DressIntroductionController:getCurrentTotalBufs+++")
	if not self:isDressBufOpen() then 
		-- dump("error, dress buf not open415+++")
		return {}
	end

	local retBufs = {}
	local skilFrom, skilTo = 1,20
	for itemSpecId=self.specIdFrom, self.specIdTo do
		local id = tostring(itemSpecId)
		if self.dressBufXmlData and self.dressBufXmlData[id] 
			and self.dressBufXmlData[id].level == tostring(currentLv) then
			for skillIdx = skilFrom, skilTo do 
				local skill = self.dressBufXmlData[id]["skill"..tostring(skillIdx)]
				if skill then 
					local tbl = string.split(skill,";")
					if tbl and #tbl >=2 then  
						local retDetail = getLang(tbl[1],tbl[2])
						retBufs[#retBufs+1] = retDetail
					end
				end
			end 
			-- dump(retBufs, "retBufs+++444")
			return retBufs
		end
	end
	return {}
end

function DressIntroductionController:getEffectValueByNum(num)
	local numStr = tostring(num)
	local dressBuf, fumoBuf = 0,0
	if self.allSkills and self.allSkills[numStr] then
		dressBuf = tonumber(self.allSkills[numStr])
	end
	if self.fumoSkills and self.fumoSkills[numStr] then
		fumoBuf = self.fumoSkills[numStr]
	end

	--【Awen】加皮肤羁绊加成
	local _fetterBuf = 0
	if self.v_fetterSkills and self.v_fetterSkills[numStr] then
		_fetterBuf = tonumber(self.v_fetterSkills[numStr])
	end

	local baseBuf = 0
	--城堡自身基础属性
	if self.baseSkills and self.baseSkills[numStr] then
		baseBuf = tonumber(self.baseSkills[numStr])
	end
	
	-- dump(self.fumoSkills, "fumoSkills+++")
	-- MyPrint("dressBuf, fumoBuf,total",dressBuf, fumoBuf,dressBuf+fumoBuf)
	-- if num == 1033 or num == 1034 or num == 1037 or num == 1038 then 
	-- 	dump(num, "has buf aaa+++")
	-- end
	return dressBuf+fumoBuf+_fetterBuf+baseBuf
end

-- 【awen】清空作用号列表
function DressIntroductionController:purge(  )
	self.allSkills = nil
	self.v_fetterSkills = nil
	self.fumoSkills = nil
	self.pullDressSkillsDataTime = nil
	self.baseSkills = nil --城堡基础属性
end

--  {
--       "_cok_"      = "180043000100"
--     "addingTime" = "1521179916"
--     "avatar_id" = {
--     }
--     "can_dress" = {
--     }
--     "infoDic" = {
--     }
-- 		"skills" = {
--     "1050" = "2"
--     "1051" = "4"
--     "1052" = "4"
--     "1057" = "4"
--     "1058" = "4"
--     "1061" = "1"
--     "1062" = "1"
--     "1063" = "1"
--     "1064" = "1"
--     "1065" = "2"
--     "1066" = "2"
--     "1067" = "4"
--     "1068" = "4"
-- }
-- "avatar_list" = {
--     1 = {
--         "avatar"         = "500595"
--         "avatarExp"      = "0"
--         "avatarLevel"    = "1"
--         "effectiveSign"  = "0"
--         "expirationTime" = "-1"
--         "uid"            = "1307687000508"
--     }
--     2 = {
--         "avatar"         = "500735"
--         "avatarExp"      = "0"
--         "avatarLevel"    = "1"
--         "effectiveSign"  = "0"
--         "expirationTime" = "-1"
--         "uid"            = "1307687000508"
--     }
-- }
function DressIntroductionController:processData( tbl )
	-- dump(tbl, "DressIntroductionController:processData+++",10)
	self.avatarList = tbl.avatar_list or {}  --附魔信息
	if #self.avatarList > 0 then 
		for k,v in pairs(self.avatarList) do 
			v.goodsId = CCCommonUtilsForLua:call("getPropByIdGroup", "status", v.avatar, "itemId")
		end 
	end
	-- dump(self.avatarList, "self.avatarList+++") 
	
	self.allSkills = tbl.skills or {}
	local luaEffectCtr = DataController.LuaEffectController
	luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.DressIntroductionDress,self.allSkills) 

	self.myAvatarIdTbl = tbl.avatar_id or {} --已激活的
	self.myCanDressTbl = tbl.can_dress or {} --可激活的
	self.myCurrentScore = tonumber(tbl.sum_exp)	 				--当前积分
	self.myCurrentLv = tonumber(tbl.level)			 	--当前图鉴buf等级
	self.myNextTargetScore = tonumber(self:getNextLvScore(self.myCurrentLv)) 	--下档积分
	self.myNextTargetBuf = self:getNextLvBuf(self.myCurrentLv) 		--下档加成
	self.myCurrentTotalBufs = self:getCurrentTotalBufs(self.myCurrentLv)		--当前总加成
	-- dump(self.myNextTargetScore,"next score:")
	-- dump(self.myNextTargetBuf,"next myNextTargetBuf:",10)
	-- dump(self.myCurrentTotalBufs,"next myCurrentTotalBufs:",10)

	if self.myCurrentLv == MAX_BUF_LV then
		self.isMaxBufLv = true
	else
		self.isMaxBufLv = false
	end 

	-- dump(self.myAvatarIdTbl,"self.myAvatarIdTbl1+++")
	if #self.myAvatarIdTbl > 0 then 
		local tmpTbl = {}
		for k,avatarId in pairs(self.myAvatarIdTbl) do 
			local itemId = CCCommonUtilsForLua:getPropById(tostring(avatarId),"itemId")
			if itemId then 
				tmpTbl[itemId] = itemId
			else
				dump(itemId,"fail to find goods id by avatar Id+++")
			end
		end
		self.myAvatarIdTbl = tmpTbl
		-- dump(self.myAvatarIdTbl,"self.myAvatarIdTbl2+++")
	end

	if #self.myCanDressTbl > 0 then 
		local tmpTbl = {}
		for k,v in pairs(self.myCanDressTbl) do 
			tmpTbl[v] = v
		end
		self.myCanDressTbl = tmpTbl
		-- dump(self.myCanDressTbl,"self.myCanDressTbl")
	end

	for k1, dressSet in pairs(self.dressTblData) do 
		for k2, dress in pairs(dressSet) do 
			if self.myAvatarIdTbl[dress.goods_id] then 
				dress.already_dress = true 	--已装扮
				dress.can_dress = false 	
			elseif self.myCanDressTbl[dress.goods_id] then 
				dress.already_dress = false 
				dress.can_dress = true 		--可装扮
			end

			if dress.dialog_id then 
				dress.newName = getLang(dress.dialog_id)
			end
			if dress.group_goods_id and dress.group_goods_id ~= "" then 
				local itemId = dress.group_goods_id
				-- MyPrint("goods_id, group_goods_id+++", dress.goods_id, itemId)
				if self.myAvatarIdTbl[itemId] and not dress.already_dress then
					-- dump("it is already dress+++")
					dress.goods_id = itemId
					dress.already_dress = true 	--已装扮
					dress.can_dress = false 	
				elseif self.myCanDressTbl[itemId] and not dress.already_dress then
					-- dump("it is can dress+++")
					dress.goods_id = itemId
					dress.already_dress = false 
					dress.can_dress = true 		--可装扮
				end
			end
		end
	end
	-- dump(self.dressTblData, "processData+++",10)
	CCSafeNotificationCenter:call("postNotification", self.msgDataBack)
end



return DressIntroductionController
