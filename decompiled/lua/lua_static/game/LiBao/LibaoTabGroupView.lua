local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
-- 首弹界面及右上礼包显示页面
local LibaoTabGroupView = class("LibaoTabGroupView",
    function()
        return PopupBaseView:create()
    end
)
LibaoTabGroupView.__index = LibaoTabGroupView


BULLION_PAYMENT_TYPE = 39

function LibaoTabGroupView:create( firstPageId )  
    local view = LibaoTabGroupView.new()
    if view:initView(firstPageId) == false then
        return nil
    end
    return view
end

function LibaoTabGroupView:initView( firstPageId )
    if self:init(true, 1) == false then
        dump("LibaoTabGroupView init error")
        return false
    end
    ModifyLibaoMgrInst:resetPriceGroupIdx()
    self.m_saveCurCellIndex = nil
    self:setHDPanelFlag(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("loadDynamicResourceByName", "equipment")
    CCLoadSprite:call("loadDynamicResourceByName", "ServerShop_face")
    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(getWinSize())

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_LibaoTabGroupView.ccbi"
    -- local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
    local CustomUtility = Drequire("Editor.CustomUtility")
    local ccbNode = CustomUtility:LoadUi(ccbiURL, self, self, true)
    if ccbNode == nil then
        dump("LibaoCommonPopupView loadccb erroron")
        return false
    end

    
    self:addChild(ccbNode)
  --  ccbNode:setPositionY(-100)
    self.m_ccbNode = ccbNode
     
 

    self.m_titleTxt:setString(getLang("9480000"))

    local offsetY = 0

    local viewSize =  self.viewSize or self.m_infoList:getContentSize() 
    self.m_infoList:setPositionY(viewSize.height + offsetY)
    local minHeight = 960
    if viewSize.height < minHeight then
        local scale = viewSize.height / minHeight
        self.m_infoList:setScale(scale)
        self.viewSize = cc.size(640, viewSize.height / scale)
        self.m_infoList:setContentSize(self.viewSize)
    else
        self.viewSize = viewSize
    end
    
    self:initaGoShop()
    -- 左右滑动按钮
    local turnNode = cc.Node:create()
    self.m_infoList:addChild(turnNode, 1)
    local libaoPngHeight = 500
    turnNode:setPosition(cc.p(0, self.viewSize.height - libaoPngHeight * 0.5))
    self.m_turnNode = turnNode

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    loadLuaResource(self.rootPath .. "/resources/LiBaoCommonView.plist")
    -- local frameStr = "Common666_ICON_jiantou01.png"
    -- local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(frameStr)
    -- if not frame then
    --     frameStr = "c513_change_btn.png"
    -- end

    local function addTurnBtn(side)
        local turnBtn = cc.ControlButton:create()
        turnBtn:setPreferredSize(cc.size(62, 62))
        turnBtn:setEnabled(true)
        local tmpNode = cc.Node:create()
        turnNode:addChild(tmpNode)
        tmpNode:addChild(turnBtn)
        local touchSacleNode = Drequire("utils.CommonTouchScaleSprite"):create("Common666_ICON_jiantou01.png", "c513_change_btn.png")
        tmpNode:addChild(touchSacleNode)
        if side == 0 then
            -- 左边箭头
            tmpNode:setPosition(cc.p(50, 0))
        else
            -- 右边箭头
            tmpNode:setPosition(cc.p(self.viewSize.width - 50, 0))
            tmpNode:setScaleX(-1)
        end
        -- CCCommonUtilsForLua:call("setButtonSprite", turnBtn, 'a_null.png')
        turnBtn:addHandleOfControlEvent(function(eventName,sender)
            self:touchMoveCell(side)
        end, CCControlEventTouchUpInside)
    end
    addTurnBtn(0)
    addTurnBtn(1)

    local pageNode = cc.Node:create()
    turnNode:addChild(pageNode)
    pageNode:setPosition(cc.p(self.viewSize.width*0.5, 35 - libaoPngHeight*0.5))
    self.m_pageNode = pageNode

    -- 首冲提示按钮
    self.m_beFirst = LiBaoController.getInstance().firstPaySign
    if self.m_beFirst and CCCommonUtilsForLua:isFunOpenByKey("daily_pay_first") then
        local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
        self.m_infoList:addChild(view, 2)
        view:setPosition(cc.p(50, self.viewSize.height - 100))
        self.m_FirstSign = view
    else
        self.m_beFirst = false
    end

    -- 各按钮页签
    self.m_btnLbl1:setString(getLang("9480001"))
    self.m_btnLbl2:setString(getLang("9480002"))
    self.m_btnLbl1:setColor(self:getTabTxtColor(1))
    self.m_btnLbl2:setColor(self:getTabTxtColor(2))

    self:registerTouchFuncs()

    self:initExchangeInfo()
    registerNodeCcbEventHandler(self, ccbNode)

    self.btnShow = {}
    self.btnShow[2] = true
    local width = self.viewSize.width
    if self.tabItemList[1] then
        self.btnShow[1] = true
    else
        self.m_btnTab_1:setVisible(false)
    end
    if #self.groupList > 0 then
        self.btnShow[3] = true
        self.m_btnLbl3:setColor(self:getTabTxtColor(3))
    else
        self.m_tab4Spr:setVisible(false)
        self.m_btnTab_4:setVisible(false)
        self.m_btnTab_3:setVisible(false)
    end

    -- 蛋疼的没想一套写法的逻辑，直接把全部情况都展示来计算
    -- 第二项必然存在
    if self.btnShow[1] and not self.btnShow[3] then
        -- 第一项有，第三项咩有
        local btnW = width / 2
        for i = 1, 2 do
            local btn = self["m_btnTab_"..i]
            local baseNode = self["m_tabNode" .. i]
            btn:setPreferredSize(cc.size(btnW, 56))
            baseNode:setPositionX(btnW * ( i - 0.5))
        end
    elseif not self.btnShow[1] and self.btnShow[3] then
        -- 第一项咩有，第三项有
        local btn4_Offset = 80
        local btnW = (width - btn4_Offset) / 2
        for i = 2, 3 do
            local btn = self["m_btnTab_"..i]
            local baseNode = self["m_tabNode" .. i]
            btn:setPreferredSize(cc.size(btnW, 56))
            baseNode:setPositionX(btnW * ( i - 1 - 0.5))
        end
    elseif not self.btnShow[1] and not self.btnShow[3] then
        -- 第一项咩有，第三项咩有
        self.m_tabNode2:setPositionX(width*0.5)
        self.m_btnTab_2:setPreferredSize(cc.size(width, 56))
    end

    self.firstPageId = firstPageId
    local isFind = false
    if self.firstPageId and self.groupList then
        if self.btnShow[1] then
            isFind = table.find( self.tabItemList[1], function ( cur )
                return self.firstPageId == cur.id
            end)
            if isFind then self:onClickBtn(1) end
        end
        if not isFind and self.btnShow[3] then
            for _,value in pairs(self.groupList) do
                isFind = table.find( self.tabItemList[value] , function ( cur )
                    return self.firstPageId == cur.id
                end)
                if isFind then 
                    self:onClickBtn(3, value)
                    break 
                end
            end
        end
    end

    if not isFind then
        for i = 1, 3 do
            if self.btnShow[i] then
                self:onClickBtn(i)
                break
            end
        end
    end

    ModifyLibaoMgrInst:tryListenPayBack()
    return true
end

function LibaoTabGroupView:onEnter()
    dump("LibaoTabGroupView enter ~~~~~~~~~~~")
    registerScriptObserver(self, self.updatePlayerGold, PAYMENT_COMMAND_RETURN)   --购买成功通知金币变化
    self:updatePlayerGold()
    registerScriptObserver(self, self.reinitView, "GoldExchange.Change.end")
    registerScriptObserver(self, self.reinitView_v1, "GoldExchange.Change.end.v1")
    registerScriptObserver(self, self.onGetCallPaymentMsg, "gold_callPayment_notify")
end

function LibaoTabGroupView:onExit()
    dump("LibaoTabGroupView onExit ~~~~~~~~~~~")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "GoldExchange.Change.end")
    unregisterScriptObserver(self, "GoldExchange.Change.end.v1")
    unregisterScriptObserver(self, "gold_callPayment_notify")
