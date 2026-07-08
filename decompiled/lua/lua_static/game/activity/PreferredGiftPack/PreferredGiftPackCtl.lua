-- 十一周年控制类
local PreferredGiftPackCtl = class("PreferredGiftPackCtl")
local ccud = cc.UserDefault:getInstance()
local KEY_CURR_GIFT_INDEX = "KEY_CURR_GIFT_INDEX"
local KEY_FINISH_GIFT_INDEX = "KEY_CURR_GIFT_INDEX"
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local SHOW_CELL_NUMS = 3
local _instance = nil
function PreferredGiftPackCtl.getInstance()
    if not _instance then
        _instance = PreferredGiftPackCtl.new()
        _instance:initData()
    end
    return _instance
end


function PreferredGiftPackCtl:ctor()
    self.activityId = "57755"
    self.giftPackGroup = nil  --这里是当前未全部购买的礼包 
    self.currGiftIndex = 0
    self.m_giftBuyTimes = {}
end



function PreferredGiftPackCtl:initData()
 
end 

function PreferredGiftPackCtl:isCanShow()

    self:getGiftPackGroup()
    return  #self.giftPackGroup > 0
end 
 
function PreferredGiftPackCtl:loadCurrGiftIndex()
    local  tKey = PlayerInfoController:getUid().."_"..KEY_CURR_GIFT_INDEX
    return ccud:getIntegerForKey(tKey,1)
end 

function PreferredGiftPackCtl:saveCurrGiftIndex()
    local  tKey = PlayerInfoController:getUid().."_"..KEY_CURR_GIFT_INDEX
    ccud:setIntegerForKey(tKey,self.currGiftIndex)
    ccud:flush()
end 


function PreferredGiftPackCtl:getGiftAtivityTime()
     if self.activityStartTime then
        return  self.activityStartTime
    end
     local  actObj = ActivityController.getInstance():call("getActObj", self:getActId())

     if actObj then
        self.activityStartTime = tonumber(actObj:getProperty("startTime"))  
     end 

     return self.activityStartTime
end 
function PreferredGiftPackCtl:loadGiftFinish()
    local  tKey = PlayerInfoController:getUid().."_"..KEY_CURR_GIFT_INDEX.."_"..self:getGiftAtivityTime()
    return ccud:getBoolForKey(tKey,false)
end 

function PreferredGiftPackCtl:seveGiftFinish()
    local  tKey = PlayerInfoController:getUid().."_"..KEY_CURR_GIFT_INDEX.."_"..self:getGiftAtivityTime()
    ccud:setBoolForKey(tKey,true)
    ccud:flush()
end 

function PreferredGiftPackCtl:getActId()
    return self.activityId
end

function PreferredGiftPackCtl:getActName()
    local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "name"))
    return name
end

function PreferredGiftPackCtl:getCurrGiftData()
     local priceGroupData = ModifyLibaoMgrInst:getSameGroupDataByPriceGroup(self.giftPackGroup[self.currGiftIndex])
     if not priceGroupData then 
        return {}
     end
     return priceGroupData
end


function PreferredGiftPackCtl:getCurrGiftShowList()

    local list = self:getCurrGiftData()
    local count = #list

    if  count >= SHOW_CELL_NUMS then 
        return list
    end 
    
    local price_group = self.giftPackGroup[self.currGiftIndex]
    local dsNum =  SHOW_CELL_NUMS - count 
    local buyedArr = self.m_giftBuyTimes[price_group] 

    if  not buyedArr then 
        return  {}
    end 
     
    for  idx = 1,dsNum do  
        local data = buyedArr[idx]
        if  data and data.priceData then 
            table.insert(list,data.priceData)
        end

    end 

      table.sort(list,function ( f,s )
            return tonumber(f.dollar) < tonumber(s.dollar)
         end)

     return   list
end 

function PreferredGiftPackCtl:checkGiftPackMax(v)
     local cur,max = ModifyLibaoMgrInst:getLiBaoBuyTimes(v),
                         LiBaoController.getInstance():getLiBaoMaxCount(v)
    --         if cur < max then  --只要有一个没有被购买就加入数组，兵跳出
    --             table.insert(list,v)
        
     return cur >= max 
end 
function PreferredGiftPackCtl:updateGiftPackGroup()
     self.currGiftIndex = self.currGiftIndex + 1
     if  self.currGiftIndex > #self.giftPackGroup then
        self.currGiftIndex = 1
     end

     self:saveCurrGiftIndex()
end 

