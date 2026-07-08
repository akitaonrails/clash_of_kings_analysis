--宠物契约召唤控制类
local NCPetConTractCallCtl = class("NCPetConTractCallCtl")
local _NCPetConTractCallInstance = nil

function NCPetConTractCallCtl.getInstance()
    if  _NCPetConTractCallInstance == nil then
        _NCPetConTractCallInstance = NCPetConTractCallCtl.new()
    end
    return _NCPetConTractCallInstance
end

function NCPetConTractCallCtl:ctor()
    self.petModel = NCPetController:getInstance():getPetModel()
    self.firstUnlockItemIds = {}
    self:initConfig()
end

function NCPetConTractCallCtl:purge()
   _NCPetConTractCallInstance = nil
end

function NCPetConTractCallCtl:initConfig()
    self.rewardPool = {}
    self.itemIds = {}
    self.unlcokMap = {}
    local _rewardXmlData = CCCommonUtilsForLua:getGroupByKey("night_pet_Jackpot")
    for k,v in pairs(_rewardXmlData or {}) do
        --id,itemId,rate,rewardId
        if not  self.rewardPool[v.itemId] then
           self.rewardPool[v.itemId] = {rewards = {},order = tonumber(v.order or 0),special = v.special }
        end
        local rates = string.split(v.rate,",")
        local color = string.split(v.color,"|")
        local name = string.split(v.name,"|")
        for i,rate in ipairs(rates) do
            local info = {name = name[i],rate = rate,color = color[i]}
            local goodsIds = string.split(v["reward"..i],"|")
             info.rewards = {}
            for j,itemId in ipairs(goodsIds) do
                local reward = {quiz =1,itemId = itemId}
                table.insert(info.rewards,reward)
            end
          
            table.insert( self.rewardPool[v.itemId].rewards,info)
        end
        table.insert(self.itemIds,v.itemId)
        self.unlcokMap[v.itemId] = k
    end
    --限定活动表数据
    local _limitXml = CCCommonUtilsForLua:getGroupByKey("night_pet_call_limit_act")
    self.limitActConfig = {}
    for k,v in pairs(_limitXml) do
        --v.petId = "52260921;52260922;52260923"
        if  v.petId ~= "" then 
            local petIds = string.split(v.petId,";")
            local petDesc = string.split(v.petDesc,";")
            local resId = string.split(v.resId,";")
            v.petData ={}
            for i,petId in ipairs(petIds) do
                table.insert( v.petData,{petId = petId,itemId = v.itemId,dialog = petDesc[i],resId = resId[i]})
            end
        end
        self.limitActConfig[v.itemId] = v
    end
end

function NCPetConTractCallCtl:getRewardTitleData()
    self:sortItems()
    self.rewardTitle = {}
    for i,v in ipairs( self.itemIds ) do
        local name = getLang(CCCommonUtilsForLua:getPropByIdGroup("goods",v, "name"))
        local data  = {title = name,itemId = v,isSelect = i == 1}
        table.insert( self.rewardTitle,data)
    end
    return  self.rewardTitle 
end

--召唤
function NCPetConTractCallCtl:reqCall(itemId,num,successCallBack)
    utils.requestServer( 'nightPetRecipe.draw', 
            {{"itemId",CCString:create(itemId)},{"num",CCInteger:create(num)}}, nil, function ( tbl )
               -- dump(tbl,"NCPetConTractCallCtl-----",10)
                self.resultData = {}
                self.pets = {}
                self:parseResult(tbl)
                if successCallBack then
                    successCallBack()
                end
  
           end ,nil)
end

function NCPetConTractCallCtl:parseResult(tbl)
    local petCtl = NCPetController:getInstance()
    local petModel = petCtl:getPetModel()
     --获得的宠物
    if tbl.pets then
        --特殊展示pet
        self.pets = {}
        --更新宠物数据
        petModel:parseDrawTrain(tbl)
        for i,v in ipairs(tbl.pets) do
            local pet = {petId = v.baseId}
            table.insert(self.pets,pet)
            table.insert(self.resultData,pet)
        end
    end
         --已经存在的宠物 转换的道具
    if tbl.existPets then
        for i,v in ipairs(tbl.existPets) do
            if v.petId then
                table.insert(self.pets,{petId = v.petId,isExist = true})
            end
            table.insert(self.resultData,{type = "7",value = {itemId = v.itemId,count = v.count}})
        end
    end
    --reward的奖励，是个数组
    if tbl.items then
        local list = {}
        for i,v in ipairs(tbl.items) do
            table.insert( self.resultData,v)
        end
    end
end
--请求限定活动数据
function NCPetConTractCallCtl:reqLimitActData(successCallBack)
    utils.requestServer( 'magic_pet_draw_activity.data', 
    {}, nil, function ( tbl )
       -- dump(tbl,"NCPetConTractCallCtl-----",10)
       self:parseLimitData(tbl)
       if successCallBack then
           successCallBack()
       end

   end ,nil)
