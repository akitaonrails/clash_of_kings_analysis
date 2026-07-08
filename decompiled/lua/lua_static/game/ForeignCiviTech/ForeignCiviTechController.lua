-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 控制类

local ForeignCiviTechController = class("ForeignCiviTechController")
local _instance = nil 
function ForeignCiviTechController.getInstance(  )
	if nil == _instance then
		_instance = ForeignCiviTechController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end

function ForeignCiviTechController:ctor(  )
    self.civiTypes = {}
	self.data = {}
	self.initXml = false
	self.civiToItem = {}
	self.serverData = nil
end

function ForeignCiviTechController:purge(  )
    self.civiTypes = {}
	self.data = {}
	self.initXml = false
	self.civiToItem = {}
	self.serverData = nil
end

function ForeignCiviTechController:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

-- 数据下发放在了登录，服务器表示多加个获取科技数据协议避免登录问题
function ForeignCiviTechController:reqScienceData()
	utils.requestServer("foreign_civization.getData",nil,nil,function ( tbl )
        self.serverData = tbl.foreigen_sciences
		self:lazyInitXmlData()
		self:getEvent('onScienceDataBack'):emit(tbl)
    end)
end

function ForeignCiviTechController:startResearchForeignCivi( scienceId )
	self:lazyInitXmlData()
	local data = self:getScienceDataById(scienceId)
	if table.isNilOrEmpty(data) or data:isStudying() or data:isLocked() or not data:isAllConditionOK() then
		return false
	end
	utils.requestServer("foreign_civization.research",
    {{"scienceid", CCInteger:create(scienceId)}},nil,function ( tbl, dict )
		local science = tbl.science
		self:updateScienceServerData(science)
		local queue = dict:objectForKey("queue")
		QueueController:call("addQueueInfo", queue)
		self:getEvent('researchBeganEvent'):emit(tbl.science)
    end)
	return true
end

function ForeignCiviTechController:startResearchForeignCiviByGold( scienceId )
	self:lazyInitXmlData()
	local data = self:getScienceDataById(scienceId)
	if table.isNilOrEmpty(data) or data:isStudying() or data:isLocked() 
	or not data:isScienceConditionOK() or not data:isBuildingConditionOK() or not data:isGoodsConditionOK() then
		return false
	end
	utils.requestServer("foreign_civization.research_by_gold",
    {{"scienceid", CCInteger:create(scienceId)},
	-- {"multySpeedType", CCInteger:create(0)},
	},nil,function ( tbl, dict )
		local science = tbl.science
		self:updateScienceServerData(science)
		local queue = dict:objectForKey("queue")
		QueueController:call("addQueueInfo", queue)
		if tbl.gold then
			local gold = tonumber(tbl.gold)
			local playerInfo = GlobalData:call("getPlayerInfo")
			playerInfo:setProperty("gold", gold)
			CCSafeNotificationCenter:postNotification("city_resources_update")
		end
		self:getEvent('researchBeganEvent'):emit(tbl.science)
    end)
	return true
end

function ForeignCiviTechController:startResearchForeignCiviImmediate( scienceId , multySpeedType, items)
	self:lazyInitXmlData()
	local data = self:getScienceDataById(scienceId)
	if table.isNilOrEmpty(data) or data:isStudying() or data:isLocked() 
	or not data:isScienceConditionOK() or not data:isBuildingConditionOK() or not data:isGoodsConditionOK() then
		return false
	end
	utils.requestServer("foreign_civization.research_immediately",
    {{"scienceid", CCInteger:create(scienceId)},
	{"multySpeedType", CCInteger:create(multySpeedType)},
	{"items", CCString:create(items)},
	},nil,function ( tbl, dict )
		local science = tbl.science
		self:updateScienceServerData(science)
		if tbl.gold then
			local gold = tonumber(tbl.gold)
			local playerInfo = GlobalData:call("getPlayerInfo")
			playerInfo:setProperty("gold", gold)
			CCSafeNotificationCenter:postNotification("city_resources_update")
		end
		self:getEvent('researchBeganEvent'):emit(tbl.science)
    end)
	return true
end

function ForeignCiviTechController:requireResearchMax(type, chapter)
	utils.requestServer("foreign_civization.research_max",
    	{
			{"type", CCInteger:create(type)},
			{"chapter", CCInteger:create(chapter)}
		},nil,
		function ( tbl, dict )
			for index, value in ipairs(tbl.sciences) do
				self:updateScienceServerData(value)
			end
			self:getEvent('researchBeganEvent'):emit(tbl.sciences)
			if tbl.queue then
				local queueInfo = QueueController:call("getQueueInfoByUuid", tbl.queue[1].queue.uuid)
				if nil == queueInfo then
					return
				end
				QueueController:call("startFinishQueue", queueInfo:getProperty("qid"), false)
			end
    end)
end

function ForeignCiviTechController:lazyInitXmlData()
	if self.initXml == false then
		self:initXmlData()
		self:initServerDataCore()
		self.initXml = true
	end
end

