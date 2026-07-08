local TreasureMapActCtr = class("TreasureMapActCtr")

-------------藏宝图--------
---------使用藏宝图-----

local TreasureMapUseCmd = class("TreasureMapReqUseCmd",LuaCommandBase)
function TreasureMapUseCmd.create(itemId)
	  
	local ret = TreasureMapUseCmd.new()
	ret:initWithName("treasuremap.use")
	ret:putParam("item_id", CCString:create(itemId))
 
	ret:send() 
end

function TreasureMapUseCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
  
    if type(tbl) == "boolean" then
      
        return tbl
    end
    TreasureMapActCtr.getInstance():parseUseData(tbl) 
  
   
    return true
end


------藏宝图信息----------
local TreasureMapInfoCmd = class("TreasureMapInfoCmd",LuaCommandBase)
function TreasureMapInfoCmd.create()  
  local ret = TreasureMapInfoCmd.new()
  ret:initWithName("treasuremap.info") 
  ret:send() 
end

function TreasureMapInfoCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
   
    if type(tbl) == "boolean" then
      
        return tbl
    end
    TreasureMapActCtr.getInstance():parseData(tbl) 
  
   
    return true
end


------合成藏宝图----------
local TreasureMapComposeCmd = class("TreasureMapComposeCmd",LuaCommandBase)
function TreasureMapComposeCmd.create(itemId,num,useItem)  
  local ret = TreasureMapComposeCmd.new()
  ret:initWithName("treasuremap.compose") 
  ret:putParam("item_id", CCString:create(itemId))
  ret:putParam("num", CCInteger:create(atoi(num)))
  ret.useItem = useItem
  ret:send() 
end

function TreasureMapComposeCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
   
    if type(tbl) == "boolean" then
      
        return tbl
    end
    TreasureMapActCtr.getInstance():parseComposeData(tbl,self.useItem) 
  
   
    return true
end


---领取藏宝图

local worldMarchCmd = class("worldMarchCmd",LuaCommandBase)
function worldMarchCmd.create(index,marchType)
  local ret = worldMarchCmd.new()
  ret:initWithName("world.march")
  ret:putParam("point", CCInteger:create(atoi(index)))
  ret:putParam("type", CCInteger:create(atoi(marchType)))

  local key = index.. "1021" .. ((marchType + 1) * 1000).."wNSc5Mm8YwiOhAab"
  local md5Key = c_calculateMd5(key)
  ret:putParam("marchKey", CCString:create(md5Key))
  ret:send() 
end


function worldMarchCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
  
    if type(tbl) == "boolean" then
      
        return tbl
    end    
  
   
    return true
end


--------------交易--------



---------交易信息-----

local TreasureMapActTradeHallCmd = class("FestivalActMakeMoonCakeTradeHallCmd",LuaCommandBase)
function TreasureMapActTradeHallCmd.create()
 
  local ret = TreasureMapActTradeHallCmd.new()
  ret:initWithName("serverTrade.info")
  ret:putParam("trade_key", CCString:create("treasure_map"))
  ret:send() 
end

function TreasureMapActTradeHallCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
 
    if type(tbl) == "boolean" then
       
        return tbl
    end
    TreasureMapActCtr.getInstance():parseTradeHallData(tbl)
    
  
   
    return true
end


---------交易动作-----

local TreasureMapActTradeCmd = class("FestivalActMakeMoonCakeTradeCmd",LuaCommandBase)
function TreasureMapActTradeCmd.create(uid)
 
  local ret = TreasureMapActTradeCmd.new()
  ret:initWithName("serverTrade.trade")
  ret:putParam("uuid",  CCString:create(uid))
  ret:putParam("trade_key", CCString:create("treasure_map"))
  ret:send() 
end

function TreasureMapActTradeCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
 
    if type(tbl) == "boolean" then
       
        return tbl
    end
  
    TreasureMapActCtr.getInstance():parseTradeData(tbl)
    
  
   
    return true
end





---------发送交易信息

