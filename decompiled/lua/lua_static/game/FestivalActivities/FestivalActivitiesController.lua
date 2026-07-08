local FestivalActivitiesController = class("FestivalActivitiesController")

--分享活动
FESTIVAL_SHARE_TYPE = 1
--答题活动
FESTIVAL_QUESTION_TYPE = 2
--英雄活动
FESTIVAL_HERO_TYPE = 3
--碰运气活动
FESTIVAL_LOTTERY_TYPE = 4
--野怪活动
FESTIVAL_MONSTER_TYPE = 5
--战友招募
FESTIVAL_COMRADE_RECALL_TYPE = 12
--联盟召回(战友招募子活动)
FESTIVAL_ALLIANCE_RECALL_TYPE = 25
--好感度活动(异国旅人)
FESTIVAL_FAVORABILITY_TYPE = 27

local ENTRANCE = {
	Festival = '0',--活动
	Welfare = '1',--日常
}

-- 活动列表 key=type value=ids
local ActivityTbl = {
	["5"] = {"57325", },
}


local FestivalActivitiesInstance = FestivalActivitiesInstance or nil
function FestivalActivitiesController.getInstance()
	if FestivalActivitiesInstance == nil then
		FestivalActivitiesInstance = FestivalActivitiesController.new()
	end
	return FestivalActivitiesInstance
end

function FestivalActivitiesController:ctor()
	self.m_openFestivalId = ""
	self.m_festivalActivitiesTbl = {}
	local festival_activities = CCCommonUtilsForLua:getGroupByKey("festival_activities")
	for _, v in pairs(festival_activities) do
		local tbl = {}
		tbl["headline"]             = v.headline or ""
		tbl["activity_id"]          = string.split(v.activity_id, "|")
		tbl["activity_type"]		= string.split(v.type, "|")
		tbl["activity_switch"]      = string.split(v.activity_switch, "|")
		tbl["title"]                = string.split(v.title, "|")
		tbl["subtitle"]             = string.split(v.subtitle, "|")
		tbl["icon"]                 = string.split(v.icon, "|")
		tbl["iconSpine"]            = string.split(v.iconSpine, ";")
		tbl["iconParticle"]         = string.split(v.iconParticle, "|")
		tbl["iconParticlePos"]      = string.split(v.iconParticlePos, "|")
		tbl["npc_icon"]             = v.npc_icon or ""
		tbl["npc_icon_pos"]         = string.split(v.npc_icon_pos, ",")
		tbl["dynamicRes"]			= v.dynamicRes or "halloween_face"
		tbl["npc_position_longyi"]  = string.split(v.npc_position_longyi, ",")
		tbl["npc_position_weijing"] = string.split(v.npc_position_weijing, ",")
		tbl["npc_position_dahe"]    = string.split(v.npc_position_dahe, ",")
		tbl["npc_position_huaxia"]  = string.split(v.npc_position_huaxia, ",")
		tbl["npc_position_arab"]  	= string.split(v.npc_position_arab or "", ",")
		tbl["npc_json"]             = v.npc_json or ""
		tbl["npc_altas"]            = v.npc_altas or ""
        tbl["npc_spine_name"]            = v.npc_spine_name or ""
		tbl["npc_activity"]         = v.npc_activity or ""
		tbl["npc_skeleton_pos"]     = string.split(v.npc_skeleton_pos, ",")
		tbl["npc_particle"]         = string.split(v.npc_particle, "|")
		tbl["npc_particle_path"]    = v.npc_particle_path or ""
		tbl["npc_particle_pos"]     = string.split(v.npc_particle_pos, "|")
		tbl["npc_particle_level"]   = string.split(v.npc_particle_level, "|")
		tbl["special_area"]         = (tonumber(v.special_area) == 1) and true or false
		tbl["show_level"]           = tonumber(v.show_level) or 0
		tbl["advice_version"]		= v.advice_version or "2.14.0"
		tbl['entrance']             = {}
		-----活动  festival_info = "type|switch|title|subTitle"
		tbl.activity_idTbl_index = {}
		if next(tbl.activity_id) ~= nil and #tbl.activity_id > 0 then
			for i,v in ipairs(tbl.activity_id) do
			    local festival_info =  string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", v, "festival_info"),"|")
			    
			    if next(festival_info) ~= nil and #festival_info > 3 then
                   tbl["activity_type"][i] = festival_info[1]
                   tbl["activity_switch"][i] = festival_info[2]
                   tbl["title"][i] = festival_info[3]
                   tbl["subtitle"][i]  = festival_info[4]
				end 
				tbl.activity_idTbl_index[v] = i
				-- 显示入口的位置 0右上角活动 1日常活动
				local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", v, "entrance")
				if string.isNilOrEmpty(entrance) then
					entrance = ENTRANCE.Festival
				end
				tbl['entrance'][i] = entrance
		    end
        end
		self.m_festivalActivitiesTbl[v.id] = tbl
	end