function ForeignCiviTechController:initXmlData( )
	local xmlmanager = LocalController:call("DBXMLManager")
    local dict = xmlmanager:call("getGroupByKey", "foreign_civilization_base")
    if nil == dict then
    	return
    end
	local allKeys = dict:allKeys()
	if nil == allKeys then
		return
	end
	local data = arrayToLuaTable(allKeys)
	if nil == data then
		return
	end
	local cnt = #data
	for i=1,cnt do
		local itemId = data[i]
		local newdata = Drequire('game.ForeignCiviTech.ForeignCiviTechModel'):create(itemId)
		self.data[itemId] = newdata
		if self.civiTypes[newdata:getCiviType()] then
			if newdata:isShowNew() and self.civiTypes[newdata:getCiviType()].newShow == false then
				self.civiTypes[newdata:getCiviType()].newShow = newdata:isShowNew()
			end
		else
			self.civiTypes[newdata:getCiviType()] = {name = newdata:getCiviName(), icon = newdata:getCiviIcon(), itemId = itemId, newShow=newdata:isShowNew()}
		end
		self:setCiviToItem(newdata:getCiviType(),itemId)
	end

    local tmp = luaXmlController:getGroupByKey("foreign_civilization_up")
    if nil == tmp then
		return
	end
	for k,v in pairs(tmp) do
		local eleid = v.id
		local itemId = v.science_id
		local lv = tonumber(v.science_lv)
		if nil ~= self.data[itemId] then
			self.data[itemId].lvDetailReference[lv] = eleid
		end
	end
end

function ForeignCiviTechController:getForeignCivilizationChapterXmlData( type, chapter )
	if not self.m_chapterXmlData or #self.m_chapterXmlData == 0 then
		self.m_chapterXmlData = {}
		local cfg = luaXmlController:getGroupByKey("foreign_civilization_chapter") or {}
		for _, v in pairs(cfg) do 
			table.insert(self.m_chapterXmlData,v)
		end
	end
	for index, value in ipairs(self.m_chapterXmlData) do
		if value.civilizationType == type and value.chapter == chapter then
			return value
		end
	end
	return nil
end

