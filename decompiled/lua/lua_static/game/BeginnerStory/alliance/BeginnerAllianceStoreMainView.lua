local storeIcon = {
    -- ["1"] = {name = "105003",pic = "Commond7_icon_1.png"}, 
    -- ["2"] = {name = "115810",pic = "Commond7_icon_2.png"}, 
  --  ["18"] = {name = "672284",pic = "newAStore_icon_chuanqi_94.png"}, 
    ["18"] = {name = "672285",pic = "newAStore_icon_chuanqi_94.png"}, 
    ["19"] = {name = "672286",pic = "newAStore_icon_wuzhuang94.png"},            
    ["20"] = {name = "672287",pic = "newAStore_icon_kongyudianshu.png"},            
    ["21"] = {name = "672288",pic = "newAStore_icon_chuancheng02.png"},              
    ["22"] = {name = "672289",pic = "newAStore_icon_xinnian_94.png"},     
    ["23"] = {name = "672290",pic = "newAStore_icon_yunlv02_94.png"},                 
    ["24"] = {name = "672291",pic = "newAStore_icon_zhihuidianshu.png"},      

}

local priceData  = {
    ["1"] = {name = "105003",pic = "Commond7_icon_1.png",scale = 0.6}, 
    ["2"] = {name = "115810",pic = "Contribution_icon.png",scale = 0.6}, 
    ["18"] = {name = "672245",pic = "newAStore_icon_chuanqi_94.png",scale = 0.4}, 
    ["18"] = {name = "672245",pic = "newAStore_icon_chuanqi_94.png",scale = 0.4}, 
    ["19"] = {name = "672246",pic = "newAStore_icon_wuzhuang94.png",scale = 0.4},            
    ["20"] = {name = "672247",pic = "newAStore_icon_kongyudianshu.png",scale = 0.4},            
    ["21"] = {name = "672248",pic = "newAStore_icon_chuancheng02.png",scale = 0.4},              
    ["22"] = {name = "672249",pic = "newAStore_icon_xinnian_94.png",scale = 0.4},     
    ["23"] = {name = "672250",pic = "newAStore_icon_yunlv02_94.png",scale = 0.4},                 
    ["24"] = {name = "672251",pic = "newAStore_icon_zhihuidianshu.png",scale = 0.4},     
}


local  AllianceStoreCtl  = require("game.NewAllianceStore.NewAllianceStoreCtl").getInstance()
local BeginnerAllianceStoreMainView = class("BeginnerAllianceStoreMainView",function()   return PopupBaseView:create() end)
local  AllianceStoreIconCell = class(" AllianceStoreIconCell", cc.Layer) --运输线
local  AllianceStoreItemCell = class(" AllianceStoreItemCell", cc.Layer) --运输线
local  ratebase =  (1 - CCCommonUtilsForLua:call("getEffectValueByNum",5977)/100) 
local rate =  AllianceStoreCtl:GetPreciseDecimal(ratebase,2)


local ratebase1 =  (1 - CCCommonUtilsForLua:call("getEffectValueByNum",5995)/100) 
local rate1 =  AllianceStoreCtl:GetPreciseDecimal(ratebase1,2)

function BeginnerAllianceStoreMainView:create(pageId)
    -- dump("NewAllianceStoreMainView:create+++")
    CCLoadSprite:call("loadDynamicResourceByName", "NewAStore_face")
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    CCLoadSprite:call("loadDynamicResourceByName", "APlayingMethod_face")
    loadCommonResource(7, true) 
    loadCommonResource(1, true) 
    
    local view = BeginnerAllianceStoreMainView.new()
    Drequire("game.NewAllianceStore.NewAllianceStoreMainView_ui"):create(view, 0)
    if view:initView(pageId) then
        return view
    end
    return ret
end


function BeginnerAllianceStoreMainView:initView(pageId)
    self.selectId =  1
    registerScriptObserver(self, self.updateAll, "Msg_NewGuide_AllianceStore_Update_All")
    self:updateAll()
    return true