end

function FestivalActivitiesController:pureData()
	FestivalActivitiesInstance = nil
end

function FestivalActivitiesController:isFestivalUseNewUI2(festId)
	local festivalId = festId or self:getOpenFestivalId()
	local isNewVersion = CCCommonUtilsForLua:getPropByIdGroup("festival_activities", tostring(festivalId), "ui_version") == "2"
	return isNewVersion
end 

function FestivalActivitiesController:getActHelpInfo(activityId)
	if activityId then 
		return CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tostring(activityId), "desc_info")
	end
	return nil
end

-- 找到一个开启的节日活动，需要前端配置表保证同一时间只有一个开启
function FestivalActivitiesController:getOpenFestivalId()
	if self.m_openFestivalId == "" then
		local tbl = {}
		for k, _ in pairs(self.m_festivalActivitiesTbl) do
			if self:isFestivalOpenById(k) then
				tbl[#tbl + 1] = k
			end
		end
		if #tbl > 1 then
			table.sort(tbl, function(a, b)
				local x = self.m_festivalActivitiesTbl[a].show_level
				local y = self.m_festivalActivitiesTbl[b].show_level
				if x ~= y then
					return x > y
				else
					return tonumber(a) < tonumber(b)
				end
			end)
		end
		if #tbl > 0 then
			self.m_openFestivalId = tbl[1]

			-- 新增资源下载
			local tbl = CCCommonUtilsForLua:getPropDictByIdGroup("festival_activities", tbl[1])
			if tbl.dynamicMd5 and tbl.dynamicAndroidmd5 and tbl.dynamicDown_level then
				-- 有资源需要下载
				local dynamicResTbl = string.split(tbl.dynamicRes or "", ";")
				local md5Tbl 
				if isAndroid() then
					md5Tbl = string.split(tbl.dynamicAndroidmd5 or "", ";")
				else
					md5Tbl = string.split(tbl.dynamicMd5 or "", ";")
				end
				-- dynamicDown_level 活动类直接下载
				for idx, resName in pairs(dynamicResTbl) do
					if resName ~= "" and md5Tbl[idx] and md5Tbl[idx] ~= "" then
						DynamicResourceController2:call("initFunPackResource", resName, md5Tbl[idx], 1, idx)
					end
				end
			end
            --有新地区的资源
			local config = self:getCountryAnimationConfig() 
	        if config then
		      
		          if config["dynamicMd5"] and config["dynamicAndroidmd5"]  then
						-- 有资源需要下载
						
						local md5
						if isAndroid() then
							md5 =   config["dynamicAndroidmd5"] 
						else
							md5 =  config["dynamicMd5"]
						end

						if  config["dynamicRes"] ~= "" then
							 
							DynamicResourceController2:call("initFunPackResource", config["dynamicRes"], md5, 1, 1)
						end
						
			       end
		         
			end
			
			self:downloadActRes()
		end
	end
	return self.m_openFestivalId
end
--请求下载单个活动资源
function FestivalActivitiesController:downloadActRes()
	if  self.m_openFestivalId == "" then return end
	local data = self.m_festivalActivitiesTbl[tostring(self.m_openFestivalId)]
	if not data then return end
    for i, v in ipairs(data.activity_id) do
	   if self:isActivityOpenById(v) then
		  local dynamicMd5 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicMd5")
		  local dynamicAndroidmd5 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicAndroidmd5")
		  local dynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicRes")
		  local downLevel = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "down_level")
		  local md5 = isAndroid() and dynamicAndroidmd5 or dynamicMd5
		  if md5 ~= "" and dynamicRes ~= "" and downLevel ~= "" and not DynamicResourceController2:call("checkDynamicResource", dynamicRes) then
			 DynamicResourceController2:call("initFunPackResource", dynamicRes, md5, tonumber(downLevel), 1)
		  end
		end
    end
	
end
function FestivalActivitiesController:getOpenFestivalConfig()
	local id = self:getOpenFestivalId()
	return self:getFestivalConfigById(id)
end

function FestivalActivitiesController:getFestivalConfigById(id)
	return self.m_festivalActivitiesTbl[tostring(id)] or nil
end

