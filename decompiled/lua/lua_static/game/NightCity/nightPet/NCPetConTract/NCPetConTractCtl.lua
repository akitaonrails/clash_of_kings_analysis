--宠物契约控制类
local NCPetConTractCtl = class("NCPetConTractCtl")
local NCPetController = require("game.NightCity.nightPet.NCPetController")

ITEM_COMPOSE_STATE={
    LOCK = 1,--未解锁
    FREE = 2,--空闲
    COMPOSE = 3,--合成中
}

local _NCPetConTractInstance = nil

function NCPetConTractCtl.getInstance()
    if  _NCPetConTractInstance == nil then
        _NCPetConTractInstance = NCPetConTractCtl.new()
    end
    return _NCPetConTractInstance
end

function NCPetConTractCtl:ctor()
    self.composeData = {}
    self.itemIds = {}
    self.firstUnlockItemIds = {}
end

function NCPetConTractCtl:purge()
    _NCPetConTractInstance = nil
end
--主界面信息
function NCPetConTractCtl:reqData(callBack)
    utils.requestServer( 'nightPetRecipe.getSlotData', 
            {}, nil, function ( tbl )
              
               self:parseData(tbl)
               if callBack then
                  callBack()
               end
            end ,nil)

end
function NCPetConTractCtl:parseData(tbl)
    --dump(tbl,"NCPetConTractCtl:parseData------",10)
   
   if tbl.slotData then
      self.composeData = {}
      self.itemIds = {}
      self.firstUnlockItemIds = {}
        for i,v in ipairs(tbl.slotData) do
            -- 在契约数据层先过滤未到解锁条件的石头，并记录这次首次解锁的石头 id 给界面播特效。
            local unlockInfo = NCPetController:getInstance():getStoneUnlockInfo(v.recipeId,"night_pet_recipe")
            if unlockInfo.passed then
                self.composeData[v.destination_id] = {}
                self:parseObj(v, self.composeData[v.destination_id])
                table.insert(self.itemIds,v.destination_id)
                if unlockInfo.isFirstUnlock then
                    table.insert(self.firstUnlockItemIds, v.destination_id)
                end
            end
        end
        CCSafeNotificationCenter:postNotification("NCPetConTract_ui")
       
    end
  
end
function NCPetConTractCtl:parseObj(tbl,obj)
    if tbl.recipeId then
        obj.composeId = tbl.recipeId 
    end
    --状态
    if tbl.state then
        obj.state = tonumber(tbl.state)
    end
    --合成单个物品时间
    if tbl.time then
        obj.composeTime =  tonumber(tbl.time)
    end
     --合成物品数量
    if tbl.recipeNum then
        obj.composeNum = tonumber(tbl.recipeNum)
    end
   
    --合成物品开始时间
    if tbl.startTime then
        obj.startTime = tonumber(tbl.startTime)/1000
    end
    --解锁类型  解锁条件：1.永夜堡等级 2.宠物等级
    if tbl.unlock_condition then
        obj.unlockType = tbl.unlock_condition
    end
    --解锁参数
    if tbl.para then
        obj.unlockParam = string.split(tbl.para,";")
    end
    --解锁条件
    if tbl.unlockDialog then
        obj.unlockDialog = tbl.unlockDialog
    end
    --合成数量上限
    if tbl.up then
        obj.limitNum = tonumber(tbl.up)
    end

     --合成消耗物品
    local function insertUseData(itemStr,numStr)
        if not obj.useData then
            obj.useData = {}
        end
        local item = string.split(itemStr,";")
        local num = string.split(numStr,";")
        for i,v in ipairs(item) do
            local rs = {itemId = v,need = tonumber(num[i] or 0)} 
            table.insert(obj.useData,rs)
        end
    end
   
    if tbl.goods and tbl.num then
        insertUseData(tbl.goods,tbl.num)
    end
    if tbl.resource and tbl.num2 then
        insertUseData(tbl.resource,tbl.num2)
    end

 

end

--合成
function NCPetConTractCtl:reqCompose(itemId,num,id)
    utils.requestServer( 'nightPetRecipe.start', 
            {{"recipeId",CCString:create(id)},{"recipeNum",CCInteger:create(num)}}, nil, function ( tbl ,params)
                if self.composeData[itemId] then
                     self.composeData[itemId].state = ITEM_COMPOSE_STATE.COMPOSE
                     self.composeData[itemId].startTime = tonumber(tbl.petRecipe.startTime )/1000
                     self.composeData[itemId].composeNum = num
                     --更新资源
                     self:updateResource(params)
                end
                CCSafeNotificationCenter:postNotification("NCPetConTract_refresh")
               
           end ,nil)
end
--停止合成
function NCPetConTractCtl:reqStop(itemId,finishNum,id)
    utils.requestServer( 'nightPetRecipe.cancel', 
            {{"recipeId",CCString:create(id)}}, nil, function ( tbl ,params)
                if self.composeData[itemId] then
                    self.composeData[itemId].state = ITEM_COMPOSE_STATE.FREE
                     --更新资源
                     self:updateResource(params)
                       --弹出已合成奖励界面
                     self:popResultView(itemId,finishNum)
                     
                end
              
                CCSafeNotificationCenter:postNotification("NCPetConTract_refresh")
                
           end ,nil)
