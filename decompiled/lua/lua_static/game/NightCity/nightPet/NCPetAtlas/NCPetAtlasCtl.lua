--魔宠图鉴
local NCPetAtlasCtl = class("NCPetAtlasCtl")
local _NCPetAtlasInstance = nil
--任务属性cell
PET_ATLAS_EFFECT_CELL={
    TASK = 1,--任务cell
    EFFECT = 2,--作用号CELL
    PET = 3,--宠物任务cell
}
PET_ATLAS_STATUS={
    NOT_ACTIVITE = 0,--未激活
    ACTIVITE = 1,--已激活
    NOT_HAVE = 2,--未拥有
}
function NCPetAtlasCtl.getInstance()
    if not _NCPetAtlasInstance then
        _NCPetAtlasInstance = NCPetAtlasCtl.new()
    end

    return _NCPetAtlasInstance
end

function NCPetAtlasCtl:ctor()
   self.fettersConfig = {} --羁绊前端表
   self.fettersId = {}--羁绊展示id列表
   self.petIdKey = {}--宠物ID 和 羁绊id对应关系，主要对应服务器数据和表数据
   self.fettersList ={} --服务器返回的数据 
   self:initConfig()

   ---新获得的属性
   self.newEffect = {}
end

function NCPetAtlasCtl:initConfig()
   
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("night_pet_fetters")
    for k,v in pairs(_xmlData or {}) do
         --id，name,ad_pic
        if v.visible == "1" then
            v.pet_id = string.split(v.pet_id,";")
            for i,petId in ipairs(v.pet_id) do
                self.petIdKey[petId] = v.id
            end
            self.fettersConfig[v.id] = v
            self.fettersConfig[v.id].effects = {}
            table.insert( self.fettersId ,v.id)
        end

    end
    table.sort( self.fettersId ,function(a,b)
        return a < b
    end)
    local _xmlEffect = CCCommonUtilsForLua:getGroupByKey("night_pet_fetters_effect")
    for k,v in pairs(_xmlEffect or {}) do
        --id ,dialogId,effect_level,condition_type,condition_value,effect_id,effect_value
        v.condition_value = string.split(v.condition_value,";")
        local temp  = string.split( v.effect_id,"|")
        v.effect_id = {}
        for i,effectIdStr in ipairs(temp) do
            local effectId = string.split(effectIdStr,";")
            --取第一个
            table.insert(v.effect_id, effectId[1])
        end
        v.effect_value = string.split( v.effect_value,"|")
        
        if  self.fettersConfig[v.group_id] then
            table.insert(self.fettersConfig[v.group_id].effects,v)
        end
        
    end
    --羁绊任务 排序
    for k,v in pairs(self.fettersConfig) do
        table.sort(v.effects,function(a,b)
         local effectLvA = tonumber(a.effect_level)
         local effectLvB = tonumber(b.effect_level)
          return effectLvA < effectLvB
       end) 
    end
end
--获得羁绊服务器，配置数据
function NCPetAtlasCtl:getFettersInfoConfigById(id)
    local config =  self.fettersConfig[id]
    local info = self.fettersList[id]
   return info,config
end
--获得任务配置
function NCPetAtlasCtl:getEffectConfigByID(Id,petId)
     if  self.fettersConfig[Id] then
        for i,v in ipairs(self.fettersConfig[Id].effects) do
            v.petId = petId
        end
        return self.fettersConfig[Id].effects
     end
end
--获得服务器任务状态数据
function NCPetAtlasCtl:getEffectInfoByIdLevel(Id,effectLevel)
    if  self.fettersList[Id] then
        return  self.fettersList[Id].effectStatus[effectLevel]
    end
end
--生效属性描述
function NCPetAtlasCtl:getEffectDesc(effectConfig)
  
    local effectDesc = {}
    local effectInfo = self:getEffectInfoByIdLevel(effectConfig.group_id,effectConfig.effect_level)
    for i,v in ipairs(effectConfig.effect_id) do
        local format1 = CCCommonUtilsForLua:call("getEffPM",v)
        local format2 = CCCommonUtilsForLua:call("getEffFormat",v)
        local value = format2 ~= "" and effectConfig.effect_value[i] or effectConfig.effect_value[i]
        local desc = getLang(effectConfig.effect_dialogId)..format1..value..format2
        local data = { isActive = effectInfo.isActive == PET_ATLAS_STATUS.ACTIVITE,desc = desc}
        table.insert(effectDesc,data)
    end
    return effectDesc
end
--获得任务进度
function NCPetAtlasCtl:getTaskPro(id,effectLevel)
 
    local effectInfo = self:getEffectInfoByIdLevel(id,effectLevel)
    if not effectInfo then return end
   
    local now = effectInfo.activePetId ~= "" and #string.split(effectInfo.activePetId,";") or 0
    local all = self.fettersConfig[id].pet_id
    return now, #all