function FestivalActivitiesController:isFestivalActivityOpenById(festivalId, activityId)
	local tbl = {}
	festivalId = tostring(festivalId) 
	if self.m_festivalActivitiesTbl[festivalId] then
		tbl = self.m_festivalActivitiesTbl[festivalId].activity_idTbl_index
	end

	if tbl[activityId] and self:isActivityOpenById(activityId) then
		return true
	end
	
	return false
end

function FestivalActivitiesController:isFestivalOpenById(id)
	local tbl = {}

	if self.m_festivalActivitiesTbl[tostring(id)] then
		tbl = self.m_festivalActivitiesTbl[tostring(id)].activity_id
	end
	
	for _, v in pairs(tbl) do
		if self:isActivityOpenById(v) then
			return true
		end
	end
	return false
end

function FestivalActivitiesController:isActivityOpenById(id)
	if self:isActivityFunOpenById(id) then
		local actType = self:getActivityTypeById(id)
		if atoi(actType) == FESTIVAL_ALLIANCE_RECALL_TYPE then
			id = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", id, "para1")
		end
		local act = ActivityController:call("getActObj", tostring(id))
		if act then
			local startTime = act:getProperty("startTime")
			local endTime = act:getProperty("endTime")
			local now = getWorldTime()
			if startTime <= now and now < endTime then
				return true
			end
		end
	end
	return false
end

-- 活动是否在日常中显示
function FestivalActivitiesController:isActivityOpenInWelfareById(id)
	-- 这个判断不对，之后id会删掉
	id = tostring(id)
	for _, v in pairs(self.m_festivalActivitiesTbl) do
		local index = v.activity_idTbl_index[id]
		if index then
			local switch = v.activity_switch[index] or ""
			local entrance = v.entrance[index] or ENTRANCE.Festival
			if entrance == ENTRANCE.Welfare and (switch == "" or CCCommonUtilsForLua:isFunOpenByKey(switch)) then
				local act = ActivityController:call("getActObj", tostring(id))
				if act then
					local startTime = act:getProperty("startTime")
					local endTime = act:getProperty("endTime")
					local now = getWorldTime()
					if startTime <= now and now < endTime then
						return true
					end
				end
			end
		end
	end

	return false
end

--战友招募活动是否开启
function FestivalActivitiesController:isRecruitActivityOpen()
	local festId = self:getOpenFestivalId()
	local tbl = {}
	local atype = {}
	if self.m_festivalActivitiesTbl[tostring(festId)] then
		tbl = self.m_festivalActivitiesTbl[tostring(festId)].activity_id
		atype = self.m_festivalActivitiesTbl[tostring(festId)].activity_type
	end

	for index, actId in ipairs(tbl) do
		if atoi(atype[index]) == FESTIVAL_COMRADE_RECALL_TYPE and self:isActivityOpenById(actId) then
			return true, festId, actId
		end
	end
	return false
end

--联盟召回活动是否开启
function FestivalActivitiesController:isAllianceRecallActivityOpen()
	if PlayerInfoController:isInAlliance() then
		local festId = tostring(self:getOpenFestivalId())
		local tbl = {}
		local atype = {}
		if self.m_festivalActivitiesTbl[festId] then
			tbl = self.m_festivalActivitiesTbl[festId].activity_id
			atype = self.m_festivalActivitiesTbl[festId].activity_type
		end
		for index, actId in ipairs(tbl) do
			if atoi(atype[index]) == FESTIVAL_ALLIANCE_RECALL_TYPE then
				local fatherActId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "para1")
				if self:isActivityOpenById(fatherActId) then
					return true, festId, actId
				end
			end
		end
	end
	return false
end

function FestivalActivitiesController:isActivityFunOpenById(id)
	id = tostring(id)
	for _, v in pairs(self.m_festivalActivitiesTbl) do
		local index = v.activity_idTbl_index[id]
		if index then
			local switch = v.activity_switch[index] or ""
			local entrance = v.entrance[index] or ENTRANCE.Festival
			return entrance == ENTRANCE.Festival and (switch == "" or CCCommonUtilsForLua:isFunOpenByKey(switch))
		end
	end
	return false
end

function FestivalActivitiesController:getActivityStartAndEndTime(id)
	local startTime = 0
	local endTime = 0

	local actType = self:getActivityTypeById(id)
	if atoi(actType) == FESTIVAL_ALLIANCE_RECALL_TYPE then
		id = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", id, "para1")
	end
	local act = ActivityController:call("getActObj", tostring(id))
	if act then
		startTime = act:getProperty("startTime")
		endTime = act:getProperty("endTime")
	end
	return startTime, endTime
end