function ForeignCiviTechController:setCiviToItem(civiType,itemId )
	local list = self.civiToItem[civiType] 
	if nil== list  then 
		list = {}
	end
	list[#list + 1] = itemId
	self.civiToItem[civiType]  = list
end

function ForeignCiviTechController:showView(  )
    if not self:checkOpen() then
		return
	end
    self:lazyInitXmlData()

	if CCLoadSprite:call("loadDynamicResourceByName", "science") == false then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
		return false
	end

    local view = Drequire("game.ForeignCiviTech.ForeignCiviTechView"):create()
    PopupViewController:addPopupInView(view)
end

function ForeignCiviTechController:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('foreign_civilization_open')
    -- return true
end

function ForeignCiviTechController:checkOpen()
    return self:isActFunOpen()
end

function ForeignCiviTechController:getValidChaperIdsByCiviType( civiType )
	self:lazyInitXmlData()
	if nil == civiType then
		return {}
	end
	
	local ret = {}
	civiType = tostring(civiType)
	local chapterIds = {}
	for k,v in pairs(self.data) do
		if v:getCiviType() == civiType and v:isLocked() == false then
			chapterIds[v:getChapterId()] = true
		end
	end
	for k,_ in pairs(chapterIds) do
		ret[#ret + 1] = k
	end

	table.sort(ret, function ( a, b )
		return tonumber(a) < tonumber(b)
	end)
	return ret
end

-- 获取一个没有解锁的章节
function ForeignCiviTechController:getInvalidPageChapterIdByCiviType( civiType )
	self:lazyInitXmlData()
	local validChapters = {}
	for k,v in pairs(self.data) do
		if v:getCiviType() == civiType and v:isLocked() == false then
			validChapters[v:getChapterId()] = true
		end
	end

	local allChapters = {}
	for k,v in pairs(self.data) do
		if v:getCiviType() == civiType and v:getIsHide() == false then
			allChapters[v:getChapterId()] = true
		end
	end

	local max = math.max(#allChapters, #validChapters)
	for i = 1, max do
		local index = tostring(i)
		if allChapters[index] == true and validChapters[index] ~= true then
			return index
		end
	end

	return nil
end

function ForeignCiviTechController:getValidScienceIdsByChapterCiviType( civiType, chapterId )
	self:lazyInitXmlData()
	if nil == chapterId or nil == civiType then
		return ret
	end
	
	local ret = {}
	chapterId = tostring(chapterId)

	for k,v in pairs(self.data) do
		if v:getIsHide() == false and v:getChapterId() == chapterId and v:getCiviType() == civiType then
			ret[#ret + 1] = k
		end
	end
	
	return ret
end

function ForeignCiviTechController:getScienceDataById( scienceid )
	self:lazyInitXmlData()
	if nil == scienceid then
		return nil
	end
	scienceid = tostring(scienceid)
	return self.data[scienceid]
end

function ForeignCiviTechController:initServerData( dict )
	if nil == dict then
		return
	end
	local foreigen_sciences = dict:objectForKey("foreigen_sciences")
	if foreigen_sciences == nil then
		return
	end
	foreigen_sciences = tolua.cast(foreigen_sciences, "CCArray")
	self.serverData = arrayToLuaTable(foreigen_sciences)
end

function ForeignCiviTechController:initServerDataCore()
	if table.isNilOrEmpty(self.serverData) then
		return
	end
	local data = self.serverData
	for _,v in ipairs(data) do
		self:updateScienceServerData(v)
	end
end

-- 同步某一个科技的信息
function ForeignCiviTechController:updateScienceServerData( science )
	if table.isNilOrEmpty(science) then
		return
	end
	local scienceid = science.id
	local data = self.data[scienceid]
	if nil ~= data then
		data:updateServerData(science)
	end
end

function ForeignCiviTechController:endFinishQueue(dict)
	if nil == dict then
		return
	end
	self:lazyInitXmlData()
	local data = dictToLuaTable(dict)
	local science = data.itemObj.science
	if data.itemObj and science then
		local scienceid = science.id
		local scienceData = self.data[scienceid]
		if scienceData then
			scienceData:updateServerData(science)
			self:getEvent('finishSearchEvent'):emit(science)
		end
	end
end

function ForeignCiviTechController:endCDSearch( dict )
	if nil == dict then
		return
	end
	self:lazyInitXmlData()
	local data = dictToLuaTable(dict)
	local itemObj = data.itemObj
	if table.isNilOrEmpty(itemObj) then
		return
	end
	local science = itemObj.science
	self:updateScienceServerData(science)
	self:getEvent('endCDSearchEvent'):emit(science)
end

function ForeignCiviTechController:getCiviNameByCiviType( civiType )
	self:lazyInitXmlData()
	if nil == civiType then
		return ""
	end

	local civiName = self.civiTypes[civiType]["name"]
	if nil == civiName then
		return ""
	end

	return civiName
end

function ForeignCiviTechController:getCiviIconByCiviType( civiType )
	self:lazyInitXmlData()
	if nil == civiType then
		return ""
	end

	local civiIcon = self.civiTypes[civiType]["icon"]
	if nil == civiIcon then
		return ""
	end

	return civiIcon .. '.png'
end

function ForeignCiviTechController:getValidCiviTypes(  )
	self:lazyInitXmlData()
	local ret = {}

	local civiTypes = {}
	for k,v in pairs(self.data) do
		if v:isLocked() == false then
			local civiType = v:getCiviType()
			civiTypes[civiType] = true
		end
	end

	local openCheckTbl = {
		['0'] = CCCommonUtilsForLua:isFunOpenByKey("foreign_civilization_inherit_open"),
        ['2'] = CCCommonUtilsForLua:isFunOpenByKey("foreign_civilization_atlantis_open"),
        ['3'] = CCCommonUtilsForLua:isFunOpenByKey("foreign_civilization_ada_open"),
        ['4'] = CCCommonUtilsForLua:isFunOpenByKey("foreign_civilization_frost_open")
    }

	for k,_ in pairs(civiTypes) do
		if openCheckTbl[k] == nil or openCheckTbl[k] then
			ret[#ret + 1] = k
		end
	end

	table.sort(ret, function ( a, b )
		return tonumber(a) > tonumber(b)
	end)
	return ret
end

function ForeignCiviTechController:isHaveScienceByScienceIdLevel( scienceId, level )
	self:lazyInitXmlData()
	local data = self:getScienceDataById(scienceId)
	if nil == data then
		return false
	end
	if data:getCurLevel() >= level then
		return true
	end
	return false
end

-- 获取正在升级的高级科技的数据 如果当前没有在研究 就返回nil
function ForeignCiviTechController:getCurResearchingTechData(  )
	self:lazyInitXmlData()
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FOREIGN_CIVI_TECH)
	local qinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid < QID_MAX and qinfo then
		local ssid = qinfo:getProperty("itemId")
		local ssdata = self:getScienceDataById(ssid)
		if nil ~= ssdata then
			return ssdata
		end
	end

	return nil
end

function ForeignCiviTechController:getChapterProcess( civiType, chapterId )
    local scienceIds = self:getValidScienceIdsByChapterCiviType(civiType, chapterId)
	local totalLv = 0
	local curLv = 0
	for _,id in ipairs(scienceIds) do
		local sdata = self:getScienceDataById(id)
        if sdata then
            totalLv = totalLv + sdata:getMaxLv()
			curLv = curLv + sdata:getCurLevel()
        end
	end
	return curLv / totalLv
end

function ForeignCiviTechController:openUpView(scienceId,type)
    local view = Drequire("game.ForeignCiviTech.ForeignCiviTechUpView"):create(scienceId,type)
    PopupViewController:addPopupView(view)
end

-- 外来文明战力
function ForeignCiviTechController:getSciencePower(scienceId, scienceLv)
	local summary = PowerCtrl:getInstance():getSummary("All_ForeignCivi")
	local power = summary:summaryScience(scienceId, scienceLv)
	return power
end

return ForeignCiviTechController