local TreasureMapActStartTradeCmd = class("FestivalActMakeMoonCakeStartTradeCmd",LuaCommandBase)
function TreasureMapActStartTradeCmd.create(formId,toId,num,targetNum)
    Dprint("FestivalActMakeMoonCakeStartTradeCmd----",formId,toId,num,targetNum)
  local ret = TreasureMapActStartTradeCmd.new()
  ret:initWithName("serverTrade.start")
  ret:putParam("from_item_id", CCString:create(formId))
  ret:putParam("to_item_id", CCString:create(toId))
  ret:putParam("itemCount", CCInteger:create(num))   
   ret:putParam("trade_key", CCString:create("treasure_map"))
   if targetNum then
       ret:putParam("targetNum", CCInteger:create(targetNum))
   end
  ret:send() 
end



function TreasureMapActStartTradeCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
  
    if type(tbl) == "boolean" then
      
        return tbl
    end
   
   TreasureMapActCtr:getInstance():parseStartData(tbl)
  
   
    return true
end








-------------------------------- cmd end --------------------------------
local  TreasureMapCtrInstance = nil

local TreasureMapCtrInstance = TreasureMapCtrInstance or nil
function TreasureMapActCtr.getInstance()
	if TreasureMapCtrInstance == nil then
		TreasureMapCtrInstance = TreasureMapActCtr.new()
	end
	return TreasureMapCtrInstance
end


function TreasureMapActCtr.purge()
    TreasureMapCtrInstance = nil
end


function TreasureMapActCtr:ctor()
     self.activityId = "57436" 
    
    
     self.allMapData = {} ---全部的藏宝图数据
     self.ownedMapIds = {} -- 拥有的藏宝图 id


     self.leftUseTimes =0
     self.leftGetTime = 0
     self.leftTradeTimes = 0
    
    -- self.selectIndex = {raw = 0,column = 0}

     --使用藏宝图数据
    self.point = 0
    self.state = 0
    self.leftDigTime = 0 --剩余挖掘时间

    self.mapItemIds = {}


    ---交易数据
    self.tradeData = {}
    self.tradeSell = {} -- 藏宝图贩卖的交易价格上下限
    self.leftRefreshTradeTime = 0
    --用于界面显示的
     self.curSelectItemId = 0 --当前选择道具ID
     self.cellType = 0 --  0 私人仓库里的藏宝图   1 选择藏宝图：我的藏宝图   2   选择藏宝图：全部藏宝图   3 奖励预览界面 藏宝图
     self.isNeedPostHuntTreasure = false
end


function TreasureMapActCtr:getMapItemsByType( mapType )
 
  local item = {}
   for k,v in pairs(self.allMapData) do
       if v.mapType == mapType then
          table.insert(item,v)
       end
   end  
   if #item >0 then
    table.sort( item, function(a,b)
             return a.quality < b.quality

          end )
   end  
 
  return item 
end

function TreasureMapActCtr:getMapItemInfoByItemId( ItemId )
  -- body
  return self.allMapData[ItemId]
end

--获得展示的藏宝图 每行的 id 数据  分成每行 3个
function TreasureMapActCtr:getMapItemIds( itemids)
    local items = {}
    for i=1,#itemids do

        if (i-1)%3 ==0 then
           items[ (i-1)%3 +1] = {}
        end 
        table.insert( items[ (i-1)%3 +1],itemids[i])
          
    end
    return items
    

end

---判断 两个道具 品质是否一样
function TreasureMapActCtr:getIsTheSameQuality( itemId1, itemId2)
  if itemId1 == "" or itemId2 == "" then return false end
    local item1 = self.allMapData[itemId1]
    local item2 = self.allMapData[itemId2]
    Dprint("getIsTheSameQuality---",itemId1,itemId2)
    return item1 and item2 and item1.quality == item2.quality
end