end

function BeginnerAllianceStoreMainView:updateAll()
    self.storeTitleArray = {}
    local titles = BeginnerStoryMgr:getDataConfigByType("Alliance_Shop_Data")
    for k,v in pairs(titles) do 
        local value = tonumber(LuaScriptGuideController:getInstance().sys.dataPoolMgr:getData(v.Para1))
        if tonumber(v.Num1_Min) <= value and value <= tonumber(v.Num1_Max) then 
            table.insert( self.storeTitleArray, v )
        end
    end

    self.storeArray = {}
    self.storeArray["18"] = BeginnerStoryMgr:getDataConfigByType("Alliance_Goods_Data")
    self.storeArray["21"] = BeginnerStoryMgr:getDataConfigByType("Alliance_Goods_Data")
    self.storeArray["22"] = BeginnerStoryMgr:getDataConfigByType("Alliance_Goods_Data")
    self.storeArray["19"] = {}
    self.storeArray["20"] = {}

    local equips = BeginnerStoryMgr:getDataConfigByType("Alliance_Goods_Equip_Data")
    for k,v in pairs(equips) do 
        local value = tonumber(LuaScriptGuideController:getInstance().sys.dataPoolMgr:getData(v.Para1))
        if tonumber(v.Num1_Min) <= value and value <= tonumber(v.Num1_Max) then 
            table.insert( self.storeArray["19"], v )
        end
    end

    local dragons = BeginnerStoryMgr:getDataConfigByType("Alliance_Goods_Dragon_Data")
    for k,v in pairs(dragons) do 
        local value = tonumber(LuaScriptGuideController:getInstance().sys.dataPoolMgr:getData(v.Para1))
        if tonumber(v.Num1_Min) <= value and value <= tonumber(v.Num1_Max) then 
            table.insert( self.storeArray["20"], v )
        end
    end

   self:updateTittleView()
   self:updateItemView()
   self:updatePriceView()
end


function BeginnerAllianceStoreMainView:updateTittle(tbl) --更新商店切页

    self:updatePriceView()
    if self.m_itemTableView then 
        self.m_itemTableView:reloadData()  
    end 
  
end 