end

function LibaoTabGroupView:updatePlayerGold()
    self.m_goldNum:setString(CC_CMDITOA(GlobalDataCtr.getPlayerGold()))
end


function LibaoTabGroupView:onTouchBegan(x, y)
    return true
end

function LibaoTabGroupView:onTouchMoved(x, y)

end

function LibaoTabGroupView:onTouchEnded(x, y)
end


function LibaoTabGroupView:update(dt)
    
end

function LibaoTabGroupView:onCloseBtnClick()
    PopupViewController:call("removePopupView", self)
end

function LibaoTabGroupView:initExchangeInfo()
    local list = LiBaoController.getInstance():getGoldExchangeList()
    -- dump(list, "LibaoTabGroupView:initExchangeInfo list is: ", 2)
    local type1List = {}
    for key, item in pairs(list) do
        if item.type == "1" and item.popup_image ~= "hide" then
            type1List[#type1List+1] = item
        end
    end

    table.sort( type1List, function(a, b)
        return tonumber(a.dollar) < tonumber(b.dollar)
    end)

    local analyticID = GlobalDataCtr.getAnalyticID()
    -- analyticID == "mycard"
    --     or

    if  analyticID == "gash" then
        local tbl = {}
        tbl.id = "-1"
        tbl.type = "1"
        type1List[#type1List+1] = tbl
    end

    local tabList = ModifyLibaoMgrInst:getTabShowTypeBySort()
    -- ModifyLibaoMgrInst:getTabShowTypeBySort()
    -- LiBaoController.getInstance():getTabShowTypeBySort()
    self.tabItemList = clone(tabList)
    local sortKey = CCCommonUtilsForLua:getPropById("99035", "k1")
    local removeKey = CCCommonUtilsForLua:getPropById("99035", "k2") -- 需要屏蔽的 道具

    local sortTable = {}
    if sortKey ~= "" then
        sortTable = string.split(sortKey, ";")
    end

    local removeMap = {}
     if removeKey and removeKey ~= "" then
       local removeTable = string.split(removeKey, ";")
       for key, value in pairs(removeTable) do
        -- body
         removeMap[value] = value
       end
    end

    local ipCountryData = LiBaoController.getInstance():getViewCountryData()
    for key, value in pairs(ipCountryData) do
        -- body
         removeMap[value] = value
       end
    
    local groupList = {}
    for _, key in pairs(sortTable) do
        local newKey = tonumber(key) or 1
        if newKey ~= 1 and  tabList[tostring(newKey)] and newKey ~= 999 and newKey ~= BULLION_PAYMENT_TYPE  then
            groupList[#groupList + 1] = newKey
        end
    end
    for key, item in pairs(tabList) do
        if key ~= 1 and key ~= 999 and   key ~= BULLION_PAYMENT_TYPE  and not table.findVar(groupList, key) then
            if not removeMap[tostring(key)] then 
                 groupList[#groupList + 1] = key
            end 
           
        end
    end

    if  GlobalDataCtr.isOpenCokPayment() and  (not table.isNilOrEmpty(self.tabItemList[BULLION_PAYMENT_TYPE]))  then 
		local tbl = {} 
        tbl[#tbl+1] = BULLION_PAYMENT_TYPE
        
        for index = 1, #groupList do
            local key = groupList[index]
            tbl[#tbl+1] = key
        end 

        groupList = tbl
    end 

    self.tabItemList[2] = type1List
    self.groupList = groupList
    self.beSortList = {}
end

------------------------------------ 右上tablist部分逻辑 Start ------------------------------------
-- 点击右上的分页显示
local itemTabCell = class("itemTabCell", function()
    return CCTableViewCell:new()
end)
local itemTabCellSize = cc.size(260, 80)
function itemTabCell:create(param)
    self:setContentSize(itemTabCellSize)
    local bg = CCLoadSprite:call("createSprite","Common666_butten_cheng2.png")
    self:addChild(bg)
    bg:setPosition(cc.p(itemTabCellSize.width*0.5, itemTabCellSize.height * 0.5))
    local bgSize = bg:getContentSize()
    bg:setScaleX((itemTabCellSize.width - 15)/ bgSize.width)
    bg:setScaleY((itemTabCellSize.height - 4) / bgSize.height)
    bg:setVisible(false)
    self.m_bg = bg

    local bg2 = CCLoadSprite:call("createSprite","Common666_butten_lan2.png")
    self:addChild(bg2)
    bg2:setPosition(cc.p(itemTabCellSize.width*0.5, itemTabCellSize.height * 0.5))
    local bgSize = bg:getContentSize()
    bg2:setScaleX((itemTabCellSize.width - 15)/ bgSize.width)
    bg2:setScaleY((itemTabCellSize.height - 4) / bgSize.height)
    bg2:setVisible(false)
    self.m_bg2 = bg2

    local name = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    name:setColor(cc.c3b(251, 235, 187))
    self.m_name = name
    self:addChild(name)
    name:setPosition(cc.p(itemTabCellSize.width*0.5, itemTabCellSize.height*0.5))

    self:refresh(param)
    return self
end

function itemTabCell:refresh(param)
    self.m_key = param.itemData
    self.m_curIndex = param.curIndex
    self.m_name:setString(getLang(tostring(9480000 + self.m_key)))
    -- self.m_name:setString("@李泰揆 &"..tostring(self.m_key))

    if self.m_curIndex == self.m_key then
        self.m_bg:setVisible(true)
        self.m_bg2:setVisible(false)
        self.m_name:setColor(cc.c3b(251, 235, 187))
    else
        self.m_bg:setVisible(false)
        self.m_bg2:setVisible(true)
        self.m_name:setColor(cc.c3b(190, 192, 195))
    end
end

function LibaoTabGroupView:onGoServerShop()
    if GlobalDataCtr.isOpenCokPayment() and CCCommonUtilsForLua:isFunOpenByKey("server_shop_link") then 
        GameController:call("goTurntoUrl", "https://cok-pay.elex.com/")
    end 
end 
function LibaoTabGroupView:initTabListData()
    if not self.m_tabListTableView then
        local height = itemTabCellSize.height * #self.groupList
        if height > 520 then
            height = 520
        end
        local listViewSize = cc.size(itemTabCellSize.width, height)
        self.m_TabListNode:setContentSize(listViewSize)
        self.m_TabListBg:setPreferredSize(cc.size(itemTabCellSize.width, height+10))
        self.m_TabListBg:setPositionY(height + 5)

        local function createFunc(index)
            return itemTabCell.new():create({
                itemData = self.groupList[index + 1],
                index = index + 1,
                curIndex = self.m_showIndex
                })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.groupList[index+1],
                index = index + 1,
                curIndex = self.m_showIndex
                })
        end

        local function touchFunc(cell)
            if self.m_tabIndex ~= 3 or cell.m_key ~= self.m_showIndex then
                -- 切换显示
                self:onClickBtn(3, cell.m_key)
            end
        end

        local function cellSizeFunc(view, index)
            return itemTabCellSize
        end

        self.m_tabListTableView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellNum     = #self.groupList,
            cellSize    = itemTabCellSize,
            cellSizeFunc = cellSizeFunc,
            touchFunc = touchFunc,
        })

        self.m_TabListNode:addChild(self.m_tabListTableView)
    else
        self.m_tabListTableView:resetListByNumChange(#self.groupList)
    end
end
------------------------------------ 右上tablist部分逻辑 Ended ------------------------------------
------------------------------------ 礼包显示部分逻辑 Start ------------------------------------
--itemCell
local itemCell = class("itemCell", function()
    return CCTableViewCell:new()
end)
local itemCellSize = cc.size(640, 980)
local itemCell2Size = cc.size(640, 118)
function itemCell:create(param)
    self.viewSize = param.viewSize
    self:refresh(param)
    return self
end

function itemCell:refresh(param)
    if self.cell then
        self.cell:removeFromParent()
        self.cell = nil
    end
    self.itemData = param.itemData
    self.itemType = self.itemData.type
    if self.itemData.type ~= "3" then
        local cell = Drequire("game.LiBao.LuaGoldExchangeItemView_NEW").new(param)
        self:addChild(cell)
        self.cell = cell
        self:setContentSize(itemCell2Size)
    else
        local viewPath = ModifyLibaoMgrInst:getLibaoViewPath()
        -- "game.LiBao.LibaoCommonView"
        local view = Drequire(viewPath)
        
        local cell = view.new():create({
            viewSize = self.viewSize,
            showType = 1,
            itemData = self.itemData
        },self)
        self:addChild(cell)
        self.cell = cell
        self:setContentSize(self.viewSize)
        self.cell:refresh(param)

        if self:abandonCellUpdateFunc() then
            cell.update = function ( cellIns )
                
            end
            cell.m_timeLabel:setString( '' )
            cell.m_hourglass:setVisible( false )
        end
    end
end

function LibaoTabGroupView:getDotResPng(  )
    return "Gold_02_gold_new.png" , "Gold_01_gold_new.png"
end

function LibaoTabGroupView:showPageNode(num)
    local offsetX = 30
    local startX = 0 - (num-1)*0.5*offsetX
    self.m_pageNode:removeAllChildren()
    local dark,bright = self:getDotResPng()
    for i = 1, num do
        local spr = CCLoadSprite:call("createSprite", dark)
        spr:setScale(0.9)
        self.m_pageNode:addChild(spr)
        spr:setPositionX(startX + offsetX*(i-1))
        spr:setTag(i)
    end
    local spr = CCLoadSprite:call("createSprite", bright)
    spr:setScale(0.85)
    self.m_pageNode:addChild(spr)
    self.m_pageflag = spr
end

function LibaoTabGroupView:abandonCellUpdateFunc(  )
    return false
end

function LibaoTabGroupView:getCreateCellEvent()
    local createCellEv = self.m_createCellEv
    if not createCellEv then
        createCellEv = utils.getEventClass():create()
        self.m_createCellEv = createCellEv
    end
    return createCellEv
end

function LibaoTabGroupView:getMoveCellEvent()
    local moveCellEv = self.m_moveCellEv
    if not moveCellEv then
        moveCellEv = utils.getEventClass():create()
        self.m_moveCellEv = moveCellEv
    end
    return moveCellEv
end

function LibaoTabGroupView:getLibaoViewPath()
    return ModifyLibaoMgrInst:getLibaoViewPath()
end

function LibaoTabGroupView:initTableView(showIndex)
    if not self.tabItemList[showIndex] then
        self.tabItemList[showIndex] = {}
    end
    if not self.beSortList[showIndex] then
        table.sort(self.tabItemList[showIndex], function(a, b) 
            return tonumber(a.popup) > tonumber(b.popup)
        end)
        self.beSortList[showIndex] = true
    end
    self.m_tableViewShowindex = showIndex

    local tbl = self.tabItemList[self.m_tableViewShowindex]
    local num = #tbl
    if num == 0 then
        num = 1
    end
    self:showPageNode(num)

    if self.m_tableView then
        self.m_tableView:resetListByNumChange(#self.tabItemList[self.m_tableViewShowindex])
        self.m_tableView:setVisible(true)
    else
        -- self.rewardCellSize = {}
        local listViewSize = self.viewSize
        local viewPath = self:getLibaoViewPath()
        -- "game.LiBao.LibaoCommonView"
        local view = Drequire(viewPath)

        local tbl = self.tabItemList[self.m_tableViewShowindex]
        --utils.dump(self.tabItemList, "LibaoTabGroupView:initTableView tabItemList")
        local pageOrder = 0
        if self.firstPageId then
            for k, v in ipairs(tbl) do
                if tostring(self.firstPageId) == tostring(v.id) then
                    pageOrder = k - 1
                    break
                end
            end
        end

        local function createFunc(index)
            local ret = view.new():create({
                    showType = 1,
                    viewSize = listViewSize, 
                    itemData = self.tabItemList[self.m_tableViewShowindex][index+1],
                    index = index
                    },self)
            if self:abandonCellUpdateFunc() then
                ret.update = function ( retIns )
                    
                end

                ret.m_timeLabel:setString( '' )
                ret.m_hourglass:setVisible( false )
            end

            self:getCreateCellEvent():emit(ret)
            return ret
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.tabItemList[self.m_tableViewShowindex][index+1],
                index = index
                })

            self:getCreateCellEvent():emit(cell,"refresh")
        end

        local function cellMoveEvent(cell, index)
            self.curMoveIndex = index
            self.currentCell = cell
            self.touchMoveBtnIndex = nil
            self.m_TabListNode:setVisible(false)
            if self.m_pageflag and self.m_pageNode and self.m_pageNode:getChildByTag(index+1) then
                self.m_pageflag:setPositionX(self.m_pageNode:getChildByTag(index+1):getPositionX())
            end
            self:getMoveCellEvent():emit()
        end

        local function cellTouchedEvent(cell, index)
            -- if self.showType == 0 then
                if self.canShowLibaoInfo and not self:canShowLibaoInfo() then
                    return
                end
                local path = "game.LiBao.LuaGoldExchangeMoreListView"
                package.loaded[path] = nil
                local moreView = require(path):create(self.tabItemList[self.m_tableViewShowindex][index+1], false)
                PopupViewController:addPopupView(moreView)
            -- end
        end

        self.m_tableView = Drequire("game.utility.TableViewCircle").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionHorizontal,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellMoveEvent = cellMoveEvent,
            cellTouchedEvent = cellTouchedEvent,
            cellNum     = #self.tabItemList[self.m_tableViewShowindex],
            numFunc = function()
                -- return #self.tabItemList[self.m_tableViewShowindex]
                if self.tabItemList and self.tabItemList[self.m_tableViewShowindex] and #self.tabItemList[self.m_tableViewShowindex] then
                else
                    self.m_tableViewShowindex = 1
                    self:onClickBtn(3, self.groupList[1])
                end
                return self.tabItemList and self.tabItemList[self.m_tableViewShowindex] and #self.tabItemList[self.m_tableViewShowindex] or 0
            end,
            cellSize    = self.viewSize,
        })

        self.m_infoList:addChild(self.m_tableView)
        if pageOrder and pageOrder > 0 and pageOrder < #self.tabItemList[self.m_tableViewShowindex] then
            self.m_tableView:moveNextCell(pageOrder, true)
        end
    end
    self.m_tableView:setPositionY(0)
    
    if self.curMoveIndex then
        self.m_pageflag:setPositionX(self.m_pageNode:getChildByTag(self.curMoveIndex+1):getPositionX())
    else
        self.m_pageflag:setPositionX(0)
    end

    if self.m_goldTableView then
        self.m_goldTableView:setVisible(false)
    end
    
    if self.m_bullionTableView then
        self.m_bullionTableView:setVisible(false)
    end

    if #self.tabItemList[self.m_tableViewShowindex] > 1 then
        self.m_turnNode:setVisible(true)
    else
        self.m_turnNode:setVisible(false)
    end