end
function NCPetConTractCallCtl:parseLimitData(tbl)
    
    if tbl.isOpen and tbl.isOpen == "1" then
        --活动开启
        self.limitData = {}
        local function insertItem(items,limitData)
            if items ~= "" then
                local itemIds = string.split(items,";")
                for i,v in ipairs(itemIds) do
                    local data =  {itemId = v,startTime = tonumber(tbl.start or 0 ),endTime = tonumber(tbl.endTime or 0)}
                    table.insert( limitData,data)
                end
            end
        end 
        if tbl.items and tbl.specialItems then
           insertItem(tbl.items,self.limitData)
        end
        
    end
end
--获得活动期间界面展示的宠物数据
function NCPetConTractCallCtl:getLimitActConfig(itemId)
    local config =  self.limitActConfig[itemId]
    local petData = config and config.petData
    return config,petData
end

--道具是否否用
function NCPetConTractCallCtl:isItemEnough(itemId,need,callBack)
    local count = getToolCount(itemId)
    local isEnough = count >= need
    if  isEnough then
        return isEnough
    end
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
    if view then
        PopupViewController:addPopupView(view)
    else
        LuaController:flyHint("", "", getLang("102198"))--102198=道具不足
    end
     return isEnough
end
--是否是活动期间内 特殊石头（活动期间时间外不能点击）
function NCPetConTractCallCtl:isLimitSpecial(itemId)
    local isLimit = false
    if not table.isNilOrEmpty(self.limitData) then
        local temp = table.find(self.limitData,function (cur)
            return cur.itemId == itemId
        end) 
        isLimit = temp ~= nil
    end
    local data = self.rewardPool[itemId]
    local isSpecial = data and data.special and  data.special == "1" 
    return isLimit ,isSpecial
end

--获得道具 排序
function NCPetConTractCallCtl:sortItems()
   
   table.sort(self.itemIds,function(a,b)
        local dataA = self.rewardPool[a]
        local dataB = self.rewardPool[b]
        local isLimitA ,specialA = self:isLimitSpecial(a)
        local isLimitB ,specialB = self:isLimitSpecial(b)
         --y优先级 活动期间 > 非活动期间 活动期间外 特殊石头排在最后
        local isLimitA = isLimitA == true and 1 or 0
        local isLimitB = isLimitB == true and 1 or 0
        local orderA = tonumber(dataA.order or 1)
        local orderB = tonumber(dataB.order or 1)
        if isLimitA ~= isLimitB then
           return isLimitA > isLimitB 
        else
           local specialA1 = specialA == true and 1 or 0
           local specialB1 = specialB == true and 1 or 0
           if isLimitA ==0 and specialA1 ~= specialB1 then
               --活动期间外 特殊石头排在最后
               return specialA1 < specialB1
           else
               return orderA > orderB
           end
       end
   end)
   --过滤未解锁的魔宠之石
   self:filterUnlockedItems()
end

--活动是否开启
function NCPetConTractCallCtl:isOpen()
    -- if isCrossServerNow() then return false end
    if CCCommonUtilsForLua:isFunOpenByKey("night_pet_compose") == false then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return false 
    end
    --魔宠森林开启 加这个判断是因为主城有入口可以直接跳转到这个界面
    local buildConfig = NCSpeBuildingConfig[tostring(FUN_NC_BUILD_FOREST)]
    return buildConfig and buildConfig.isOpen and buildConfig.isOpen()
end

--检查魔宠之石是否解锁
function NCPetConTractCallCtl:isStoneUnlocked(itemId)
    if not self.unlcokMap[itemId] then
        return true
    end
    local baseId = self.unlcokMap[itemId]
    local unlockInfo = NCPetController:getInstance():getStoneUnlockInfo(baseId,"night_pet_Jackpot")
    if unlockInfo.isFirstUnlock then
        table.insert(self.firstUnlockItemIds, itemId)
    end
    return unlockInfo.passed
end

--过滤未解锁的魔宠之石
function NCPetConTractCallCtl:filterUnlockedItems()
    local unlocked = {}
    for _, itemId in ipairs(self.itemIds) do
        if self:isStoneUnlocked(itemId) then
            table.insert(unlocked, itemId)
        end
    end
    self.itemIds = unlocked
end

function NCPetConTractCallCtl:showPopView()
    if self:isOpen() then
        local view = Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallView"):create()
        PopupViewController:addPopupInView(view)
    end
   
end

function NCPetConTractCallCtl:consumeFirstUnlockItemIds()
    -- 首次解锁特效只播一次，界面取走后立即清空。
    local list = self.firstUnlockItemIds or {}
    -- 构建 lookup 表供 cell 刷新时检查
    self.firstUnlockLookup = {}
    for _, itemId in ipairs(list) do
        self.firstUnlockLookup[tostring(itemId)] = true
    end
    self.firstUnlockItemIds = {}
    return list
end

function NCPetConTractCallCtl:clearFirstUnlockForItemId(itemId)
    -- 清除指定石头的首次解锁标记
    if self.firstUnlockLookup then
        self.firstUnlockLookup[tostring(itemId)] = nil
        -- 从 firstUnlockItemIds 中也移除
        for i, id in ipairs(self.firstUnlockItemIds or {}) do
            if tostring(id) == tostring(itemId) then
                table.remove(self.firstUnlockItemIds, i)
                break
            end
        end
    end
end



return NCPetConTractCallCtl