function TreasureMapActCtr:getItemBg( itemId)
  local quality =  CCCommonUtilsForLua:call("getPropByIdGroup", "goods",itemId, "color") or "0"
   local pic = {"TreasureMap_bai.png","TreasureMap_lv.png","TreasureMap_lan.png","TreasureMap_zi.png","TreasureMap_cheng.png","TreasureMap_jin.png"}
   return  pic[tonumber(quality)+1]
end

--根据本地存储 筛选藏宝图
function TreasureMapActCtr:getFillterMapIds(mapIds,localStr)
      -- dump(mapIds,"getFillterMapIds--0000--")
   
     --根据已有的选择 -- 过滤宝藏
    local fillter = {}
    if next(mapIds) == nil then return fillter end
    local localStr = cc.UserDefault:getInstance():getStringForKey(localStr, "")
    if localStr   ~= ""  then
        local json = require("CommonLib.dkjson")
        local storeData = json.decode(localStr) 
        if storeData.isAllSelect == 0 then

            if mapIds and #mapIds > 0 then
                for i=1,#mapIds do
                    local quality =  self.allMapData[mapIds[i]].quality
                    local mapType = self.allMapData[mapIds[i]].mapType             
                       

                    if storeData.quality[quality+1] == 1 and  storeData.mapType[mapType] == 1 then
                         
                       table.insert(fillter,mapIds[i])                       
                      
                       
                    end                     
                     
                   
                end
               
            end
        else
             fillter = mapIds
        end
         
       
     else
       fillter = mapIds
 
     end
      if self.forceFillter and next(self.forceFillter) ~= nil then
          local temp = {}
          for i = 1, #fillter do
            local quality =  self.allMapData[fillter[i]] and self.allMapData[fillter[i]].quality or -1
              if quality < 0 then
                 break
              end
              if  quality == self.forceFillter.quality then
                  table.insert(temp,fillter[i])
              end                    
           end
           fillter = temp
      end
    
      --分成三个一组  
      local temp = {}   
      for i=1,#fillter do
        -- if i == 1 then
        --   self.curSelectItemId = fillter[i]
        -- end
         local index = math.floor((i-1)/3 +1)
          if temp[index] == nil then
              temp[index] = {}
          end
          table.insert(temp[index],fillter[i])          
      end

 
   return temp
   

end

--- 更新我拥有的物品id
function TreasureMapActCtr:updateOwnedIds()
      self.ownedMapIds = {}
      for k,v in pairs(self.allMapData) do
          if v.num > 0 then
            table.insert( self.ownedMapIds,k)
          end
      end 
      table.sort( self.ownedMapIds, function ( a,b)
        -- body
         return a < b
      end )    
end

-------------------------------------------------------------------
---藏宝图协议
function TreasureMapActCtr:reqData()

  if  isCrossServerNow() then 
    return 
  end 
    TreasureMapInfoCmd.create()
    --self:reqTradeHall()

end




function TreasureMapActCtr:parseData(tbl)
    self.ownedMapIds = {}
   
   if tbl.items and #tbl.items>0 then

         for i=1,#tbl.items do
            

            if self.allMapData[tbl.items[i].item_id] then
              self.allMapData[tbl.items[i].item_id].num = tonumber(tbl.items[i].num)
            else
                local item = {}
                item.itemId = tbl.items[i].item_id
                item.num = tonumber(tbl.items[i].num)
                item.type = 0
                local quality = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", item.itemId, "color") 
                item.quality = quality == "" and 0 or tonumber(quality)
                local mapType = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", item.itemId, "para1") 
                item.mapType = mapType == "" and 0 or tonumber(mapType) 
                item.fixed = tbl.items[i].fixed
                item.random = tbl.items[i].random

                self.allMapData[item.itemId] = item

                 table.insert( self.mapItemIds,tbl.items[i].item_id)
            end

            if tonumber(tbl.items[i].num) > 0 then
                table.insert( self.ownedMapIds,tbl.items[i].item_id)
            end
          
           
         end

   end
   -- dump( self.allMapData,"self.allMapData---")
    --dump( self.ownedMapIds," self.ownedMapIds---")

   
       
    
      self.point  =   tbl.pointId == nil and 0 or tonumber(tbl.pointId)

      self.state = tonumber(tbl.status)
      self.leftGetTime  = 0
      if tbl.end_time then
           self.leftGetTime = tonumber(tbl.end_time)/1000
      end
     
      self.leftUseTimes = math.max(0,tonumber(tbl.remainTimes))
   
 
     table.sort( self.ownedMapIds, function ( a,b)
        -- body
         return a < b
      end ) 

  
	CCSafeNotificationCenter:postNotification("TreasureMapAct_refresh")