end
------------------------------------ 礼包显示部分逻辑 Ended ------------------------------------
------------------------------------ 购买金币部分逻辑 Start ------------------------------------
local itemGoldCell = class("itemGoldCell", function()
    return CCTableViewCell:new()
end)
function itemGoldCell:create(param)
    self:refresh(param)
    return self
end

function itemGoldCell:refresh(param)
    if self.cell then
        self.cell:removeFromParent()
        self.cell = nil
    end
    self.itemData = param.itemData
    self.itemType = self.itemData.type
    local cell = Drequire("game.LiBao.LuaGoldExchangeItemView_NEW").new(param)
    self:addChild(cell)
    self.cell = cell
    self:setContentSize(itemCell2Size)
end

function LibaoTabGroupView:initGoldTableView()
    local showIndex = 2
    if not self.tabItemList[showIndex] then
        self.tabItemList[showIndex] = {}
    end
    if self.m_tableView then
        self.m_tableView:setVisible(false)
        self.m_tableView:setPositionY(0 - self.viewSize.height)
    end
    
    if self.m_bullionTableView then
        self.m_bullionTableView:setVisible(false)
    --    self.m_bullionTableView:setPositionY(0 - self.viewSize.height)
    end

    
    self.m_turnNode:setVisible(false)

    self.m_goldTableList = {}
    for index, item in pairs(self.tabItemList[showIndex]) do
        self.m_goldTableList[index] = item
    end

    local subcribeMgr = require("game.LiBao.NewSubscribe.NewSubscribeMgr").getInstance()
    if subcribeMgr:isSubscribeOpen() then
        self.m_goldTableList[#self.m_goldTableList + 1] = {showSubscribe = true}
    end
  
    

    if self.m_goldTableView then
        self.m_goldTableView:resetListByNumChange(#self.m_goldTableList)
        self.m_goldTableView:setVisible(true)
    else
        -- self.rewardCellSize = {}
        local listViewSize = self.viewSize

        local function createFunc(index)
            return itemGoldCell.new():create({
                viewSize = self.viewSize,
                itemData = self.m_goldTableList[index + 1]
                })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.m_goldTableList[index+1]
                })
        end

        local function cellSizeFunc(view, index)
            return itemCell2Size
        end

        self.m_goldTableView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellNum     = #self.m_goldTableList,
            cellSize    = itemCell2Size,
            cellSizeFunc = cellSizeFunc,
        })

        self.m_infoList:addChild(self.m_goldTableView)
        -- local scale = self.m_infoList:getScale()
        -- self.m_goldTableView:setScale(1/scale)
    end
