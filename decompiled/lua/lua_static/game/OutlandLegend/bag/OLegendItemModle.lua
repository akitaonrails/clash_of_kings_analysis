---- 异界传奇
local OLegendItemModle = class("OLegendItemModle")


function OLegendItemModle:ctor()
   self.m_allItemData = {}
   for i = 1, 7, 1 do
      table.insert(self.m_allItemData,{})       -- 背包道具数据
   end
  
end

function OLegendItemModle:parse(data)
   for key, v in pairs(data) do
      self:parseItem(v)
   end
   
end
function OLegendItemModle:parseItem(v)
  
   local config = self:getItemConfig(v.itemId)

   local type = tonumber(config.type)
   
   if not table.isNilOrEmpty(self.m_allItemData[type][v.itemId]) then
      self.m_allItemData[type][v.itemId].info = v
   else
      local _data = {
         info = {},
         config = {}
      }
      
      if config then
         _data.config = config
      end
      _data.info = v
      _data.info.recommen = 0
      self.m_allItemData[type][v.itemId] = _data
   end
end

-- 加道具
function OLegendItemModle:addItem(data)
   self:parseItem(data)
end
-- 删除道具

function OLegendItemModle:delItem(data)
   local config = self:getItemConfig(data.itemId)
   local type = tonumber(config.type)
   if not table.isNilOrEmpty(self.m_allItemData[type][data.itemId]) then
      self.m_allItemData[type][data.itemId] = nil
   end
end
-- 刷新道具
function OLegendItemModle:upItemData(data)
   if tonumber(data.count) <= 0 then
      self:delItem(data)
   else
      self:addItem(data)
   end

   gNotifierCenter:trigger("MSG_OLEGEND_TOOL_REFRESH",data.itemId)

end

-- 通过页签获取
function OLegendItemModle:getItemDataByTab(tab)
   local data = {}
   for key, v in pairs(self.m_allItemData) do
      for k, value in pairs(v) do
         if tonumber(value.config.tab_type) == tab then
           
            table.insert(data,value)

         end
      end
   end
   return data
end

function OLegendItemModle:getItemByType(type)
   return self.m_allItemData[type]
end

function OLegendItemModle:getItemById(id)
   local config = self:getItemConfig(id)
   if config == nil then
      return 
   end
   local data = self.m_allItemData[tonumber(config.type)]
   local itemData = data and data[id] or nil
   return itemData
end

function OLegendItemModle:getItemByParams(gType, id)
   if not self.m_allItemData[tonumber(gType)] then
      return nil
   end
   return self.m_allItemData[tonumber(gType)][id]
end

function OLegendItemModle:getItemCountById(id)
   local count = 0
   local itemData = self:getItemById(id)
   if itemData and itemData.info then
      count = atoi(itemData.info.count)
   end
   return count
end

function OLegendItemModle:getGoodsConfig() --道具配置表信息
    
    if  self.goodsConfig  then 
       return  self.goodsConfig  
    end 
    
    local subCfg = luaXmlController:getGroupByKey("luaxml_outland_goods") or {}
    self.goodsConfig  =  subCfg
    return self.goodsConfig
end  

function OLegendItemModle:getItemConfig(itemId) --地图点固定信息
   local items = self:getGoodsConfig()
   return items[tostring(itemId)]
end  


function OLegendItemModle:getWeaponEfect(itemId) --地图点固定信息
    
    if  self.goodsConfig  then 
       return  self.goodsConfig  
    end 
    
    local subCfg = luaXmlController:getGroupByKey("luaxml_outland_goods") or {}
    self.goodsConfig  =  subCfg
    return self.goodsConfig
end 

function OLegendItemModle:getEquipmentConfig() --地图点固定信息
    
   if  self.equipmentConfig  then 
      return  self.equipmentConfig  

   end 
    
    
   local subCfg = luaXmlController:getGroupByKey("luaxml_outland_equipment") or {}
   self.equipmentConfig  =  subCfg

   return self.equipmentConfig
end  

function OLegendItemModle:getExchangeConfig()
   if  self.exchangeConfig  then 
      return  self.exchangeConfig  
   end 
   local subCfg = luaXmlController:getGroupByKey("luaxml_outland_exchange") or {}
   self.exchangeConfig  =  subCfg

   return self.exchangeConfig
end  

function OLegendItemModle:getExchangeById(id)
   local config = self:getExchangeConfig()
   return config[tostring(id)]
end

function OLegendItemModle:getExchangeGroupConfig()
   if  self.exchangeGroupConfig  then 
      return  self.exchangeGroupConfig  
   end 
   local subCfg = luaXmlController:getGroupByKey("luaxml_outland_exchange_group") or {}
   self.exchangeGroupConfig  =  subCfg

   return self.exchangeGroupConfig
end  

function OLegendItemModle:getExchangeGroupById(id)
   local config = self:getExchangeGroupConfig()
   return config[tostring(id)]
end

-- 通过type类型获取商店数据
function OLegendItemModle:getExchangeGroupByType(type)
   local group = nil
   local config = self:getExchangeGroupConfig()
   for key, v in pairs(config) do
      if v.type == type then
         group = v
         break
      end
   end
   return group
end

-- 通过type类型获取商店图标
function OLegendItemModle:getExchangeIconByType(type)
   local icon = ""
   local config = self:getExchangeGroupConfig()
   for key, v in pairs(config) do
      if v.type == type then
         icon = v.icon
         break
      end
   end
   return icon
end

function OLegendItemModle:getExchangeIconById(id)
   local config = self:getExchangeGroupConfig()
   local cfg = config[id]
   local icon = cfg and cfg.icon or ""
   return icon
end

return OLegendItemModle