end



function TreasureMapActCtr:reqUseMap(itemID) 
    
    TreasureMapUseCmd.create(itemID)

end


function TreasureMapActCtr:parseUseData(tbl)
    --dump(tbl,"TreasureMapActCtr:parseUseData------",10)

    self.leftUseTimes = tonumber(tbl.remainTimes)
    self.point = tonumber(tbl.pointId)
     self.state = 1
     self.leftGetTime =  tonumber(tbl.end_time)/1000

     local  useItemId = tbl.infoDic.item_id
     if self.allMapData[useItemId] then
       self.allMapData[useItemId].num =  self.allMapData[useItemId].num - 1
     end

     self:updateOwnedIds()
     
    CCSafeNotificationCenter:postNotification("TreasureMapAct_refresh")
   
end


function TreasureMapActCtr:reqCompose( itemId ,num,useItem)
  -- body
  Dprint("reqCompose----",itemId,num)
  TreasureMapComposeCmd.create(itemId,num,useItem)
end


function TreasureMapActCtr:parseComposeData( tbl ,useItem)
  --合成成功
     --dump(tbl,"parseComposeData----")
     local itemId = tbl.infoDic.item_id
     local num = tonumber(tbl.infoDic.num)
     self.allMapData[itemId].num = self.allMapData[itemId].num + num
     local useId = useItem
     self.allMapData[useId].num =  math.max(self.allMapData[useId].num - num*4,0)

     self:updateOwnedIds()
      CCSafeNotificationCenter:postNotification("TreasureMapActUpgrade_refresh")
      CCSafeNotificationCenter:postNotification("TreasureMapAct_refresh")

     --通知播放动画
      CCSafeNotificationCenter:postNotification("TreasureMapActUpgrade_playAnimation")

end




----------交易相关-------
function TreasureMapActCtr:reqTrade(uid)
      TreasureMapActTradeCmd.create(uid)
end
function TreasureMapActCtr:parseTradeData( tbl )
   -- body
    --dump(tbl,"parseTradeData------")
    local uuid = tbl.infoDic.uuid
    for i=1,#self.tradeData do
         if self.tradeData[i].uuid == uuid then
              self.leftTradeTimes = self.leftTradeTimes - 1
              --去掉这条交易数据
              --table.remove(self.tradeData,i)
              --更新宝图数据
              
               local getMapid = self.tradeData[i].item1.itemId
                local loseMapid = self.tradeData[i].item2.itemId
                if self.allMapData[getMapid] then
                   self.allMapData[getMapid].num =  self.allMapData[getMapid].num + self.tradeData[i].item1.num
                end

                if self.allMapData[loseMapid] then
                   self.allMapData[loseMapid].num =  self.allMapData[loseMapid].num - self.tradeData[i].item2.num
                end
                self:reqTradeHall()
                self:updateOwnedIds()
               -- CCSafeNotificationCenter:postNotification("TreasureMapAct_refresh")

                self.isNeedPostHuntTreasure = true
             break
         end
    end
 end 

 function TreasureMapActCtr:reqTradeHall() 
    
    TreasureMapActTradeHallCmd.create()