end


function LibaoTabGroupView:initaGoShop()
    local tittle =   CCCommonUtilsForLua:getPropByIdGroup("data_config","server_shop","k1")
    local des =   CCCommonUtilsForLua:getPropByIdGroup("data_config","server_shop","k2")
    local buttonName =   CCCommonUtilsForLua:getPropByIdGroup("data_config","server_shop","k3")
    
    if self.m_pLabelServerTittle then 
        self.m_pLabelServerTittle:setString(getLang(tittle))
    end 

    if self.m_pLabelServerDes then 
       self.m_pLabelServerDes:setString(getLang(des))
    end 
     

    if self.m_pLabelButtonName then 
        self.m_pLabelButtonName:setString(getLang(buttonName))
    end 
     
    
end 
function LibaoTabGroupView:initBullionTableView()
    local showIndex = 39

    if  self.m_pNodeGoShop and  GlobalDataCtr.isOpenCokPayment() and CCCommonUtilsForLua:isFunOpenByKey("server_shop_link") then 
        self.m_pNodeGoShop:setVisible(true)
    end 
    if not self.tabItemList[showIndex] then
        self.tabItemList[showIndex] = {}
    end
     
    
    table.sort(self.tabItemList[showIndex], function(a, b)
        return tonumber(a.bullion_doller) < tonumber(b.bullion_doller)
    end )
    if self.m_tableView then
        self.m_tableView:setVisible(false)
      --  self.m_tableView:setPositionY(0 - self.viewSize.height)
    end

    if self.m_goldTableView then
        self.m_goldTableView:setVisible(false)
   --     self.m_goldTableView:setPositionY(0 - self.viewSize.height)
    end
    self.m_turnNode:setVisible(false)

    self.m_bullionTableList = {}
    for index, item in pairs(self.tabItemList[showIndex]) do
        self.m_bullionTableList[index] = item
    end


    if self.m_bullionTableView then
        self.m_bullionTableView:resetListByNumChange(#self.m_bullionTableList)
        self.m_bullionTableView:setVisible(true)
    else
        -- self.rewardCellSize = {}
        local listViewSize = self.viewSize

        local function createFunc(index)
            return itemGoldCell.new():create({
                viewSize = self.viewSize,
                itemData = self.m_bullionTableList[index + 1],
                isBullionPayment = true --是否为金条支付
                })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.m_bullionTableList[index+1],
                isBullionPayment = true --是否为金条支付
                })
        end

        local function cellSizeFunc(view, index)
            return itemCell2Size
        end

        self.m_bullionTableView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellNum     = #self.m_bullionTableList,
            cellSize    = itemCell2Size,
            cellSizeFunc = cellSizeFunc,
        })

        self.m_infoList:addChild(self.m_bullionTableView)
        -- local scale = self.m_infoList:getScale()
        -- self.m_goldTableView:setScale(1/scale)
    end