end


--主界面信息
function NCPetAtlasCtl:reqData()
    utils.requestServer( 'nightPetFetters.list', 
            {{"activityId",CCString:create(self.actId)}}, nil, function ( tbl )
              
               self:parseData(tbl)
               
            end ,nil)

end
function NCPetAtlasCtl:parseData(tbl)
    --dump(tbl,"NCPetAtlasCtl:parseData------",10)
    if tbl.fettersList then
       self.fettersList = {}
        for i,v in ipairs(tbl.fettersList) do
            local data =  {petStatus = {},effectStatus = {}}
            self:parseObj(v,data)
         
            self.fettersList[data.id] = data
           
        end
    end
    CCSafeNotificationCenter:postNotification("NCPetAtlas_refresh")
    local buildingKey = "451000"
    CCSafeNotificationCenter:postNotification("NCFunBuildBtn_redP_refresh",CCString:create(buildingKey))
end

function NCPetAtlasCtl:parseObj(v,obj)
   for j,value in ipairs(v.petInfoList) do
        --petId 宠物ID
        -- status 宠物 0 未激活 1 已激活 2 未拥有 
        obj.petStatus[value.petId] = tonumber(value.status)
        if self.petIdKey[value.petId] then
            obj.id = self.petIdKey[value.petId]
        end
    end
  
    for j,value in ipairs(v.effectInfoList) do
        --isActive 0 未激活 1 激活
        --activePetId 生效的宠物id string 分号分割
        obj.effectStatus[value.effectLevel] = {isActive = tonumber(value.isActive),activePetId = value.activePetId}
    end
end

--激活
function NCPetAtlasCtl:reqActivite(petId)
    utils.requestServer( 'nightPetFetters.activation', 
            {{"petId",CCString:create(petId)}}, nil, function ( tbl )
               local id = self.petIdKey[petId]
               local data = self.fettersList[id]
               self:parseNewEffect(tbl.petInfoList,data)
               self:parseObj(tbl.petInfoList,data)
               CCSafeNotificationCenter:postNotification("NCPetAtlas_refresh")
               
             end ,nil)
end
--判断放入后，是否有新生效的羁绊属性
function NCPetAtlasCtl:parseNewEffect(newtbl,data)
    --检测是否有新属性激活
    local id = data.id
    for i,v in ipairs(newtbl.effectInfoList) do
        local isActive = tonumber(v.isActive)
        local oldStatus = data.effectStatus[v.effectLevel]
        if isActive == PET_ATLAS_STATUS.ACTIVITE and oldStatus.isActive == PET_ATLAS_STATUS.NOT_ACTIVITE then
            --新激活的
            if not self.newEffect[id] then
                self.newEffect[id] = {}
            end
            self.newEffect[id][v.effectLevel] = 1
        end
    end
end
--推送的新生效羁绊属性
function NCPetAtlasCtl:pushNightPetFetters(tbl)
    local fettersId = tbl.fettersId
    local effectLevel = string.split(tbl.effectLevel,";")
    if not self.newEffect[fettersId] then
        self.newEffect[fettersId] = {}
    end
    for i,v in ipairs(effectLevel) do
        self.newEffect[fettersId][v] = 1
    end
   
end

--小红点
function NCPetAtlasCtl:getRedCnt()
    local redpoint = 0
    if table.isNilOrEmpty(self.fettersList)   then
        self:reqData()
        return redpoint
    end
    for k,v in pairs(self.fettersList) do
        redpoint = redpoint + self:getFettersActiviteRedp(k)
    end
  
    return redpoint 
end
--单个羁绊可激活的宠物小红点数
function NCPetAtlasCtl:getFettersActiviteRedp(id)
    local redpoint = 0
    local fettersInfo = self.fettersList[id]
    if not fettersInfo then
        return redpoint
    end
    for petId,status in pairs(fettersInfo.petStatus) do
        if status == 0 then
            redpoint = redpoint + 1
        end
    end
    return redpoint
end


function NCPetAtlasCtl:isOpen( ... )
   
    --永夜堡达到20级
    local now = NCFunBuildController:getInstance():getBuildLevel(FUN_NC_BUILD_MAIN_ID)
    local need = 20
    if now < need then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52237391", need))
        return false
    end
    if  not CCCommonUtilsForLua:isFunOpenByKey("night_pet_fetters") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return false
    end
   
    return true
end

function NCPetAtlasCtl:showPopView()
    if self:isOpen() then
        --进入功能打点
        LogController:postEventLog("NC_PET_ATLAS_LOG", {tag = "openView",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
        local view = Drequire("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasView"):create()
        PopupViewController:addPopupInView(view)
    end

end

function NCPetAtlasCtl:purge()
    _NCPetAtlasInstance = nil
end

return NCPetAtlasCtl