end

 

 function TreasureMapActCtr:parseTradeHallData( tbl )
   -- body
     self.tradeData = {}

     if tbl.nextRefreshTime then
      
        self.leftRefreshTradeTime = tonumber(tbl.nextRefreshTime)/1000 
     end

    if  tbl.self_trades then
         self.isTrade = #tbl.self_trades > 0 
    end
    
    if  tbl.self_trades and #tbl.self_trades > 0  then
            for i=1,#tbl.self_trades do
                 table.insert(tbl.trades,tbl.self_trades[i])
            end
     end

     if tbl.trades and #tbl.trades > 0 then
       
        for i=1, #tbl.trades do
          
          local data = {}
          data.playerPic = tbl.trades[i].user_info.pic
          data.uid = tbl.trades[i].user_info.uid
          data.playerPicver = tbl.trades[i].user_info.picVer
          data.name  =  tbl.trades[i].user_info.name 
          if tbl.trades[i].user_info.allianceName then
               data.name = table.concat({"[", tbl.trades[i].user_info.allianceName,"]",tbl.trades[i].user_info.name})
          end
          data.uuid = tbl.trades[i].uuid
          local item1 = {}
          item1.itemId = tbl.trades[i].from_item_id
          item1.num = tonumber(tbl.trades[i].remain_count)
          item1.type = 0
          
          data.item1 = item1
         
          local item2 = {}
          item2.itemId = tbl.trades[i].to_item_id == "gold" and "5" or  tbl.trades[i].to_item_id
          item2.num = tbl.trades[i].to_item_id == "gold" and tonumber(tbl.trades[i].money_count) or  tonumber(tbl.trades[i].from_count)
          item2.type = 0
          data.item2 = item2         
          data.endTime = tonumber(tbl.trades[i].endTime)
          data.leftTime = data.endTime/1000 - getTimeStamp()
          data.requestTrade = function ( ... )
                  self:reqTrade(data.uuid)
          end

          local cnt =  self.allMapData[ item2.itemId] == nil and 0 or  self.allMapData[ item2.itemId].num
          if  item2.itemId == "5" then
            --金币
               local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")     
               cnt = playerInfo:getProperty("gold") 
            
          end
          data.isCanTrade = data.leftTime > 0 and cnt >= item2.num and  item1.num > 0


          table.insert(self.tradeData,data)
       
         end


           table.sort( self.tradeData, function ( a,b )
                  return a.endTime < b.endTime          
                end )

     end

     if tbl.trade_configs then

          for i=1,#tbl.trade_configs do
              
              local data = tbl.trade_configs[i]
              if data.tradeToId == "gold" then
                  if not self.tradeSell[data.tradeFromId] then
                      self.tradeSell[data.tradeFromId] = {}
                       self.tradeSell[data.tradeFromId].maxNum = tonumber(data.toNumMax)
                        self.tradeSell[data.tradeFromId].minNum = tonumber(data.toNumMin)
                  end
              end
          end

     end

     if tbl.extraData then
        self.leftTradeTimes = tonumber(tbl.extraData.tradeLimit)
     end

      CCSafeNotificationCenter:postNotification("TreasureMapAct_refresh")

 end

 function TreasureMapActCtr:reqStartTrade(formId,toId,num,targetNum)
   -- Dprint("reqStartTrade----",formId,toId,num)
    TreasureMapActStartTradeCmd.create(formId,toId,num,targetNum)
end
function TreasureMapActCtr:parseStartData( tbl )
  -- body
   self:reqTradeHall()
   --更新数量
   local formId =  tbl.infoDic.from_item_id
   local num = tbl.infoDic.itemCount
   if self.allMapData[formId] then
      self.allMapData[formId].num = self.allMapData[formId].num - num
   end
   self:updateOwnedIds()

end

function TreasureMapActCtr:openUI()

  if  isCrossServerNow() then 
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    return
  end 
  if CCCommonUtilsForLua:isFunOpenByKey("night_market") then
    local view = Drequire("game.FestivalActivities.TreasureMap.TreasureMapActView"):create()     
    if view then
        PopupViewController:addPopupInView(view)
    end        
  end
    
end

return TreasureMapActCtr