end
------------------------------------ 购买金币部分逻辑 Ended ------------------------------------

function LibaoTabGroupView:touchMoveCell(side)
    if self.touchMoveBtnIndex == nil then
        if self.m_tableView then
            self.m_tableView:moveNextCell(self.curMoveIndex - 1 + side * 2)
            self.touchMoveBtnIndex = true
        end
    end
end

-- 热卖
function LibaoTabGroupView:onClickBtn1()
    self:onClickBtn(1)
end

-- 金币
function LibaoTabGroupView:onClickBtn2()
    self:onClickBtn(2)
end

-- 组合的部分
function LibaoTabGroupView:onClickBtn3()
    self:onClickBtn(3, self.m_showIndex or self.groupList[1])
end

-- 龙韵石
function LibaoTabGroupView:onClickBtn4()
    -- self:onClickBtn(3, )
    if not self.m_TabListNode:isVisible() then
        self.m_TabListNode:setVisible(true)
        if self.m_tableView then
            self.m_tableView:setTableTouchEnabled(false)
        end
        self:initTabListData()
    else
        self.m_TabListNode:setVisible(false)
        if self.m_tableView then
            self.m_tableView:setTableTouchEnabled(true)
        end
    end

end

function LibaoTabGroupView:getTabTxtColor(idx)
    local lab_color = self.m_selectTabIndex == idx and cc.c3b(248, 241, 195) or cc.c3b(190, 192, 195)
    return lab_color
