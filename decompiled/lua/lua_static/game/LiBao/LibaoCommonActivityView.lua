-- 首弹界面及右上礼包显示页面
local LibaoCommonActivityView = class("LibaoCommonActivityView",
    function()
        return PopupBaseView:create()
    end
)
LibaoCommonActivityView.__index = LibaoCommonActivityView
local MSG_CHANGE_FOCUS = "MSG_CHANGE_FOCUS"
local thisLibaoType = 66

--------------------------- 积分奖励领取 Start ---------------------------
local allDataList = nil
local GetGroupExchangeKey = "get_group_exchagne_key"
local GetGroupExchangeDataCmd = class("GetGroupExchangeDataCmd", LuaCommandBase)
function GetGroupExchangeDataCmd.create(show_type)
    dump("GetGroupExchangeDataCmd show_type is: "..tostring(show_type))
    local ret = GetGroupExchangeDataCmd.new()
    ret:initWithName("exchange.info.showtype")
    ret:putParam("showType", CCString:create(tostring(show_type)))
    return ret
end

function GetGroupExchangeDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "GetGroupExchangeDataCmd:handleReceive ", 10)
    allDataList = {}
    for i, data in pairs(tbl.exchange or {}) do
        LiBaoController.getInstance():itemDefaultValue(data)
        allDataList[data.id] = data
    end

    CCSafeNotificationCenter:postNotification(GetGroupExchangeKey)
    return true
end
--------------------------- 积分奖励领取 End ---------------------------
------------------------------------------------------------------------------------------------------------------------

local LibaoCommonPopupViewTabButton = class("LibaoCommonPopupViewTabButton",
    function()
        return cc.TableViewCell:create()
    end
)
function LibaoCommonPopupViewTabButton:create( idx,owner_view,data )
    local view = LibaoCommonPopupViewTabButton.new()
    if view:init(idx,owner_view,data) == false then
        return nil
    end
    return view
end

function LibaoCommonPopupViewTabButton:init( idx ,owner_view,data)
    self.m_data = data
    MyPrint("LibaoCommonPopupViewTabButton index  ",idx)
    ccbiURL = "ccbi/VipGroupListTagCell.ccbi"

    local  proxy = cc.CCBProxy:create()
    self.ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
    if self.ccbNode == nil then
        dump("VipGroupListTagCell loadccb error")
        return false
    end
    self.m_index = idx
    self.m_base_view = owner_view
    self:addChild(self.ccbNode)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)
    self:initTouch()
    if self.m_base_view.curMoveIndex == idx then 
        self:setTouchable(false)
    else
        self:setTouchable(true)
    end
    self.isMoving = false
    -- local buttonName = self:getButtonTittle(self.m_data.nameText)
    self.m_Name:setString(getLang(self.m_data.nameText))
end

function LibaoCommonPopupViewTabButton:getButtonTittle(param)
     local vipdata = string.split(param, ";")
    if #vipdata <2 then
        return ""
    end
    return _lang(tostring(vipdata[2]))
end

function LibaoCommonPopupViewTabButton:setTouchable(value)
    self.m_spDis:setVisible(not value)
    self.m_sp:setVisible(value)
    if value == true then 
        self.m_spDis:setVisible(false)
        self.m_sp:setVisible(true)
    else
        self.m_spDis:setVisible(true)
        self.m_sp:setVisible(false)
    end
end

function LibaoCommonPopupViewTabButton:onEnter()
    local function onRefreshButtonStatus( ref )
        if(self.m_index == tonumber(ref:getCString())) then
            self:setTouchable(false)
            return
        end
        self:setTouchable(true)
    end
    local handler = self:registerHandler(onRefreshButtonStatus)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_CHANGE_FOCUS")
end
function LibaoCommonPopupViewTabButton:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_CHANGE_FOCUS")
end