function BeginnerAllianceStoreMainView:updateItemView()
    if not self.m_itemTableView then 
        local realSize = cc.Director:getInstance():getIFWinSize()
        local  posy =  self.ui.m_pNodeListItem:getPositionY()

        local height = realSize.height  - 330.0
        self.ui.m_pNodeListItem:setContentSize(cc.size(self.ui.m_pNodeListItem:getContentSize().width,height))
        self.m_itemTableView = cc.TableView:create(cc.size(self.ui.m_pNodeListItem:getContentSize().width,height))
        
        self.m_itemTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_itemTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_itemTableView:setDelegate()
        self.m_itemTableView:registerScriptHandler(function(tab, idx) return self:item_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_itemTableView:registerScriptHandler(function(tab, idx) return self:item_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_itemTableView:registerScriptHandler(function(tab) return self:item_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
     
        self.ui.m_pNodeListItem:addChild(self.m_itemTableView)
       
    end 
    self.m_itemTableView:reloadData()
end 


function BeginnerAllianceStoreMainView:item_cellSizeForTable(tabView, idx)

    return 640, 187
end

function BeginnerAllianceStoreMainView:item_tableCellAtIndex(tabView,idx)

    if (idx >= #self:getItmeGroup()) then return end
    
    local luaIndex  = idx +1 
	local itemInfo  =  self:getItmeGroup()[luaIndex]

    dump(itemInfo)

	local cell = tabView:dequeueCell()
	if not cell then
		cell = AllianceStoreItemCell:create() --默认为0
	end
	cell:updateView(itemInfo)
	return cell

end

function BeginnerAllianceStoreMainView:item_numberOfCellsInTableView(tabView, idx)
	
    local num = #self:getItmeGroup()
	return num
end

function BeginnerAllianceStoreMainView:getItmeGroup()
    
    if self.selectId >  #self.storeTitleArray then return end 

    local group =  self.storeTitleArray[self.selectId].group
    return  self.storeArray[group]

end 












function BeginnerAllianceStoreMainView:updateTittleView()
    if not self.m_tittleTableView then 
        self.m_tittleTableView = cc.TableView:create(self.ui.m_iconListNode:getContentSize())
        self.m_tittleTableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tittleTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tittleTableView:setDelegate()
        self.m_tittleTableView:registerScriptHandler(function(tab, idx) return self:tittle_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tittleTableView:registerScriptHandler(function(tab, idx) return self:tittle_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tittleTableView:registerScriptHandler(function(tab) return self:tittle_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.ui.m_iconListNode:addChild(self.m_tittleTableView)
    end 
	self.m_tittleTableView:reloadData()  
end 

function BeginnerAllianceStoreMainView:tittle_cellSizeForTable(tabView, idx)
	return 135, 200
end

function BeginnerAllianceStoreMainView:tittle_tableCellAtIndex(tabView, idx)
	if (idx >= #self.storeTitleArray) then return end
    
    local luaIndex  = idx +1 
	local buildInfo =  self.storeTitleArray[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
      
            local function setSelect(index)
                -- body
                if (index) == self.selectId then
                    -- body
                    return 
                end
                local cell =  self.m_tittleTableView:cellAtIndex(self.selectId - 1)
                if cell then
                    -- body
                    cell:updateSelect(false) 
                  
                end
                self.selectId = index
                gNotifierCenter:trigger("allianceStore_updateTittle_index")
                
            end
        
		cell = AllianceStoreIconCell:create(setSelect) --默认为0

        if luaIndex == 2 then 
            LuaScriptGuideController:getInstance():addUI("NewGuide_AllianceShop_INF_2", cell)
        end 
	end
	cell:updateView(buildInfo,luaIndex,luaIndex == self.selectId )
	return cell
end

function BeginnerAllianceStoreMainView:tittle_numberOfCellsInTableView(tabView)
	return #self.storeTitleArray
end




function BeginnerAllianceStoreMainView:updatePriceView() --更新商店切页
    
    if  not self.storeTitleArray  then 
        return 
    end 
    local data = self.storeTitleArray[self.selectId]

    -- local priceType = string.split(data.priceType,";")
    local priceId = string.split(data.priceId,";")
    --  self.m_pNodePriceImg1
    --这里先写死，后面出现背的币种 在添加

    dump(priceId)
     
    local picData1 = priceData[priceId[1]]
    local picData2 = priceData[priceId[2]]
    
     self.pData1 = picData1
     self.pData2 =picData2

    local spr1 = CCLoadSprite:call("createSprite",picData1.pic)
    local spr2 = CCLoadSprite:call("createSprite",picData2.pic)
    
    spr1:setScale(picData1.scale)
    spr2:setScale(picData2.scale)
    
    self.ui.m_pNodePriceImg1:removeAllChildren()
    self.ui.m_pNodePriceImg2:removeAllChildren()

    self.ui.m_pNodePriceImg1:addChild(spr1)
    self.ui.m_pNodePriceImg2:addChild(spr2)

    local priceValues = string.split(data.priceValue,";")
    local pice1 = priceValues[1]
    local pice2 = priceValues[2]

    -- local pice1 = AllianceStoreCtl:getCurrencyTypePoint(priceId[1])
    -- local pice2 = AllianceStoreCtl:getCurrencyTypePoint(priceId[2])
    
    self.ui.m_pLabelPrice1:setString(pice1)
    self.ui.m_pLabelPrice2:setString(pice2)

end 


function BeginnerAllianceStoreMainView:onEnter()

    gNotifierCenter:listen("allianceStore_updateTittle_index", self.updateTittle, self) ----更新商店切页
    
end

function BeginnerAllianceStoreMainView:onExit()
     gNotifierCenter:ignore("allianceStore_updateTittle_index", self.updateTittle, self)
end



-----------------icon cell-----------
function AllianceStoreIconCell:create(params)
    local view = AllianceStoreIconCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NewAStoreIconCell.ccbi",0,nil,true,nil)
    if  view:initView(params) then  return view end 
end 

function AllianceStoreIconCell:initView(params) 
    self.selectFun = params
  
    self:registerTouch()
    return true
end 


function AllianceStoreIconCell:updateView(data,luaIndex,isView)
     self.config  = data

     self.viewConfig = storeIcon[self.config.group]
     self.ui.m_beSelectSpr:setVisible(isView)
     self.ui.m_pMarquee2:setString( getLang(self.viewConfig.name) )
     if isView then 
        self.ui.m_pMarquee2:setColor(cc.c3b(218,166,86))
     else 
        self.ui.m_pMarquee2:setColor(cc.c3b(177,176,176))
     end
    

     self.ui.m_iconNode:removeAllChildren()

     local spr = CCLoadSprite:call("createSprite", self.viewConfig.pic)

     self.ui.m_iconNode:addChild(spr)

    self.tableViewIndex = luaIndex
end 


function AllianceStoreIconCell:updateSelect(isView)
    self.ui.m_beSelectSpr:setVisible(isView)
     if isView then 
        self.ui.m_pMarquee2:setColor(cc.c3b(218,166,86))
     else 
        self.ui.m_pMarquee2:setColor(cc.c3b(177,176,176))
     end
end 

function AllianceStoreIconCell:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else 
            return self:onTouchEnded(x, y)  
        end
     end
     self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self:registerScriptTouchHandler(touchHandle)
     self:setTouchEnabled(true)
     self:setSwallowsTouches(false)
end

function AllianceStoreIconCell:onTouchBegan( x,y )
    --可解锁
   
    if  touchInside(self.ui.m_pLayerTouch, x, y) then
      
        self.touchPos = ccp(x,y)
        return true
    end
    return false 
end 

function AllianceStoreIconCell:onTouchMoved(x, y)

end
   
function AllianceStoreIconCell:onTouchEnded(x, y)
    

    local  dx = math.abs(self.touchPos.x  - x ) 
    local  dy = math.abs(self.touchPos.y  - y ) 

    if dx > 10 or dy > 10 then
    -- body
     return  
    end
    
    
      

    if self.selectFun then 
        self.selectFun(self.tableViewIndex)
    end 
    self.ui.m_beSelectSpr:setVisible(true)
    self.ui.m_pMarquee2:setColor(cc.c3b(218,166,86))
end










---------------AllianceStoreItemCell-----------------------------

function AllianceStoreItemCell:create(params)
    local view = AllianceStoreItemCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NewAStoreItemCell.ccbi",0,nil,true,{"onControlBuy"})
    if  view:initView(params) then  return view end 
end 

function AllianceStoreItemCell:initView(params) 
    self.rushTimes = 0
    -- self.ui.m_pLabelTTF9:setString(getLang("9442059",""))
    LuaScriptGuideController:getInstance():addUI("NewGuide_AllianceShopBuy_INF_1",  self.ui.m_pControlButton12)
    return true
end 

function AllianceStoreItemCell:getRushTime(time,refreshType)
     
    if refreshType == "2" then 
        local weekDay = CCCommonUtilsForLua:call("getWeekDay", time/1000)
    
        local nextData  = (7 - weekDay) + 1
    
        return  math.floor(time/1000)  +  nextData * 24* 60 * 60
    elseif refreshType == "1" then 

        local time = os.date("!*t",getWorldTime()) 
        time.hour = 0
        time.min = 0
        time.sec = 0
        local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
     --os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
        local todayTime = os.time(time) + zone
         return todayTime+ 24* 60 * 60
    end 
  
end 


function AllianceStoreItemCell:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function AllianceStoreItemCell:openSchedule()
	-- body
	self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)

end

function AllianceStoreItemCell:updateTime(dt)

    if self.rushTimes > 0 then 
        self.rushTimes = self.rushTimes -1
        self.ui.m_pLabelRushTime:setString(CC_SECTOA(self.rushTimes))
    end 
end 

function AllianceStoreItemCell:updateView(data,luaIndex,isView)
     self.config  = data
     
      self:setItem(data)

      self.ui.m_pLabelItemTimes:setString(getLang("9800232",data.alreadyBuyTimes,data.buyTimes))

     
     self.priceArr = {}
     
     
     self.priceArr.picNum =  string.split(data.price,";")
     self.priceArr.picType =  string.split(data.currType,";")
     self.priceArr.picId =  string.split(data.currId,";")
     
    
     
     self.ui.m_pLabelTTF22:setString(getLang("153553"))
     
     if self.priceArr.picId[1] == "2" then 

        self.priceArr.picNum[1] = math.floor(tonumber(self.priceArr.picNum[1]) * rate) 
     else 
        self.priceArr.picNum[1] = math.floor(tonumber(self.priceArr.picNum[1]) * rate1) 
     end 
     
     if self.priceArr.picId[2] == "2" then 

        self.priceArr.picNum[2] = math.floor(tonumber(self.priceArr.picNum[2]) * rate) 
     else 
        self.priceArr.picNum[2] = math.floor(tonumber(self.priceArr.picNum[2]) * rate1) 
     end 
    
     self.ui.m_pLabelPrice1:setString(self.priceArr.picNum[1])
     self.ui.m_pLabelPrice2:setString(self.priceArr.picNum[2])

     local picData1 = priceData[self.priceArr.picId[1]]
     local picData2 = priceData[self.priceArr.picId[2]]
 
     local spr1 = CCLoadSprite:call("createSprite",picData1.pic)
     local spr2 = CCLoadSprite:call("createSprite",picData2.pic)
     
     spr1:setScale(picData1.scale)
     spr2:setScale(picData2.scale)

     self.ui.m_pNodeImage1:removeAllChildren()
     self.ui.m_pNodeImage2:removeAllChildren()

     self.ui.m_pNodeImage1:addChild(spr1)
     self.ui.m_pNodeImage2:addChild(spr2)

    -- resetTime

     
    self.rushTimes =  self:getRushTime(data.resetTime,data.refreshType) - getWorldTime()
end 


function  AllianceStoreItemCell:updateItemNums(data)
   -- self.config.data

   if  data.itemId ==  self.config.itemId then 
    self.config.alreadyBuyTimes = data.alreadyBuyTimes
    self.ui.m_pLabelItemTimes:setString(getLang("9800232",data.alreadyBuyTimes,data.buyTimes))

    if tonumber(self.config.buyTimes) <= tonumber(self.config.alreadyBuyTimes) then 
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pSpriteBg, true)
     else 
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pSpriteBg, false)
    end 
   end 
    
end 
function  AllianceStoreItemCell:setItem(data)
    local createDataItemType = 0
    
    local itemId = data.itemId

    if tonumber(data.itemType)  == 2 then
        createDataItemType = 1
    elseif tonumber(data.itemType) == 3 then
        createDataItemType = 2
    end
    -- 显示图标（带tip）
    local itemData = {
        type = createDataItemType,
        itemId = itemId,
        num = tonumber(data.itemNum)
    }
   
    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = self.ui.m_pNodeItemImg,
                iconSize = 90,
                numLabel = self.ui.m_perText,
                beTouch = true,   --默认可以触摸
                touchParentNode = self:getParent(),
            })

    --self.ui.m_pNodeItemImg:getChildByTag(GOODS_BG_TAG):setVisible(false)

    if createDataItemType == 1 then
        local name = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "name")
        local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "description")
        self.ui.m_pMarqueeItemNam:setString(getLang(name))
        self.itemName  = name
        -- self.ui.m_desLabel:setString(getLang(desc))
    elseif createDataItemType == 2 then
        local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemId), "name"))
        local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemId), "desc"))
        self.itemName  = name
        self.ui.m_pMarqueeItemNam:setString(name)
        -- self.ui.m_desLabel:setString(desc)
    else
        local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
        if toolInfo then
            local name = toolInfo:call("getName")
            local desc = toolInfo:getProperty("des")
            self.itemName  = name
            self.ui.m_pMarqueeItemNam:setString(name)
            -- self.ui.m_desLabel:setString(getLang(desc))
        end
    end

    if tonumber(self.config.buyTimes) <= tonumber(self.config.alreadyBuyTimes) then 
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pSpriteBg, true)
     else 
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pSpriteBg, false)
    end 