end

function LibaoTabGroupView:onClickBtn(index, tabIndex)
    self.m_TabListNode:setVisible(false)

     if self.m_pNodeGoShop then
        self.m_pNodeGoShop:setVisible(false)
    end
    for i = 1, 3 do
        if i == index then
            self["m_btnTab_"..i]:setEnabled(false)
        else
            self["m_btnTab_"..i]:setEnabled(true)
        end
    end
    self.m_selectTabIndex = index

    local showIndex = index
    -- self.m_showIndex 当前第三项显示的内容
    if index == 3 then
        showIndex = tabIndex
        self.m_showIndex = showIndex
    else
        self.m_showIndex = self.m_showIndex or self.groupList[1]
    end
    if self.btnShow[3] then
        self.m_btnLbl3:setString(getLang(tostring(9480000 + self.m_showIndex)))
        self.m_btnLbl3:setColor(self:getTabTxtColor(3))
    end
    self.m_btnLbl1:setColor(self:getTabTxtColor(1))
    self.m_btnLbl2:setColor(self:getTabTxtColor(2))

    -- 当前显示什么页签
    self.m_tabIndex = index
    if index == 2 then
        if self.m_beFirst and self.m_FirstSign then
            self.m_FirstSign:setVisible(false)
        end
        self:initGoldTableView()
    else
        if self.m_beFirst and self.m_FirstSign then
            self.m_FirstSign:setVisible(true)
        end

        if showIndex == BULLION_PAYMENT_TYPE then 
            self:initBullionTableView(showIndex)
        else 
            self:initTableView(showIndex)
            self.m_tableView:setTableTouchEnabled(true)
        end 
       
       
    end
