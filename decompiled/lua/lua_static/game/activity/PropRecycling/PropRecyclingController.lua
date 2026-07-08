---- 异界传奇
local PropRecyclingController = class("PropRecyclingController")
local _PropRecyclingInstance = nil

local  pageKey = {
	[10] = 1,
	[20] = 2,
	[30] = 3,
	[40] = 4,
}  

function PropRecyclingController.getInstance()
    if not _PropRecyclingInstance then
        _PropRecyclingInstance = PropRecyclingController.new()
        _PropRecyclingInstance:init()
    end

    return _PropRecyclingInstance
end

local SellItemInfo = class("SellItemInfo")

function PropRecyclingController:ctor()
 
    --监听消息 
end
function PropRecyclingController:init()
    self.m_activityId = "57748"
    self.m_items = {}
    self.m_selectItems = {}
    self.isCommonItems = true --默认常用，如果是隐藏的道具，需要设置为false
    self.storeId = 145
    self.m_score = 0
    self:initActivityPanel()
    ToolController:call("getUserClassifyTools")
end



function PropRecyclingController:getItemsByPage(page)

     local showData = {}
	 if page == 1 then
		 showData =  self.m_items[0]
	 elseif page == 6 then
        
        
        
        local  data = {}
        if self.isCommonItems then 
            data = ToolController:call("getInstance"):getProperty("m_commonTools")
        else 
            data = ToolController:call("getInstance"):getProperty("m_hideTools")
        end 
         
           local   items = self:getblacklist()
        for index, value in pairs(data) do
            -- body
              local info = ToolController:call("getToolInfoForLua", value)
            if info then
             
               
                local itemNum = info:call("getCNT") --这里不能同步
                local is_show =  info:getProperty("is_show")

                
                if itemNum > 0  and  is_show ~= 1 and  (not items[tostring(value)]) then 
                    showData[#showData + 1] = value
                end 
            end

        end
	 else
        showData =  self.m_items[ (page -1) * 10]
	 end 
     
     --找不到时候返回空tbl
     showData = showData or {}
	 return showData
end 


function PropRecyclingController:deleteItemArr(arr,itemId)
    for _,v in pairs(arr) do
        
        if v == itemId then
          table.remove(arr,_)
        end
    end
end 

function PropRecyclingController:canItemData(itemId,num)
     
     local  isSelect = false
     local  totalNum = 0
     for key, value in pairs(self.m_selectItems) do
        -- body 
          if tonumber(value.itemId)  == tonumber(itemId)  then
           
            if value.num > 0  then
                isSelect = true
               
            end
        end 

         totalNum = totalNum + value.num
     end
     
     if (not isSelect) and #self.m_selectItems >= self:getsmeltNumMax() then 
         LuaController:flyHint("", "", getLang("52802884"))
         return false
     end 
     
     local totalTime = self:getAllConstTime(totalNum + num)
     local endTime = self:getAddItemEndTime()
     
     
     if  totalTime > endTime then 
         LuaController:flyHint("", "", getLang("52802885"))
        return false
     end 
     return  true
end  




function PropRecyclingController:getAddItemEndTime()
   

    local endTime  = self.m_addNumEndTime

    return endTime/1000
end 
function PropRecyclingController:addItemData(page,itemId)
       if page == 6 then
        return
     end 
    if page == 1 then
        self.m_items[0][#self.m_items[0] + 1] = itemId
    else
        self.m_items[0][#self.m_items[0] + 1] = itemId
        self.m_items[(page -1)* 10][#self.m_items[(page -1)* 10] + 1] = itemId
    end 
end 
function PropRecyclingController:deleteItemData(page,itemId)
     
     if page == 6 then
        return
     end 
    if page == 1 then
        self:deleteItemArr(self.m_items[0],itemId)
    else 
         self:deleteItemArr(self.m_items[0],itemId)
         self:deleteItemArr(self.m_items[(page -1)* 10],itemId)
    end 
end 






function PropRecyclingController:initItems()
	self.m_items  = {} 
	self.m_items[0]= {}
	local  data =   ToolController:call("getInstance"):getProperty("m_allTools")
    

    local   items = self:getblacklist()
    --每次进入的时候刷新一下，其他的全靠临时的数据()
    for k, v in pairs(data) do 
		local info = ToolController:call("getToolInfoForLua", v)
		if info then
			local itemNum =  info:call("getCNT")
			local is_show =  info:getProperty("is_show")
			local mainNum =  info:getProperty("mainNum")
            local _userClassifyType = info:getProperty("userClassifyType")
			if itemNum > 0  and  is_show ~= 1  and _userClassifyType ~= 2 and (not items[tostring(v)])  then 
				
				if  pageKey[mainNum] then 
					if not  self.m_items[mainNum] then 
					self.m_items[mainNum] = {}
					end 
					self.m_items[mainNum][#self.m_items[mainNum] + 1] = v
				end 
		        self.m_items[0][#self.m_items[0] + 1] = v
			end 
		end 
	end 
end 

function PropRecyclingController:getActivityId()
    return self.m_activityId
end

function PropRecyclingController:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('goods_furnace')
end

function PropRecyclingController:getViewKey()
    return 'PropRecycling'
end
function PropRecyclingController:getActId()
    return self.m_activityId
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function PropRecyclingController:checkOpen()
  
    if not isCrossServerNow() and self:isActFunOpen() 
    and ActivityController.getInstance():isActivityOpenWithTime(self:getActId()) then 

         CCLoadSprite:call("loadDynamicResourceByName", "ItemMelting_face")
        return true
    end
    return false
end
function PropRecyclingController:getConstTime()
    return tonumber(self.m_activity_panel.para1) 
end 

function PropRecyclingController:getScore()
    return tonumber(self.m_activity_panel.para2) 
end 

function PropRecyclingController:initActivityPanel()
    if self.m_activity_panel then
        return self.m_activity_panel
    end
    self.m_activity_panel = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", self.m_activityId)
    
    Dprint("")
end

function PropRecyclingController:getblacklist()

    if self.itemBlackList then 
         return self.itemBlackList
    end 
    
    self.itemBlackList = {} 
    if self.m_activity_panel.para3 and self.m_activity_panel.para3 ~= "" then
        local iems = string.split(self.m_activity_panel.para3, ";")
        for _,v in pairs(iems) do
            self.itemBlackList[tostring(v)] = true
        end 
    end 

    return self.itemBlackList
end 

function PropRecyclingController:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end
--道具提交技术时间
function PropRecyclingController:getsmeltingEendTime()

    return self:getTime(self.m_activity_panel.para4)
end 

function PropRecyclingController:getsmeltNumMax()

    return tonumber(self.m_activity_panel.para5)
end 
-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function PropRecyclingController:getTipsCount()
    -- if self.todayLeftCount > 0 and self.leftGiftCount > 0 and self.codeTime <= 0 then
	-- 	return 1
	-- end
    return 0
end

function PropRecyclingController:getObjIcon()

	
	local pic  =  "ItemMelting_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    tpic:setScale(0.6)
    return tpic
end

-- 必须实现的函数
function PropRecyclingController:getObjName()
         
    return getLang(self.m_activity_panel.name)
    --return "道具熔炼"
end

function PropRecyclingController:getAllConstTime(num)
    local time =  math.floor(self:getConstTime() * num /1000) 
    return time
end 

function PropRecyclingController:getTableName()
    local names = string.split(self.m_activity_panel.page_text, "|")
    return getLang(names[1]),getLang(names[2])
end 


function PropRecyclingController:createView(viewSize)

	dump(viewSize,"viewSize")
    local view = Drequire("game.activity.PropRecycling.PropRecyclingMainView"):create(self.activityId, viewSize)
    return view
end

function PropRecyclingController:openMainView()
    if not self:isOpen(true) then
        return
    end
    -- 判断联盟
    if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"), 3, 0, true)
        return
    end

    local params = {}
    params.firstViewKey = "PropRecycling"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

--------------------------cmd--------------------------------

function PropRecyclingController:updateGoods(parmas) 
    
    self.m_selectItems = {}
     
     for key, value in pairs(parmas or {}) do
        -- body 
          local data = {}
          data.itemId = tonumber(value.id)
          data.num  = tonumber(value.num)

          self.m_selectItems[#self.m_selectItems + 1] = data
    --    self.m_waitingItems 
     end
    
end 
function PropRecyclingController:requestData() 
    local params = {}
    utils.requestServer("goodsFurnace.getData", params, nil, function ( tbl )
         self.m_score = tonumber(tbl.score)
         self.m_furnaceTime = tonumber(tbl.furnaceTime)
         self.m_addNumEndTime = tonumber(tbl.addNumEndTime)
         self:updateGoods(tbl.goods)
         gNotifierCenter:trigger("updateFurnaceData") 
         gNotifierCenter:trigger("refesh_select_list")
	end )
end



--   item.count = info:call("getCNT")
--         item.info = info
--         item.itemId = itemId
--         item.selectCount = 0
--         item.meltingCount = 0

function PropRecyclingController:getRequestItems(itemArray) 
    local result = ""
    local firstItem = true
    
    -- 遍历数组中的每个物品
    for _, item in ipairs(itemArray) do
        if not firstItem then
            result = result .. "|"  -- 物品之间用 | 分隔
        end

        local dCount = item.selectCount - item.meltingCount
        if dCount > 0 then
            result = result .. item.itemId .. ";" .. dCount
            firstItem = false
        end 
    end
    
    return result
end 
--熔炼
function PropRecyclingController:requestSmelt(itemId,num) 
    local str =  itemId .. ";" .. num
    local  smelt_itemId = tonumber(itemId)
    --self:getRequestItems(self.m_selectItems)
    local params = {
        {"addGoods",CCString:create(str)}
    }
    utils.requestServer("goodsFurnace.smelt", params, nil, function ( tbl )
        
        local item  = ToolController:call("getToolInfoForLua", smelt_itemId)
         if item and item:call("getCNT") > 0 then
             gNotifierCenter:trigger("udpate_itemData", smelt_itemId)
         else 
             gNotifierCenter:trigger("change_item_num", {type = -1,itemId = smelt_itemId})
         end 
          
         self:updateGoods(tbl.goods)
         gNotifierCenter:trigger("updateFurnaceData") 
         gNotifierCenter:trigger("goodsFurnace.smelt") 
         gNotifierCenter:trigger("refesh_select_list") 
         
	end )
end


-- --熔炼取消 
function PropRecyclingController:requestSmeltCancel(itemId) 
      
    local  smelt_itemId = tonumber(itemId)
    local item  = ToolController:call("getToolInfoForLua", smelt_itemId)
    local  nowNum = item:call("getCNT")

    local params = {
        {"cancelGoodId",CCString:create(itemId)}
    }
    utils.requestServer("goodsFurnace.cancel", params, nil, function ( tbl )
          

        
         if  nowNum > 0  then
             gNotifierCenter:trigger("udpate_itemData", smelt_itemId)
         else 
             gNotifierCenter:trigger("change_item_num", {type = 1,itemId = smelt_itemId})
         end 

         self.m_score = tonumber(tbl.score)
         self.m_furnaceTime = tonumber(tbl.furnaceTime)
         self:updateGoods(tbl.goods)
         gNotifierCenter:trigger("updateFurnaceData") 
         gNotifierCenter:trigger("refesh_select_list")
       
	end )
end


function PropRecyclingController:repStoreData()
    -- body
    
    local function callBack(tbl)

            self.m_score = tonumber(tbl.score)
            self:retGetSellItems(tbl.goodsArray)
            gNotifierCenter:trigger("PropRecyclingShop_update",tbl) 
    end
    utils.requestServer('mall.data', {{"mallId", CCString:create(self.storeId)}}, nil,callBack)
end

function PropRecyclingController:storeBuy(targetId,num)
    -- body
    utils.requestServer( 'mall.buy', {{"mallId",CCString:create(self.storeId)},{"targetId",CCString:create(targetId)}, {"num",CCInteger:create(num)}},nil, function ( tbl ) 
          self:retGetShopItemInfo(tbl)
        self:repStoreData()
         
    end ,nil)

end


function PropRecyclingController:retGetShopItemInfo(data)
	
	if data.infoDic and data.infoDic.targetId then
		local shopItem = self.m_SellItemInfoMap[data.infoDic.targetId]
		if shopItem then
			local itemType = shopItem:getItemType()
			--装备
			if itemType == 1 then
				local equipName = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(shopItem.itemId), "name")
				local showTip = getLang(equipName)
				showTip = showTip .. " x " .. data.infoDic.num
				CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", tostring(shopItem.itemId)), "", _lang_1("104918", showTip))
			elseif itemType == 2 then
				local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(shopItem.itemId), "name"))
				CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", 
					tostring(shopItem.itemId)), "", _lang_1("104918", string.join( ' x ', name, data.infoDic.num)))
			elseif itemType == 3 then
				if data.goodsObj and data.goodsObj.gemArr then
					local gemArr = luaToArray(data.goodsObj.gemArr)
					require("game.equipment.gem.EquipmentGemController").getInstance():addGemArray(gemArr)
				end
				local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(shopItem.itemId), "name"))
				CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", 
					tostring(shopItem.itemId)), "", _lang_1("104918", string.join( ' x ', name, data.infoDic.num)))
			else
				local info = ToolController:call("getToolInfoByIdForLua", atoi(shopItem.itemId))
				if info then
					local showTip = info:call("getName")
					showTip = showTip .. " x " .. (data.goodsObj and (not string.isNilOrEmpty(data.goodsObj.addNum)) and data.goodsObj.addNum or data.infoDic.num)
					CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", tostring(shopItem.itemId)), "", _lang_1("104918", showTip))
				end
			end
		end
	end

