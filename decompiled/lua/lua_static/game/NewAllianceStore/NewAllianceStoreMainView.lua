local NewAllianceStoreMainView = class("NewAllianceStoreMainView",function()   return PopupBaseView:create() end)
local  AllianceStoreCtl  = require("game.NewAllianceStore.NewAllianceStoreCtl").getInstance()

local  AllianceStoreIconCell = class(" AllianceStoreIconCell", cc.Layer) --运输线
local  AllianceStoreItemCell = class(" AllianceStoreItemCell", cc.Layer) --运输线
-- -- 商店对应界面
local  rate = CCCommonUtilsForLua:call("getEffectValueByNum",5977)/100 --联盟荣誉作用号
local  rate1 = CCCommonUtilsForLua:call("getEffectValueByNum",5995)/100 --联盟资源作用号


local storeIcon = {
    -- ["1"] = {name = "105003",pic = "Commond7_icon_1.png"}, 
    -- ["2"] = {name = "115810",pic = "Commond7_icon_2.png"}, 
  --  ["18"] = {name = "672284",pic = "newAStore_icon_chuanqi_94.png"}, 
    ["18"] = {name = "672285",pic = "newAStore_icon_chuanqi_94.png"}, 
    ["19"] = {name = "672286",pic = "newAStore_icon_wuzhuang94.png"},            
    ["20"] = {name = "672287",pic = "newAStore_icon_kongyudianshu.png"},            
    ["21"] = {name = "672288",pic = "newAStore_icon_chuancheng02.png"},              
    ["22"] = {name = "672289",pic = "newAStore_icon_xinnian_94.png"},     
    ["23"] = {name = "52247191",pic = "newAStore_icon_wlwm_94.png"},                 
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
    ["23"] = {name = "672250",pic = "newAStore_icon_wlwm_94.png",scale = 0.4},                 
    ["24"] = {name = "672251",pic = "newAStore_icon_zhihuidianshu.png",scale = 0.4},     
}


function NewAllianceStoreMainView:create(pageId)
    -- dump("NewAllianceStoreMainView:create+++")
    CCLoadSprite:call("loadDynamicResourceByName", "NewAStore_face")
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    CCLoadSprite:call("loadDynamicResourceByName", "APlayingMethod_face")
    loadCommonResource(7, true) 
    loadCommonResource(1, true) 
    
    local view = NewAllianceStoreMainView.new()
    Drequire("game.NewAllianceStore.NewAllianceStoreMainView_ui"):create(view, 2)
    if view:initView(pageId) then
        return view
    end
    return ret
end


function NewAllianceStoreMainView:initView(pageId)
 
  
    self.selectId =  pageId or 1

    self.ui.m_titleTxt:setString(getLang("115206"))
    AllianceStoreCtl:requestStoreCurrency()
    self:registerTouch()
    return true
end

function NewAllianceStoreMainView:updatePriceView() --更新商店切页
    
    if  not self.storeTitleArray  then 
        return 
    end 
    local data = self.storeTitleArray[self.selectId]

    local priceType = string.split(data.priceType,";")
    local priceId = string.split(data.priceId,";")
    --  self.m_pNodePriceImg1
    --这里先写死，后面出现背的币种 在添加
     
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

    local pice1 = AllianceStoreCtl:getCurrencyTypePoint(priceId[1])
    local pice2 = AllianceStoreCtl:getCurrencyTypePoint(priceId[2])
    
    self.ui.m_pLabelPrice1:setString(pice1)
    self.ui.m_pLabelPrice2:setString(pice2)

end 

function NewAllianceStoreMainView:updateTittle(tbl) --更新商店切页
    -- iconData.priceType =  v.currType
    -- iconData.priceId =  v.currId

    self:updatePriceView()
    if self.m_itemTableView then 
        self.m_itemTableView:reloadData()  
    end 
  
end 
    
function NewAllianceStoreMainView:updateView(tbl)

    self.storeArray,self.storeTitleArray   =   AllianceStoreCtl:getStoreArray()
    
    for _ ,arr in pairs(self.storeArray) do

        table.sort(arr,function(a,b)
            local a_order = tonumber(a.order or 0) 
            local b_order = tonumber(b.order or 0)

            if a_order <  b_order then return true end 
            if a_order >  b_order then return false end 
            if a_order ==  b_order then 
                return tonumber(a.targetId) < tonumber(b.targetId)
            end 

            return false 
        end 
        )
    end 
   
   self:updateTittleView()
   self:updateItemView()
   self:updatePriceView()
end 
function NewAllianceStoreMainView:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else 
            return self:onTouchEnded(x, y)  
        end
     end
     self.ui.m_priceTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_priceTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_priceTouch:setTouchEnabled(true)
     self.ui.m_priceTouch:setSwallowsTouches(false)
end