end

function LibaoTabGroupView:reAdjustPageIndex( lastBuyLibao,lastPageIndex )
    local goldItemList = self.m_tableViewShowindex and 
        not table.isNilOrEmpty(self.tabItemList[self.m_tableViewShowindex]) and
        self.tabItemList[self.m_tableViewShowindex]

    if not goldItemList then
        return lastPageIndex
    end

    if table.isNilOrEmpty(goldItemList) then
        return lastPageIndex
    end

    local pg = lastBuyLibao.priceGroup
    if string.isNilOrEmpty(pg) then
        return lastPageIndex
    end

    local all_len = #goldItemList
    for i=0,0xff do
        local ti_arr = i == 0 and {lastPageIndex} or {lastPageIndex - i,lastPageIndex + i}
        local reachEdge = false
        for _,v in ipairs(ti_arr) do
            reachEdge = reachEdge or (v < 1 or v > all_len)
        end

        if reachEdge then
            break
        end
        for _,v in ipairs(ti_arr) do
            local itemData = goldItemList[v]
            if not table.isNilOrEmpty(itemData) then
                if pg == itemData.priceGroup or lastBuyLibao.id == itemData.id then
                    return v
                end
            end
        end
    end

    return lastPageIndex
end

function LibaoTabGroupView:reinitView_v1( )
    local lastBuyLibao = ModifyLibaoMgrInst:recLastBuyLiabo()
    local lastPageIndex = ModifyLibaoMgrInst:recPayPageIndex()
    self:reinitView()

    if lastBuyLibao and lastPageIndex then
        local cur,max = ModifyLibaoMgrInst:getLiBaoBuyTimes(lastBuyLibao),
                    LiBaoController.getInstance():getLiBaoMaxCount(lastBuyLibao)

        lastPageIndex = self:reAdjustPageIndex(lastBuyLibao,lastPageIndex)
        local need_stay_old_page = true
        repeat
            -- 无限购,买完还停在购买页
            if max < 0 then
                break
            end

            -- 限购,但次数还有,买完还停在购买页
            if cur < max then
                break
            end

            -- 限购,次数用完,但该组还有其它礼包,买完还停在购买页
            local sg = ModifyLibaoMgrInst:getSameGroupData(lastBuyLibao)
            if not table.isNilOrEmpty(sg) then
                lastBuyLibao = sg[1]
                break
            end

            -- 其它情况,买完跳到别的页签
            need_stay_old_page = false
        until true

        if need_stay_old_page then
            self:refreshLibao(lastBuyLibao,lastPageIndex)
            ModifyLibaoMgrInst:resetPriceGroupIdx()
            ModifyLibaoMgrInst:resetPayPageIndex()
            local tbView = self.m_tableView

            local cell = tbView:cellAtIndex(lastPageIndex - 1)
            if cell and tolua.type(cell,"cc.Node") then
                local idx = ModifyLibaoMgrInst:tellLibaoInGroupIndex(lastBuyLibao)
                if idx then
                    cell:setCurShow(idx)
                end
            end
        end
    end

    if self.m_tabIndex ~= 2 and self.m_FirstSign then
        self.m_beFirst = not not LiBaoController.getInstance().firstPaySign
        self.m_FirstSign:setVisible(self.m_beFirst)
    end