end

function PropRecyclingController:getShopItemInfo()
	return self.m_AllSellItemInfo
end

-- 目前还未统一，先单独获取svip商店数据
function PropRecyclingController:retGetSellItems(list)
	if not list then 
		dump("error+++,retGetSellItems nil")
		return 
	end
	-- dump(list, "ShopItemController:retGetSellItems list is: ")
	self.m_AllSellItemInfo = {}
	self.m_SellItemInfoMap = {}
	for key, data in pairs(list) do
		local tbl = {}
		if data.sale_type == self.m_sellType then
			local sellItem = SellItemInfo.new(data)
			self.m_SellItemInfoMap[sellItem.targetId] = sellItem
			self.m_AllSellItemInfo[#self.m_AllSellItemInfo +1] = sellItem
		end
	end

	--CCSafeNotificationCenter:call("postNotification", self.m_getShopItemnotifyKey)
end

-------------------------------

function SellItemInfo:ctor(data)
	-- self.m_id = data.id
	self:update(data)
end

function SellItemInfo:update(data)
	self.itemId = data.itemId or 0
	self.targetId =   data.targetId or 0
    self.price = tonumber(data.price)  or 0
    self.isHot =  tonumber(data.isHot) or 0
    self.order =  tonumber(data.order) or 0
    self.buyTimes =  tonumber(data.buyTimes) or 0
    self.alreadyBuyTimes =  tonumber(data.alreadyBuyTimes) or 0
    self.refresh =  tonumber(data.refresh) or 0
    self.itemNum = tonumber(data.itemNum) or 0
end


-- 可购买数量
function SellItemInfo:getHasBuyNum()
	return self.alreadyBuyTimes
end

-- 可购买最大数量
function SellItemInfo:getAllCanBuyNum()
	return self.buyTimes
end

-- 获取商品id
function SellItemInfo:getShopTargetId()
	return self.targetId
end

-- 购买道具的Id
function SellItemInfo:getBuyItemId()
	return self.itemId
end

-- 获取货币价格
function SellItemInfo:getItemSellPrice()
	return self.price
end

function SellItemInfo:checkBeHot()
	return self.isHot == 1
end


-- 获取装备类型
function SellItemInfo:getItemType()
	if self.itemType == 2 then
		return 1		-- 装备
	elseif self.itemType == 3 then
		return 2		-- 龙技能
	elseif self.itemType == 4 then
		return 3		-- 装备宝石
	else							
		return 0		-- 道具
	end
end

function SellItemInfo:getBuyCount()
	
	
    local count = self.buyTimes - self.alreadyBuyTimes 
	return  count <=0 and 0 or count
end

function SellItemInfo:resetDayChange()
	self.m_todayBuy = 0
end
return PropRecyclingController