function LibaoCommonPopupViewTabButton:initTouch( )
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            --self:onTouchMoved(x, y)
             self.isMoving = true
        else
            self:onTouchend(x,y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end

function LibaoCommonPopupViewTabButton:onTouchBegan(x, y)
    if touchInside(self.m_sp, x, y)  and self.m_sp:isVisible() then 
        return true
    end
    return false
end

function LibaoCommonPopupViewTabButton:onTouchend(x,y)
    self.isMoving = false
    MyPrint("LibaoCommonPopupViewTabButton index ",self.m_index)
    if self.m_base_view.m_tableView then
        -- self.m_base_view.m_tableView:moveNextCell(self.m_index)
        self.m_base_view.m_tableView:moveNextCell(self.m_index ,true)
        self.m_base_view.touchMoveBtnIndex = true
    end
    self:setTouchable(false)
    CCSafeNotificationCenter:postNotification("MSG_CHANGE_FOCUS",CCString:create(self.m_index))
end
------------------------------------------------------------------------------------------------------------------------
local libaoPngHeight = 570
function LibaoCommonActivityView:create()
    local view = LibaoCommonActivityView.new()
    Drequire("game.LiBao.LibaoCommonActivityView_ui"):create(view, 0)
    if view:initView() then
      	return view
    end
    return false
end

function LibaoCommonActivityView:initView()   
    self.viewSize = self.ui.m_contentNode:getContentSize()
    -- dump("self.viewSize width:"..self.viewSize.width.." height:"..self.viewSize.height)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    loadLuaResource(self.rootPath .. "/resources/LiBaoCommonView.plist")
    local frameStr = "dyRes_change_btn.png"
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(frameStr)
    if not frame then
        frameStr = "c513_change_btn.png"
    end

    local turnNode = cc.Node:create()
    self.ui.m_contentNode:addChild(turnNode, 1)
    turnNode:setPosition(cc.p(0, self.viewSize.height - libaoPngHeight * 0.5))
    self.m_turnNode = turnNode

    local function addTurnBtn(side)
        local turnBtn = cc.ControlButton:create()
        turnBtn:setPreferredSize(cc.size(62, 62))
        turnBtn:setEnabled(true)
        local tmpNode = cc.Node:create()
        turnNode:addChild(tmpNode)
        tmpNode:addChild(turnBtn)
        if side == 0 then
            -- 左边箭头
            tmpNode:setPosition(cc.p(50, 0))
        else
            -- 右边箭头
            tmpNode:setPosition(cc.p(self.viewSize.width - 50, 0))
            tmpNode:setScaleX(-1)
        end
        CCCommonUtilsForLua:call("setButtonSprite", turnBtn, frameStr)
        turnBtn:addHandleOfControlEvent(function(eventName,sender)
            self:touchMoveCell(side)
        end, CCControlEventTouchUpInside)
    end
    addTurnBtn(0)
    addTurnBtn(1)

    local pageNode = cc.Node:create()
    turnNode:addChild(pageNode)
    pageNode:setPosition(cc.p(self.viewSize.width*0.5, 30 - libaoPngHeight*0.5))
    self.m_pageNode = pageNode

    self.m_turnNode:setVisible(false)
    self.m_pageNode:setVisible(false)

    -- 屏幕适配
    local contentSize = self.ui.m_contentNode:getContentSize()
    dump("contentSize width:"..contentSize.width.." height:"..contentSize.height)
    self.listSize = contentSize
    local listNode = cc.Node:create()
    listNode:setAnchorPoint(cc.p(0, 1))
    listNode:setPosition(cc.p(0, contentSize.height))
    self.ui.m_contentNode:addChild(listNode)
    if contentSize.height < 900 then
        local contentScale = contentSize.height / 900
        self.listSize = cc.size(contentSize.width, contentSize.height/contentScale)
        self.ui.m_contentNode:setScale(contentScale)
    end
    listNode:setContentSize(self.listSize)
    self.m_listNode = listNode
    
    self.m_beFirst = LiBaoController.getInstance().firstPaySign
    if self.m_beFirst and CCCommonUtilsForLua:isFunOpenByKey("daily_pay_first") then
        local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
        self.ui.m_contentNode:addChild(view, 2)
        view:setPosition(cc.p(50, self.viewSize.height - 100))
    end

    self.vip_data = {["1"] = "759597",["2"] = "761484",["3"] = "759592",["4"] = "759592"}
    return true
end

function LibaoCommonActivityView:sortVipList( goldItemid  )
    local list = {}
    for k, v in pairs(self.vip_data) do 
        if goldItemid == tostring(v) then 
            table.insert(list,k)
        end 
    end
    -- dump(list,"LibaoCommonActivityView vipdata list")
end

function LibaoCommonActivityView:initTouch( )
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            --self:onTouchMoved(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(true)
end

function LibaoCommonActivityView:onTouchBegan(x, y)
    -- if touchInside(self.ui.m_tagListNode, x, y)  then 
    --     return false
    -- end 
    -- MyPrint("LibaoCommonActivityView:onTouchBegan")
    return true
end
function LibaoCommonActivityView:initButtonTab( ... )
    if self.ui.m_tagListNode == nil then 
        return 
    end
    local delegate = {}

    local function gridAtIndex(tab, idx)
        local cell = LibaoCommonPopupViewTabButton:create(idx,self,self.goldItemList[idx + 1])
        return cell
    end

    local function numberOfCellsInTableView(tab)
        return  #self.goldItemList 
    end

    local function numberOfGridsInCell(tab)
       return 1
    end

    local function gridSizeForTable(tab, idx) 
       return 155,56
       -- return 152,56
    end
    delegate.gridAtIndex = function(tab, idx) return gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return gridSizeForTable(tab, idx) end

    local list_size = self.ui.m_tagListNode:getContentSize()
    self.m_tabViewTab = require("game.utility.TableViewMultiCol").new(list_size)
    self.m_tabViewTab:setDelegate(delegate)
    self.m_tabViewTab:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_tabViewTab:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.ui.m_tagListNode:addChild(self.m_tabViewTab)
    self.m_tabViewTab:setTouchEnabled(true)
    self.m_tabViewTab:reloadData()
    if #self.goldItemList <= 4 then 
        self.m_tabViewTab:setTouchEnabled(false)
    end 
end

function LibaoCommonActivityView:onEnter()
    UIComponent:call("showPopupView", 4)
    self:setTitleName(_lang("9440416"))

    local cmd = GetGroupExchangeDataCmd.create(thisLibaoType)
    cmd:send()
    registerScriptObserver(self, self.initTableView, GOLDEXCHANGE_GROUP_LIST_CHANGE)
    registerScriptObserver(self, self.initAllExchangeData, GetGroupExchangeKey)
end

function LibaoCommonActivityView:onExit()
    unregisterScriptObserver(self, GOLDEXCHANGE_GROUP_LIST_CHANGE)
    unregisterScriptObserver(self, GetGroupExchangeKey)

    allDataList = nil
end

-- 初始化数据逻辑
function LibaoCommonActivityView:initAllExchangeData()
    if allDataList == nil then
        return
    end
    local vipLevel = GlobalDataCtr.getPlayerVipLevel()
    -- 组装数据
    for i, data in pairs(allDataList) do
        if data.para7 ~= "" then
            local tbl = string.split(data.para7, ";")
            data.vipLevel = tonumber(tbl[1]) or 1
            data.nameText = tbl[2] or ""
        else
            data.vipLevel = 1
            data.nameText = ""
        end
        data.m_canBuy = data.vipLevel > vipLevel
        self:checkGiftDown(data)
    end
    self:initTableView()
end

function LibaoCommonActivityView:checkGiftDown(itemData)
    if LiBaoController:getInstance():call("checkGiftFilesOk", itemData.popup_image,itemData.md5,itemData.type) == false then
        LuaController:call("luaUpdateNewResource", itemData.popup_image, itemData.md5, 3)
    end
end

function LibaoCommonActivityView:initTableView()
    local exchangeList = {}
    if LiBaoController.getInstance():checkHasGoldItemByShowType(thisLibaoType) then
        -- 礼包存在
        exchangeList = LiBaoController.getInstance():getCurLiBaoMapInLua(thisLibaoType)
        if #exchangeList == 0 then
            -- 礼包数据暂无，等待刷新
            return true
        end
    end

    self.m_turnNode:setVisible(true)
    self.m_pageNode:setVisible(true)

    -- 遍历礼包数据局，组装最新逻辑
    for i, exchange in pairs(exchangeList) do
        local newExchange = allDataList[exchange.id]
        if newExchange then
            -- newExchange.bought = exchange.bought
            newExchange.m_canBuy = true
        end
    end
    self.goldItemList = {}
    for key, data in pairs(allDataList) do
        self.goldItemList[#self.goldItemList + 1] = data
    end

    table.sort(self.goldItemList, function(a, b)
            return a.vipLevel < b.vipLevel
        end)
    
	if #self.goldItemList > 1 then
		self.m_turnNode:setVisible(true)
	else
		self.m_turnNode:setVisible(false)
	end
    self:initButtonTab()
	local tbl = self.goldItemList
    local num = #tbl
    if num == 0 then
        num = 1
    end
    local offsetX = 30
    local startX = 0 - (num-1)*0.5*offsetX
    self.m_pageNode:removeAllChildren()
    for i = 1, num do
        local spr = CCLoadSprite:call("createSprite", "Gold_02_gold_new.png")
        self.m_pageNode:addChild(spr)
        spr:setPositionX(startX + offsetX*(i-1))
        spr:setTag(i)
    end
    local spr = CCLoadSprite:call("createSprite", "Gold_01_gold_new.png")
    self.m_pageNode:addChild(spr)
    self.m_pageflag = spr

    -- 遍历找在当前的vip等级
    local vipLevel = GlobalDataCtr.getPlayerVipLevel()
    local curIndex = 1
    for i = #self.goldItemList, 1, -1 do
        local itemData = self.goldItemList[i]
        if itemData.vipLevel > vipLevel then
            curIndex = i
        elseif itemData.m_canBuy == true then
            curIndex = i
            break
        end
    end

    local function buyCheckFunc(itemData)
        if GlobalDataCtr.getPlayerVipLevel() < itemData.vipLevel then
            local function confirmFunc()
                local dictP = CCDictionary:create()
                local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_VIP_PIC, dictP, "103002")
                PopupViewController:addPopupInView(view)
            end
            local dia = YesNoDialog:show(getLang("9440305"), confirmFunc)
            dia:call("showCancelButton")
            return false
        elseif GlobalDataCtr.getPlayerVipEndTime() < getWorldTime() then
            local function confirmFunc()
                local dictP = CCDictionary:create()
                local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_VIP_ACTIVITY, dictP, "103004")
                PopupViewController:addPopupInView(view)
            end
            local dia = YesNoDialog:show(getLang("9440306"), confirmFunc)
            dia:call("showCancelButton")
            return false
        end
        return true
    end

	if self.m_tableView then
		self.m_tableView:resetListByNumChange(#self.goldItemList)
	else
        -- self.rewardCellSize = {}
		local listViewSize = self.listSize
		local viewPath = "game.LiBao.LibaoCommonView"
		local view = Drequire(viewPath)

	    local function createFunc(index)
            -- dump("LibaoCommonActivityView:initTableView createFunc"..index)
            return view.new():create({
            		showType = 1,
	                viewSize = listViewSize, 
	                itemData = self.goldItemList[index+1],
                    m_canBuy = self.goldItemList[index+1].m_canBuy,
                    m_buyCheck = buyCheckFunc,
	                index = index
	                })
        end

        local function refreshFunc(cell, index)
            -- dump("LibaoCommonActivityView:initTableView refreshFunc"..index)
            cell:refresh({
                itemData = self.goldItemList[index+1],
                m_canBuy = self.goldItemList[index+1].m_canBuy,
                m_buyCheck = buyCheckFunc,
                index = index
                })
        end

        local function cellMoveEvent(cell, index)
        	self.curMoveIndex = index
            self.touchMoveBtnIndex = nil
            self.m_pageflag:setPositionX(self.m_pageNode:getChildByTag(index+1):getPositionX())

            CCSafeNotificationCenter:postNotification("MSG_CHANGE_FOCUS",CCString:create(self.curMoveIndex))
        end

        local function cellTouchedEvent(cell, index)
        	if self.showType == 0 then
	            local path = "game.LiBao.LuaGoldExchangeMoreListView"
	            package.loaded[path] = nil
	            local moreView = require(path):create(self.goldItemList[index+1], false)
	            PopupViewController:addPopupView(moreView)
	        end
        end

        self.m_tableView = require("game.utility.TableViewCircle").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionHorizontal,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellMoveEvent = cellMoveEvent,
            cellTouchedEvent = cellTouchedEvent,
            cellNum     = #self.goldItemList,
            cellSize    = self.viewSize,
        })

	    self.m_listNode:addChild(self.m_tableView)
	end

    self.m_tableView:moveNextCell(curIndex - 1, true)
end

function LibaoCommonActivityView:touchMoveCell(side)
	if self.touchMoveBtnIndex == nil then
        if self.m_tableView then
            local index  =  self.curMoveIndex - 1 + side * 2
            self.m_tableView:moveNextCell(index)
            -- MyPrint("LibaoCommonActivityView:touchMoveCell index ",index)
            self.touchMoveBtnIndex = true
        end
    end
end

return LibaoCommonActivityView