end


-- 重新初始化礼包界面
function LibaoTabGroupView:reinitView( )
    if self.m_saveCurCellIndex == nil then
        return
    end
    
    dump("LibaoTabGroupView:reinitView+++")
    self:initExchangeInfo()
    local tbl = self.tabItemList[self.m_tableViewShowindex] or {}
    local listSize = #tbl
    self:showPageNode(#tbl)
    if self.m_tableView then
        table.sort(tbl, function(a, b) 
            local newPopupA = LiBaoController.getInstance():getNewPopupValue(a)
            local newPopupB = LiBaoController.getInstance():getNewPopupValue(b)
            if newPopupA == newPopupB then
                return tonumber(a.id) > tonumber(b.id)
            end
            return newPopupA > newPopupB
        end)

        self.m_tableView:resetListByNumChange(#tbl)
        if self.m_saveCurCellIndex 
            and self.m_saveCurCellIndex <= listSize
            then
            self.m_tableView:moveNextCell(self.m_saveCurCellIndex, true)
            -- self.m_pageflag:setPositionX(self.m_pageNode:getChildByTag(self.m_saveCurCellIndex+1):getPositionX())
        end
    end
    self.m_saveCurCellIndex = nil
end

function LibaoTabGroupView:onGetCallPaymentMsg()
    self.m_saveCurCellIndex = self.curMoveIndex
    self.m_goldItemNum = #self.tabItemList[self.m_tableViewShowindex]

end

function LibaoTabGroupView:refreshLibao( libaoData,pageIndex )
    if self.m_tableViewShowindex and not table.isNilOrEmpty(self.tabItemList[self.m_tableViewShowindex]) then
        self.tabItemList[self.m_tableViewShowindex][pageIndex] = libaoData
        self.m_tableView:reloadData()
        self.m_tableView:moveNextCell(pageIndex - 1,true)
    end
end

function LibaoTabGroupView:onCleanup()
    LiBaoController.getInstance():destoryFactory()
end

return LibaoTabGroupView