function PreferredGiftPackCtl:isGiftPackBuyMax(giftId)
     local  priceGroupData = ModifyLibaoMgrInst:getSameGroupDataByPriceGroup(giftId)

    --  if not priceGroupData then 
    --     return true
    --  end
    --  for k,v in pairs(priceGroupData) do 
    --         local cur,max = ModifyLibaoMgrInst:getLiBaoBuyTimes(v),
    --                 LiBaoController.getInstance():getLiBaoMaxCount(v)
    --         if cur < max then  --只要有一个没有被购买就加入数组，兵跳出
               
    --             return false;
    --         end
    --  end 

     return  (not (priceGroupData and  next(priceGroupData)))
end 

--true 表示需要更新
function PreferredGiftPackCtl:checkGiftPackGroup()

    local giftId = self.giftPackGroup[self.currGiftIndex]
    if self:isGiftPackBuyMax(giftId) then 
       for index = 1,#self.giftPackGroup do
           if self.giftPackGroup[index] == giftId then 
               table.remove(self.giftPackGroup,index)
               break
           end
       end
      
        self:updateGiftPackGroup()
        return true
    end

    return  false
end 
function PreferredGiftPackCtl:isViewChangeButton()
     return #self.giftPackGroup > 1
end 
function PreferredGiftPackCtl:isAllBuyed()
   return #self.giftPackGroup == 0
end 
function PreferredGiftPackCtl:getGiftPackGroup()

    self.giftPackGroup = {}
    local group = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "para1")
    local arr = string.split(group,"|")

    for index = 1,#arr do
        local  giftId = arr[index]
        if not self:isGiftPackBuyMax(giftId) then 
             table.insert(self.giftPackGroup,giftId)
        end 
    end
    return self.giftPackGroup
end  
-- 入口处红点提示
function PreferredGiftPackCtl:getIconRedVisible()
 
    return 0
end

function PreferredGiftPackCtl:checkIcon()
    if self:isOpen() then
       self:tryCreateIcon()
    end
end

function PreferredGiftPackCtl:isOpen()
    if isCrossServerNow() then return false end

    
    local f = CCCommonUtilsForLua:isFunOpenByKey("PreferredGiftPack_Open")
    local f1 = CCCommonUtilsForLua:isFunOpenByKey("PreferredGiftPackNew")
    if f1 == false and f == false then 
        return false 
    end

    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)

    if not open then 
        return false
    end

    

    return open
end

function PreferredGiftPackCtl:getEndTime()

    if self.activityEndTime then
        return  self.activityEndTime
    end
     local  actObj = ActivityController.getInstance():call("getActObj", self:getActId())

     if actObj then
        self.activityEndTime = tonumber(actObj:getProperty("endTime"))  
     end 

     return self.activityEndTime
end 
function PreferredGiftPackCtl:getIconConfig()
   return { iconName = "game.activity.PreferredGiftPack.PreferredGiftPackIcon", iconType = 6, order = 999 }
end

function PreferredGiftPackCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function PreferredGiftPackCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function PreferredGiftPackCtl:showPopView()
    
    if not self:isCanShow() then  -- 没有可购买的礼包
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("140218"))
        return
    end

    self.currGiftIndex = self:loadCurrGiftIndex()
    if self.currGiftIndex > #self.giftPackGroup then
        self.currGiftIndex = 1
    end

    local function func()
        -- body
         local view = Drequire("game.activity.PreferredGiftPack.PreferredGiftPackView"):create()
         PopupViewController:addPopupView(view)
    end
    self:requestPreferredGiftData(func)
   
end

function PreferredGiftPackCtl:updateServerData(arr)
    self.m_giftBuyTimes = {}
  --  self.m_giftBuyTimesMap = {}
    for k,v in pairs(arr) do 
        if not self.m_giftBuyTimes[v.priceGroup] then 
            self.m_giftBuyTimes[v.priceGroup] = {}
        end 

        -- if not self.m_giftBuyTimesMap[v.priceGroup] then 
        --     self.m_giftBuyTimesMap[v.priceGroup] = {}
        -- end 

        if tonumber(v.time) > 0 then 
            table.insert(self.m_giftBuyTimes[v.priceGroup],v)   
          --  self.m_giftBuyTimesMap[v.priceGroup][v.price] = time
        end 
        
    end 

    for k,v in pairs(self.m_giftBuyTimes) do 

        if next(v) ~= nil  then 
            table.sort(v,function(a,b)
                return tonumber(a.time) > tonumber(b.time)
             end )
        end 
      
    end 

     Dprint("")
end 
function PreferredGiftPackCtl:requestPreferredGiftData(callBack)
    local params = {}
    utils.requestServer('preferredGiftPack.data', params, nil, function ( tbl )
       self:updateServerData(tbl.timeArray)
       if callBack then 
        callBack()
       end 
    end)
end 

function PreferredGiftPackCtl:purge()
end 
return PreferredGiftPackCtl