function FestivalActivitiesController:getActivityTypeById(id)
	local id_ = tostring(id)
	for _, v in pairs(self.m_festivalActivitiesTbl) do
		local index = v.activity_idTbl_index[id]
		if index then
			local type = v.activity_type[index]
			if type then
				return type
			else
				break
			end
		end
	end
	for k, v in pairs(ActivityTbl) do
		for _, v2 in pairs(v) do
			if v2 == id_ then
				return k
			end
		end
	end
	return ""
end

function FestivalActivitiesController:getActivityState(id)
	if self:isActivityFunOpenById(id) then
		local now = getWorldTime()
		local startTime, endTime = self:getActivityStartAndEndTime(id)
		if startTime <= now and now < endTime then
			return 0 -- 进行中
		elseif startTime < endTime and endTime <= now then
			return 2 -- 已结束
		else
			return 1 -- 未开始或者没有数据
		end
	else
		return 3 -- 未开启
	end
end

--异国旅人好感度活动判断点击Npc是否弹出 聊天 和 好感按钮
function FestivalActivitiesController:isShowNodeIcon(festId)
	festId = tostring(festId)
	if self.m_festivalActivitiesTbl[festId] then
		local actIdTable = self.m_festivalActivitiesTbl[festId].activity_id
		local actTypeTable = self.m_festivalActivitiesTbl[festId].activity_type
		
		for index, actId in ipairs(actIdTable) do
			if (atoi(actTypeTable[index]) == FESTIVAL_FAVORABILITY_TYPE)  and self:isActivityOpenById(actId) then
				return true, actId
			end
		end
	end
	return false
end

--节日活动作用号
function FestivalActivitiesController:getEffectValueByNum(num)
	local value = 0
	if self.m_openFestivalId ~= "" and self.m_festivalActivitiesTbl[tostring(self.m_openFestivalId)] then
		local actTypes = self.m_festivalActivitiesTbl[tostring(self.m_openFestivalId)].activity_type
		for index, actType in ipairs(actTypes) do
			local actControl = require("game.FestivalActivities.FestivalActivitiesCommandHelper"):getActivityControllerByType(actType)
			if actControl and actControl.getEffectValueByNum then
				value = value + actControl:getEffectValueByNum(num)
			end
		end
	end
	return value
end

--获得特殊地区的  配置（标题动画等）
function FestivalActivitiesController:getCountryAnimationConfig()   

    local  specialStr =  CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities", self.m_openFestivalId, "specialTitleUI") 
    if   specialStr == "" then
    	 self.countryConfig = nil
    	 return  self.countryConfig
    end
   if self.countryConfig then
   	   return self.countryConfig
   end
	--判断  是否有特殊地区头图展示
   local specialIndex = ""

   --local  specialStr = "IN"  
  
   	   local playerInfo =GlobalData:call("shared"):getProperty("playerInfo")
       local country = playerInfo:call("getRegCountry") 
     
       --local country = "IN"
   	   local special = string.split(specialStr,"|")
   	   for i=1,#special do
   	       local countries = string.split(special[i],",")
   	       for j=1,#countries do
   	       	   if country == countries[j] then
                  specialIndex = i
   	       	   	  break
   	       	   end
   	       end
   	   end
   

    self.countryConfig = {}


    self.countryConfig["uiAnimation"] = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities",  self.m_openFestivalId, "uiAnimation"..specialIndex)
    self.countryConfig["uiEffect"] = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities",  self.m_openFestivalId, "uiEffect"..specialIndex)
    self.countryConfig["uiPicture"] = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities",  self.m_openFestivalId, "uiPicture"..specialIndex)

    self.countryConfig["dynamicMd5"] = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities",  self.m_openFestivalId, "dynamicMd5"..specialIndex)
    self.countryConfig["dynamicAndroidmd5"] = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities",  self.m_openFestivalId, "dynamicAndroidmd5"..specialIndex)
    self.countryConfig["dynamicRes"] = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities",  self.m_openFestivalId, "dynamicRes"..specialIndex)

    local icon = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities",  self.m_openFestivalId, "icon"..specialIndex)
    local iconParticle = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities",  self.m_openFestivalId, "iconParticle"..specialIndex)
    local iconSpine = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities",  self.m_openFestivalId, "iconSpine"..specialIndex)
    local iconParticlePos = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities",  self.m_openFestivalId, "iconParticlePos"..specialIndex)

    self.countryConfig["icon"] = string.split(icon, "|")
    self.countryConfig["iconSpine"] = string.split(iconSpine, ";")
    self.countryConfig["iconParticle"] = string.split(iconParticle, "|")
    self.countryConfig["iconParticlePos"] = string.split(iconParticlePos, "|")
   
   
   return self.countryConfig
end

return FestivalActivitiesController