end 


function AllianceStoreItemCell:getMaxItmesByMoney(tbl) --这里后续要优化

    -- self.priceArr.picNum =  string.split(data.price,";")
    -- self.priceArr.picType =  string.split(data.currType,";")
    -- self.priceArr.picId =  string.split(data.currId,";")
    local mId1 = tbl.picId[1]
    local mId2 = tbl.picId[2]
    
    local  money1 = AllianceStoreCtl:getCurrencyTypePoint(mId1)
    local  money2 = AllianceStoreCtl:getCurrencyTypePoint(mId2)
    
    local  p1 = tonumber(tbl.picNum[1]) 
    local  p2 = tonumber(tbl.picNum[2]) 
    
    local max1 = math.max(1, math.floor(money1 / p1))
    local max2 = math.max(1, math.floor(money2 / p2))

    local mMax =  math.min(max1,max2)

    return mMax
end 
function AllianceStoreItemCell:onControlBuy()

    if self.config.canBuy == "0" then
        -- LuaController:flyHint("", "","新手村 不能升级主堡 多语言")
        return
    end
    
     if tonumber(self.config.buyTimes) ==  tonumber(self.config.alreadyBuyTimes) then 
        
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("151970"))
        return 
     end 
   --暂时测试

     local maxBuyMoney = self:getMaxItmesByMoney(self.priceArr)


    local StoreBuyConfirmDialogForLua = Drequire("game.BeginnerStory.alliance.BeginnerAllianceStoreBuyConfirm")
    local params = {}
    params.itemId = self.config.itemId
    local maxNum = self.config.buyTimes
    if maxNum == -1 then
        params.maxNum = maxBuyMoney
    else
        params.maxNum = math.min(maxNum, maxBuyMoney)
    end
    local max = tonumber(self.config.buyTimes) - tonumber(self.config.alreadyBuyTimes)
    params.maxNum = math.min(max, params.maxNum)

    params.id = self.config.targetId
    params.iconNum = atoi(self.config.itemNum)
    params.priceArr = self.priceArr 
    params.itemName = self.itemName
        
    -- params.buyFun = function(itemId,num) 
    --     Dprint("@@@@@@@")
    --     local  params = {}
    --     params.name = self.itemName
    --     AllianceStoreCtl:storeBuy(itemId,num,params)
    -- end 

    local picData1 =  priceData[self.priceArr.picId[1]]
    local picData2 =  priceData[self.priceArr.picId[2]]
    local moneyIconArr = {picData1.pic,picData2.pic}
    params.moneyIconArr = moneyIconArr


    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
end 

function AllianceStoreItemCell:onEnter()

    gNotifierCenter:listen("buyItem_update", self.updateItemNums, self)
    self:openSchedule()
end 

function AllianceStoreItemCell:onExit()
    gNotifierCenter:ignore("buyItem_update", self.updateItemNums, self)
    self:closeSchedule()
end 


return BeginnerAllianceStoreMainView