end


--完成合成
function NCPetConTractCtl:reqFinish(itemId,id)
    utils.requestServer( 'nightPetRecipe.finish', 
            {{"recipeId",CCString:create(id)}}, nil, function ( tbl )
                if self.composeData[itemId] then
                     self.composeData[itemId].state = ITEM_COMPOSE_STATE.FREE
                     self:popResultView(itemId, self.composeData[itemId].composeNum)
                end
                CCSafeNotificationCenter:postNotification("NCPetConTract_refresh")
              
            end ,nil)
end

--解锁槽位
function NCPetConTractCtl:reqUnlockItem(itemId,id)
    utils.requestServer( 'nightPetRecipe.unlockSlot', 
            {{"recipeId",CCString:create(id)}}, nil, function ( tbl )
              
                if self.composeData[itemId]then
                    self.composeData[itemId].state = ITEM_COMPOSE_STATE.FREE
                end
                CCSafeNotificationCenter:postNotification("NCPetConTract_refresh")
            end ,nil)
end
--更新消耗资源
function NCPetConTractCtl:updateResource(params)
    if params:objectForKey("userResource") then
        local userResource = params:objectForKey("userResource")
        if userResource:objectForKey("gold") then
            local gold = tonumber(userResource:valueForKey("gold"):getCString())
            UIComponent:call("updateGold", gold)
        end
        local resourceInfo =GlobalData:call("shared"):getProperty("resourceInfo")
        if resourceInfo then
            resourceInfo:call("setResourceData", userResource)
        end
    end
end
 --弹出获得道具界面
function NCPetConTractCtl:popResultView(itemId,num)
    if num <= 0 then return end
    local itemData = {type = 0,itemId = itemId,num = num}
    local data = {title = "107502",itemData = itemData,btn2Name = "52237118",btnCallBack= function ()
          --跳转到召唤界面
          self:gotoConTractCallView(itemId)
     end}
    local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"NCPetComposeResult.ccbi")
    PopupViewController:call("addPopupView", view)
end
--前往召唤界面
function NCPetConTractCtl:gotoConTractCallView(itemId)
    itemId = tostring(itemId)
    local view = Drequire('game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallView'):create(itemId)
    PopupViewController:addPopupInView(view)
end
--获得最大能合成的数量
function NCPetConTractCtl:getMaxComposeNum(useData)
    local min = -1
    for i,v in ipairs(useData) do
        local own = self:getItemNum(v.itemId)
         local num = math.floor(own/v.need)
         if min < 0 or num < min then
            min = num
         end
    end
    return min
end
--资源是否够用 
function NCPetConTractCtl:isRCEnough(id,need)
    local ownNum = self:getItemNum(id)
    return  ownNum >=need
end
--获得拥有的资源数量
function NCPetConTractCtl:getItemNum(id)
    local ownNum = 0
    id = tonumber(id)
    if id < 5 then
        --资源
        ownNum =   CCCommonUtilsForLua:call("getCurResourceByType",id)   
    elseif id == 5 then
        ownNum = GlobalDataCtr.getPlayerGold()
    else 
        ownNum =   getToolCount(id)
    end
    return ownNum
end
--合成是否够用
function NCPetConTractCtl:isAllRCEnough(useData,num)
    local isTrue = true
    for i,v in ipairs(useData) do
        if not self:isRCEnough(v.itemId,v.need*num) then
            isTrue =false
            break
        end
    end
    return isTrue
end
--判断物品合成是否完成
function NCPetConTractCtl:isComposeFinish(info)
    if info.state >= ITEM_COMPOSE_STATE.COMPOSE then
        local finishNum = math.floor((getTimeStamp() - info.startTime) /info.composeTime) 
        finishNum = math.min(finishNum,info.composeNum)
        return  finishNum == info.composeNum,finishNum
    end
    return false,0
end
--获得正在合成的物品
function NCPetConTractCtl:getComposingItemId()
   
     for k,v in pairs( self.composeData) do
        if  v.state == ITEM_COMPOSE_STATE.COMPOSE and not self:isComposeFinish(v) then
            return v.itemId
        end
     end
     return ""
end
--活动是否开启
function NCPetConTractCtl:isOpen()
    --if isCrossServerNow() then return false end
    --if DynamicResourceController2:call("checkDynamicResource", "TenKingdoms_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("night_pet_compose") == false then return false end
    return true
end

function NCPetConTractCtl:showPopView()
    if self:isOpen() then
        local view = Drequire('game.NightCity.nightPet.NCPetConTract.NCPetConTractView'):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
   
end

function NCPetConTractCtl:consumeFirstUnlockItemIds()
    -- 首次解锁特效只播一次，界面取走后立即清空。
    local list = self.firstUnlockItemIds or {}
    self.firstUnlockItemIds = {}
    return list
end

return NCPetConTractCtl