function NewAllianceStoreMainView:onTouchBegan(x, y)

    if  touchInside(self.ui.m_piceTouch1, x, y)   then 
        
        self.ui.m_pLabelTTFP1:setString(getLang(self.pData1.name))
        self.ui.m_pNodeP1:setVisible(true)
      --  CCCommonUtilsForLua:call("flyHint", "", "",)
        return true
    elseif touchInside(self.ui.m_piceTouch2, x, y) then 
        self.ui.m_pLabelTTFP2:setString(getLang(self.pData2.name))
        self.ui.m_pNodeP2:setVisible(true)
        return true
    end 
    return false 
end 
function NewAllianceStoreMainView:onTouchMoved(x, y)
    
end 
function NewAllianceStoreMainView:onTouchEnded(x, y)

    self.ui.m_pNodeP1:setVisible(false)
    self.ui.m_pNodeP2:setVisible(false)
    
end 
function NewAllianceStoreMainView:onControlRecord()
    
    local view = Drequire("game.NewAllianceStore.NewAllianceStoreRecord"):create()
    PopupViewController:addPopupView(view)
end 

function NewAllianceStoreMainView:onCloseBtnClick() 
    self:call("closeSelf")
end 

function NewAllianceStoreMainView:updateTittleView()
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

function NewAllianceStoreMainView:tittle_tableCellAtIndex(tabView, idx)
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

        if luaIndex == 3 then 
            LuaScriptGuideController:getInstance():addUI("AllianceShop_INF_1", cell)
        end 
	end
	cell:updateView(buildInfo,luaIndex,luaIndex == self.selectId )
	return cell
end

function NewAllianceStoreMainView:tittle_numberOfCellsInTableView(tabView)
	return #self.storeTitleArray
end

function NewAllianceStoreMainView:tittle_cellSizeForTable(tabView, idx)
	return 135, 210
end

function NewAllianceStoreMainView:updateItemView()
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
        -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
     
        self.ui.m_pNodeListItem:addChild(self.m_itemTableView)
        --self.m_itemTableView:setAnchorPoint(ccp(0.5,1))
       -- self.m_itemTableView:setPosition(cc.p(0, -height/2 + 20))
       
    end 
    self.m_itemTableView:reloadData()
end 



function NewAllianceStoreMainView:item_cellSizeForTable(tabView, idx)

    return 640, 187
end

function NewAllianceStoreMainView:item_tableCellAtIndex(tabView,idx)

    if (idx >= #self:getItmeGroup()) then return end
    
    local luaIndex  = idx +1 
	local itemInfo  =  self:getItmeGroup()[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = AllianceStoreItemCell:create() --默认为0
	end
	cell:updateView(itemInfo)
	return cell

end

function NewAllianceStoreMainView:item_numberOfCellsInTableView(tabView, idx)
	
    local num = #self:getItmeGroup()
	return num
end
function NewAllianceStoreMainView:getItmeGroup()
    
    if self.selectId >  #self.storeTitleArray then return end 

    local group =  self.storeTitleArray[self.selectId].group
    return  self.storeArray[group]

end 

---货币更新
function NewAllianceStoreMainView:updateCurrency()
     self:updatePriceView()
end 
function NewAllianceStoreMainView:onEnter()

    gNotifierCenter:listen("allianceStore_updateView", self.updateView, self) --只用与打开ui时 刷新
    gNotifierCenter:listen("allianceStore_updateTittle_index", self.updateTittle, self) ----更新商店切页
    gNotifierCenter:listen("allianceStore_updateCurrency", self.updateCurrency, self)
    AllianceStoreCtl:requestStoreInfo(true)
    
end

function NewAllianceStoreMainView:onExit()
     gNotifierCenter:ignore("allianceStore_updateView", self.updateView, self)
     gNotifierCenter:ignore("allianceStore_updateTittle_index", self.updateTittle, self)
     gNotifierCenter:ignore("allianceStore_updateCurrency", self.updateCurrency, self)
     LuaScriptGuideController:getInstance():rmUI("AllianceShop_INF_1")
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
    self.ui.m_pLabelTTF9:setString(getLang("9442059",""))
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

        self.priceArr.picNum[1] = math.ceil(tonumber(self.priceArr.picNum[1]) /(1+rate)) 
     else  
        self.priceArr.picNum[1] = math.ceil(tonumber(self.priceArr.picNum[1]) /(1+rate1)) 
        
     end 
     
     if self.priceArr.picId[2] == "2" then 

        self.priceArr.picNum[2] = math.ceil(tonumber(self.priceArr.picNum[2]) /(1+rate)) 
     else 
        self.priceArr.picNum[2] = math.ceil(tonumber(self.priceArr.picNum[2]) /(1+rate1)) 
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
    
     if tonumber(self.config.buyTimes) ==  tonumber(self.config.alreadyBuyTimes) then 
        
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("151970"))
        return 
     end 
   --暂时测试

     local maxBuyMoney = self:getMaxItmesByMoney(self.priceArr)


    local StoreBuyConfirmDialogForLua = Drequire("game.NewAllianceStore.NewAllianceStoreBuyConfirm")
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
return NewAllianceStoreMainView

