local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
LuaGoldExchangeAdView = class("LuaGoldExchangeAdView",
	function()
        return cc.Layer:create() 
	end
)
LuaGoldExchangeAdView.__index = LuaGoldExchangeAdView

local AdCellSize = CCSize(640, 570)
local AdCellSize2 = CCSize(640, 500)
-------------------------------------------- LuaGoldExchangeAdSmallCell Start --------------------------------------------
local AdSmallCellSize = CCSize(640, 115)
local LuaGoldExchangeAdSmallCell = class("LuaGoldExchangeAdSmallCell", function()
    return CCTableViewCell:new()
end)

function LuaGoldExchangeAdSmallCell:create(param)
    -- dump(param, " LuaGoldExchangeAdSmallCell is ~~~~~~~ create ~~~")
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_GoldAdCommonSmallCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("LuaGoldExchangeAdSmallCell loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self:setContentSize(AdSmallCellSize)
    self:addChild(nodeccb)
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    loadLuaResource(self.rootPath .. "/resources/LiBaoCommonView.plist")

    self:refresh(param)

    local function onNodeEvent(event)
        if event == "enter" then
            self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
        elseif event == "exit" then
            self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        end
    end
    self:registerScriptHandler(onNodeEvent)
    
    --初始化界面
    return self
end

function LuaGoldExchangeAdSmallCell:refresh(param)
    dump(param, " LuaGoldExchangeAdSmallCell is ~~~~~~~ refresh ~~~")
    local itemData = param.itemData
    self.itemData = itemData

    self.m_nameTxt:setSystemFontSize(30)
    self.m_nameTxt:setDimensions(0, 0)
    if itemData.id == - 1 then
        -- 走默认界面
        self.m_iconNode:setVisible(false)
        self.m_nameTxt:setString(getLang(itemData.name))
        self.m_getGoldNumText:setString("")
        self.m_newPriceLabel:setString("")
        self.m_costBtn:setEnabled(false)
        self.m_timeLabel:setString("")
        self.m_sprTime:setVisible(false)
    else
        self.m_iconNode:setVisible(true)
        self.m_nameTxt:setString(getLang(itemData.name))
        self.m_getGoldNumText:setString("Gold+"..itemData.gold_doller)
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self.m_newPriceLabel:setString(newPrice)
        self.m_costBtn:setEnabled(true)
        self:updateLibaoTime()
        self.m_sprTime:setVisible(true)
        dump(" itemData.m_stamp is: "..tostring(itemData.m_stamp))
        local tbl = string.split(itemData.m_stamp, "|")
        self.m_descLabel:setVisible(false)

        local frame = nil
        if tbl[1] and tbl[1] ~= "" and tbl[1] ~= "0" then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(tbl[1]..".png")
            if not frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(tbl[1]..".jpg")
            end
        elseif tbl[2] then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(tbl[2]..".png")
            if not frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(tbl[2]..".jpg")
            end
        else
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_gold.png")
            self.m_descLabel:setVisible(true)
            if itemData.only_once == "1" then
                self.m_descLabel:setString(getLang("101237"))
            else
                self.m_descLabel:setString("")
            end
        end

        if frame then
            self.m_iconSpr:setVisible(true)
            self.m_iconSpr:setSpriteFrame(frame)
        else
            self.m_iconSpr:setVisible(false)
        end
    end

    local nameSize = self.m_nameTxt:getContentSize()
    if nameSize.width > 270 then
        self.m_nameTxt:setDimensions(270, 0)
        local scale = nameSize.width / 270
        if scale > 1.5 then
            scale = 1.5
        end
        self.m_nameTxt:setSystemFontSize(30/scale)
    end

    if param.index%2 == 0 then
        self.m_subBg1:setVisible(true)
        self.m_subBg2:setVisible(false)
    else
        self.m_subBg1:setVisible(false)
        self.m_subBg2:setVisible(true)
    end
end

-- 更新礼包显示时间
function LuaGoldExchangeAdSmallCell:updateLibaoTime()
    local curTime = getWorldTime()
    local lastTime = ""
    if self.itemData.time > 0 then
        local gapTime = self.itemData["end"] - curTime
        local count = math.floor(gapTime/(self.itemData.time*3600))
        lastTime = self.itemData["end"] - self.itemData.time*3600*count - curTime
    else
        lastTime = self.itemData["end"] - curTime
    end
    if lastTime < 0 then
        lastTime = 0
    end
    self.m_timeLabel:setString(format_time(lastTime))
    self.m_sprTime:setPositionX(self.m_timeLabel:getPositionX()-self.m_timeLabel:getContentSize().width)
    if lastTime <= 0 then
        -- PopupViewController:call("getInstance"):call("removeAllPopupView")
    end

end

function LuaGoldExchangeAdSmallCell:update()
    if self.itemData.id ~= - 1 then
        self:updateLibaoTime()
    end
end

function LuaGoldExchangeAdSmallCell:onClickCostBtn()
    if self.itemData.id ~= - 1 then
        local path = "game.LiBao.LuaGoldExchangeMoreListView"
        package.loaded[path] = nil
        local moreView = require(path):create(self.itemData, true)
        PopupViewController:addPopupView(moreView)
    end
end

-------------------------------------------- LuaGoldExchangeAdSmallCell Ended --------------------------------------------
-------------------------------------------- NewLuaGoldExchangeAdSmallCell Start --------------------------------------------


local NewAdSmallCellSize = CCSize(640, 110)
local NewLuaGoldExchangeAdSmallCell = class("NewLuaGoldExchangeAdSmallCell", function()
    return CCTableViewCell:new()
end)

function NewLuaGoldExchangeAdSmallCell:create(param)
    -- dump(param, " LuaGoldExchangeAdSmallCell is ~~~~~~~ create ~~~")
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_GoldAdCommonSmallCell_v2.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("NewLuaGoldExchangeAdSmallCell loadccb NewLua_GoldAdCommonCell error")
        return false
    end
    self:setContentSize(AdSmallCellSize)
    self:addChild(nodeccb)
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    loadLuaResource(self.rootPath .. "/resources/LiBaoCommonView.plist")

    self:refresh(param)
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then

        else
            return self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false) 
    local function onNodeEvent(event)
        if event == "enter" then
            self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
        elseif event == "exit" then
            self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        end
    end
    self:registerScriptHandler(onNodeEvent)
    
    --初始化界面
    return self
end

function NewLuaGoldExchangeAdSmallCell:refresh(param)
    dump(param, " NewLuaGoldExchangeAdSmallCell is ~~~~~~~ refresh ~~~")
    local itemData = param.itemData
    self.itemData = itemData

    self.m_nameTxt:setSystemFontSize(30)
    self.m_nameTxt:setDimensions(0, 0)
    if itemData.id == - 1 then
        -- 走默认界面
        self.m_iconNode:setVisible(false)
        self.m_nameTxt:setString(getLang(itemData.name))
        self.m_timeLabel:setString("")
        self.m_getGoldNumText:setString("")

    else
        self.m_iconNode:setVisible(true)
        self.m_nameTxt:setString(getLang(itemData.name))
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self:updateLibaoTime()
        dump(" itemData.m_stamp is: "..tostring(itemData.m_stamp))
        local tbl = string.split(itemData.m_stamp, "|")
        self.m_descLabel:setVisible(false)
        self.m_getGoldNumText:setString("Gold+"..itemData.gold_doller)
        local frame = nil
        if tbl[1] and tbl[1] ~= "" and tbl[1] ~= "0" then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(tbl[1]..".png")
            if not frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(tbl[1]..".jpg")
            end
        elseif tbl[2] then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(tbl[2]..".png")
            if not frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(tbl[2]..".jpg")
            end
        else
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_gold.png")
            self.m_descLabel:setVisible(true)
            if itemData.only_once == "1" then
                self.m_descLabel:setString(getLang("101237"))
            else
                self.m_descLabel:setString("")
            end
        end

        if frame then
            self.m_iconSpr:setVisible(true)
            self.m_iconSpr:setSpriteFrame(frame)
        else
            self.m_iconSpr:setVisible(false)
        end
    end

    local nameSize = self.m_nameTxt:getContentSize()
    if nameSize.width > 270 then
        self.m_nameTxt:setDimensions(270, 0)
        local scale = nameSize.width / 270
        if scale > 1.5 then
            scale = 1.5
        end
        self.m_nameTxt:setSystemFontSize(30/scale)
    end

    -- if param.index%2 == 0 then
    --     self.m_subBg1:setVisible(true)
    --     self.m_subBg2:setVisible(false)
    -- else
    --     self.m_subBg1:setVisible(false)
    --     self.m_subBg2:setVisible(true)
    -- end
end

-- 更新礼包显示时间
function NewLuaGoldExchangeAdSmallCell:updateLibaoTime()
    local curTime = getWorldTime()
    local lastTime = ""
    if self.itemData.time > 0 then
        local gapTime = self.itemData["end"] - curTime
        local count = math.floor(gapTime/(self.itemData.time*3600))
        lastTime = self.itemData["end"] - self.itemData.time*3600*count - curTime
    else
        lastTime = self.itemData["end"] - curTime
    end
    if lastTime < 0 then
        lastTime = 0
    end
    self.m_timeLabel:setString(format_time(lastTime))
    if lastTime <= 0 then
        -- PopupViewController:call("getInstance"):call("removeAllPopupView")
    end

end

function NewLuaGoldExchangeAdSmallCell:update()
    if self.itemData.id ~= - 1 then
        self:updateLibaoTime()
    end
end

function NewLuaGoldExchangeAdSmallCell:onClickCostBtn()
    if self.itemData.id ~= - 1 then
        local path = "game.LiBao.LuaGoldExchangeMoreListView"
        package.loaded[path] = nil
        local moreView = require(path):create(self.itemData, true)
        PopupViewController:addPopupView(moreView)
    end
end

function NewLuaGoldExchangeAdSmallCell:onTouchBegan( x, y )   
    self.m_touchPoint = ccp(x,y)
    if isTouchInside(self.ui.m_touchNode, x, y) then
        return true
    end
end

function NewLuaGoldExchangeAdSmallCell:onTouchEnded( x, y )
    if math.abs(self.m_touchPoint.y - y) < 30 and isTouchInside(self.touchLayer, x, y)  then
        self:onClickCostBtn()
    end
end

-------------------------------------------- NewLuaGoldExchangeAdSmallCell Ended --------------------------------------------

-- 本类只适用于lua,isDefOnly:只显示默认图
function LuaGoldExchangeAdView:ctor(show_type, isSmallType, isDefOnly, isNew, param)
    if not show_type then
        show_type = "0"
    end
    show_type = tostring(show_type)
    local viewSize
    self.ccbType = atoi(param and param.ccbType)
    if isSmallType then
        viewSize = AdSmallCellSize
    else
        isSmallType = false
        if self.ccbType == 1 then
            viewSize = AdCellSize2
        else
            viewSize = AdCellSize
        end
    end
    self:setContentSize(viewSize)
    self.isSmallType = isSmallType
    self.isDefOnly = isDefOnly
    self.isNew = isNew
    self.getMethodItemId = param and param.getMethodItemId
    self.m_tagBtnOriPos = cc.p(568,110)
    self.m_needAdaptForItemGet = true
    self.m_curMovingTag = 201
    self.m_unsetTag = 202
    self.m_tableViewTag = 201982

    addTestLayerColor(self)

    -- tableView的node
    local listNode = cc.Node:create()
    self:addChild(listNode)
    self.m_listNode = listNode
    listNode:setPosition(cc.p(0, 0))

    local pageNode = cc.Node:create()
    self:addChild(pageNode)
    self.m_pageNode = pageNode

    local turnNode = cc.Node:create()
    self:addChild(turnNode)
    self.m_turnNode = turnNode

    if isSmallType then
        if isNew then 
            pageNode:setPosition(cc.p(viewSize.width*0.5, 15))
        else
            pageNode:setPosition(cc.p(viewSize.width*0.5, 10))
        end
        callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
        callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
        callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 8, true)
        callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
        callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
    else
        pageNode:setPosition(cc.p(viewSize.width*0.5, 20))
        callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
        self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
        loadLuaResource(self.rootPath .. "/resources/LiBaoCommonView.plist")
        local frameStr = "dyRes_change_btn.png"
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(frameStr)
        if not frame then
            frameStr = "c513_change_btn.png"
        end

        local function addTurnBtn(side)
            local turnBtn = cc.ControlButton:create()
            turnBtn:setPreferredSize(cc.size(62, 62))
            turnBtn:setEnabled(true)
            local tmpNode = cc.Node:create()
            self.m_turnNode:addChild(tmpNode)
            tmpNode:addChild(turnBtn)
            if side == 0 then
                -- 左边箭头
                tmpNode:setPosition(cc.p(50, viewSize.height * 0.5))
                self.turnLeftBtn = turnBtn
            else
                -- 右边箭头
                tmpNode:setPosition(cc.p(viewSize.width - 50, viewSize.height * 0.5))
                tmpNode:setScaleX(-1)
                self.turnRightBtn = turnBtn
            end
            CCCommonUtilsForLua:call("setButtonSprite", turnBtn, frameStr)
            turnBtn:addHandleOfControlEvent(function(eventName,sender)
                self:touchMoveCell(side)
            end, CCControlEventTouchUpInside)
        end
        addTurnBtn(0)
        addTurnBtn(1)

        -- 首冲提示按钮
        self.m_beFirst = LiBaoController.getInstance().firstPaySign
        if self.m_beFirst and CCCommonUtilsForLua:isFunOpenByKey("daily_pay_first") then
            local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
            self.firstPayView = view
            self:addChild(view)
            view:setPosition(cc.p(60, viewSize.height - 100))
        end
    end

    local function onNodeEvent(event)
        if event == "enter" then
              self:onEnter()
        elseif event == "exit" then
              self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)

    self:ignoreAnchorPointForPosition(false)
    self:setAnchorPoint(cc.p(0.5, 0))

    self.show_type = show_type
    self:setLibaoData(show_type)

    require("game.LiBao.ModifyLibaoMgrV1").getInstance():tryListenPayBack()
end

function LuaGoldExchangeAdView:postChangeMoreItemsMsg( index, show_type )
    if self.ccbType == 1 then
        return
    end
    local param={["index"]=index, ["show_type"]=show_type}
    local array = luaTableToDict(param)
    CCSafeNotificationCenter:postNotification("update_li_bao_more_items_in_get_method_view",array)
end

function LuaGoldExchangeAdView:setToDefault( bDefault )
    local bVisible = not bDefault
    if self.firstPayView then 
        self.firstPayView:setVisible(bVisible)
    end
    if self.turnLeftBtn then 
        self.turnLeftBtn:setVisible(bVisible)
    end
    if self.turnRightBtn then 
        self.m_turnRightBtnVisible = bDefault
        self.turnRightBtn:setVisible(bVisible)
    end
end

function LuaGoldExchangeAdView:prepareLibao( show_type )
    show_type = show_type or self.show_type
    local tbl_show_type = string.split(self.show_type, "|")
    local inst_arr = {ModifyLibaoMgrInst}

    local tbl_num = nil
    for i,mgrIns in ipairs(inst_arr) do
        local tbl = {}
        local sg_arr = {}
        for _, v in pairs(tbl_show_type or {}) do
            local tbl_item,sg = mgrIns:getCurLiBaoMapInLua(v)
            -- LiBaoController.getInstance():getCurLiBaoMapInLua(v)
            -- utils.dump(tbl_item,"tbl_item is,,," .. show_type)
            for _, v2 in pairs(tbl_item or {}) do
                tbl[#tbl + 1] = v2
            end

            if not table.isNilOrEmpty( sg ) then
                table.append( sg_arr, sg )
            end
        end
        if self.isDefOnly then  tbl = {}  end --忽略数据

        -- 设置礼包下方node
        local num = #tbl
        if num == 0 then
            num = 1
            tbl = {{id = -1, name = "101242", show_type = "0"}}
            if i == 2 then
                CCSafeNotificationCenter:postNotification("ItemGetMethodView_closeself")
                self:setToDefault(true)
            end
        end

        -- if i == 1 then
            self.showData = tbl
            tbl_num = num
        -- else
            local tr = {}
            for i,v in ipairs(tbl) do
                local cur,max = ModifyLibaoMgrInst:getLiBaoBuyTimes(v),
                    LiBaoController.getInstance():getLiBaoMaxCount(v)

                if cur < max or max < 0 then
                    table.insert(tr,v)
                end
            end
            -- self.m_oriShowData = tbl
            self.m_oriShowData = tr
        -- end
        if not table.isNilOrEmpty( sg_arr ) then
            self.m_sameGroupArr = sg_arr
        end
    end
    return tbl_num
end

function LuaGoldExchangeAdView:setLibaoData(show_type)
    self:setToDefault(false)
    show_type = show_type or self.show_type

    local preve_page = self.curMoveIndex
    local old_oriShowDataNum = (not table.isNilOrEmpty(self.m_oriShowData)) and #self.m_oriShowData
    local num = self:prepareLibao(show_type)
    local new_oriShowDataNum = (not table.isNilOrEmpty(self.m_oriShowData)) and #self.m_oriShowData
    
    local listViewSize = self:getContentSize()

    -- utils.dump(self.showData[1],"self.showData[1] is...")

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
    if self.curMoveIndex then
        local tn = self.m_pageNode:getChildByTag(self.curMoveIndex+1)
        spr:setPositionX(tn and tn:getPositionX() or 0)
    else
        spr:setPositionX(0)
    end

    if old_oriShowDataNum and old_oriShowDataNum ~= new_oriShowDataNum then
        self.m_listNode:removeChildByTag(self.m_tableViewTag)
        self.m_tableViewList = nil
    end

    if not self.m_tableViewList then

        local view = nil
        if self.isSmallType then
            if self.isNew then 
                view = NewLuaGoldExchangeAdSmallCell
            else
                view = LuaGoldExchangeAdSmallCell
            end
        else
            local viewPath = ModifyLibaoMgrInst:getLibaoViewPath()
            -- "game.LiBao.LibaoCommonView"
            view = Drequire(viewPath)
        end

        local function createFunc(index)
            dump("LuaGoldExchangeAdView createFunc index "..index)
            -- dump(self.showData[index+1],"create LibaoCommonView+++")
            local r = view.new():create({
                viewSize = listViewSize, 
                itemData = self.showData[index+1],
                index = index,
                buyTargetItemId = self.getMethodItemId,
                ccbType = self.ccbType
            },self,self.m_sameGroupArr)

            if ModifyLibaoMgrInst:isOpen() and r.adaptForItemGetMethodView then
                r:adaptForItemGetMethodView()
            end

            return r
        end

        local function refreshFunc(cell, index)
            dump("LuaGoldExchangeAdView refreshFunc index "..index)
            cell:refresh({
                itemData = self.showData[index+1],
                index = index,
                buyTargetItemId = self.getMethodItemId,
                })
            -- dump(self.showData[index+1],"bad news refresh, post update_li_bao_more_items_in_get_method_view+++"..(index+1))
            -- self:postChangeMoreItemsMsg(index+1, self.showData[index+1].show_type)
        end

        local function cellMoveEvent(cell, index)
            if self.isSmallType then

            else
                -- self.m_title:setString(getLang(self.showData[index+1].name))
                if self.show_type == "0" then
                end
                local newIndex = index+1
                -- dump(self.showData[newIndex],"bad news move, post update_li_bao_more_items_in_get_method_view+++"..newIndex)
                if (self.showData[newIndex].id) and (self.showData[newIndex].id ~= -1) and self.curMoveIndex ~= index then 
                    self:postChangeMoreItemsMsg(newIndex, self.showData[newIndex].show_type)
                end
            end
            self.m_pageflag:setPositionX(self.m_pageNode:getChildByTag(index+1):getPositionX())
            -- 此处位移为index本身，不再+1
            self.curMoveIndex = index
            self:postChangeMoreItemsMsg(index+1, self.showData[index+1].show_type)
            self.touchMoveBtnIndex = nil
            self:setCurrentMoving()
        end

        local function cellTouchedEvent(cell, index)
            local id = self.showData[index+1].id
            if id ~= -1 then

                local path = "game.LiBao.LuaGoldExchangeMoreListView"
                package.loaded[path] = nil
                local moreView = require(path):create(self.showData[index+1])
                PopupViewController:addPopupView(moreView)
            end
        end

        self.m_tableViewList = require("game.utility.TableViewCircle").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionHorizontal,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellMoveEvent = cellMoveEvent,
            cellTouchedEvent = cellTouchedEvent,
            cellNum     = #self.showData,
            cellSize    = self:getContentSize(),
        })

        self.m_listNode:addChild(self.m_tableViewList)
        self.m_tableViewList:setTag(self.m_tableViewTag)
        self.m_tableViewList:setPositionY(self.m_listNode:getPositionY())
        self.listViewSize = listViewSize
    else
        self.m_tableViewList:resetListByNumChange(#self.showData)
    end

    self:resetPageAfterPay(old_oriShowDataNum,new_oriShowDataNum,preve_page)

    local moreThanOne = #(self.showData or {}) > 1
    if self.turnLeftBtn then
        self.turnLeftBtn:setVisible(moreThanOne)
    end
    if self.turnRightBtn then
        self.m_turnRightBtnVisible = moreThanOne
        self.turnRightBtn:setVisible(moreThanOne)
    end
end

function LuaGoldExchangeAdView:unsetReadyToBuyFlag(  )
    local unsetReadyTag = self.m_unsetTag

    local act = utils.getDelayAction(1,function (  )
        -- cclog("do set m_readyToBuyFlag false")
        self.m_readyToBuyFlag = false
    end)

    act:setTag(unsetReadyTag)
    self:runAction(act)
end

function LuaGoldExchangeAdView:tryCleanUnsetReadyBuyFlagAct(  )
    if self:getActionByTag(self.m_unsetTag) then
        self:stopActionByTag(self.m_unsetTag)
    end
end

function LuaGoldExchangeAdView:resetPageAfterPay( oldNum,newNum,preve_page )
    if not oldNum or not newNum then
        return
    end

    if not self.m_readyToBuyFlag then
        return
    end

    self:unsetReadyToBuyFlag()

    if oldNum == newNum then
        local lastLibao = self.m_lastLibao
        self.m_lastLibao = nil

        if lastLibao and (not table.isNilOrEmpty(lastLibao[1])) and lastLibao[2] then
            self:refreshLibao(lastLibao[1],lastLibao[2])
        else
            if preve_page then
                self:setLibaoLocation(preve_page)
            end
        end
    else
        self:tryCleanUnsetReadyBuyFlagAct()
        self.m_readyToBuyFlag = false
    end
end

function LuaGoldExchangeAdView:getTableViewList(  )
    return self.m_tableViewList
end

function LuaGoldExchangeAdView:refreshLibao( libaoData,pageIndex )
    if string.isNilOrEmpty(libaoData.priceGroup) then
        return
    end

    if not LiBaoController.getInstance():canBuyLibao(libaoData) then
        return
    end

    self.m_lastLibao = {libaoData,pageIndex}
    self.showData[pageIndex] = libaoData
    self.m_tableViewList:reloadData()
    self.m_tableViewList:moveNextCell(pageIndex - 1,true)
end

--pageIndex start form 1
function LuaGoldExchangeAdView:setLibaoLocation( pageIndex,tabIndex )
    if not pageIndex then
        return
    end

    if not self.showData or not self.m_sameGroupArr then
        return
    end

    local curPageData = self.showData[pageIndex]
    if not curPageData then
        return
    end

    local sameGroupData = ModifyLibaoMgrInst:getSameGroupData(curPageData,self.m_sameGroupArr)
    if table.isNilOrEmpty(sameGroupData) then
        self.m_tableViewList:moveNextCell(pageIndex - 1,true)
        return
    end

    local libaoData = sameGroupData[tabIndex]
    if not libaoData then
        return
    end

    self:refreshLibao(libaoData,pageIndex)
end

function LuaGoldExchangeAdView:refreshView(ref)
    self:setLibaoData(self.show_type)
    self:recoverScroll()
end

function LuaGoldExchangeAdView:refreshView_v1( ref )
    self:refreshView()
    local lastBuyLibao = ModifyLibaoMgrInst:recLastBuyLiabo()
    local lastPageIndex = ModifyLibaoMgrInst:recPayPageIndex()
    if lastBuyLibao and lastPageIndex then
        local cur,max = ModifyLibaoMgrInst:getLiBaoBuyTimes(lastBuyLibao),
                    LiBaoController.getInstance():getLiBaoMaxCount(lastBuyLibao)
        if cur < max or max < 0 then
            self:refreshLibao(lastBuyLibao,lastPageIndex)
            ModifyLibaoMgrInst:resetPriceGroupIdx()
            ModifyLibaoMgrInst:resetPayPageIndex()
            local tbView = self.m_tableViewList

            local cell = tbView:cellAtIndex(lastPageIndex - 1)
            if cell and tolua.type(cell,"cc.Node") then
                local idx = ModifyLibaoMgrInst:tellLibaoInGroupIndex(lastBuyLibao)
                if idx then
                    cell:setCurShow(idx)
                end
            end
        end
    end
end

function LuaGoldExchangeAdView:getNewGroupdata(ref)
    local showKey = ref:getCString()
    if string.find(self.show_type, showKey) then
        self:refreshView()
    end
end

function LuaGoldExchangeAdView:onPlayEnterFrame()
    local function delayFunc()
        dump(" enter delayFunc ~~~~~~~~~" )
        if self.m_tableViewList and not self.m_inMoving then
            self.m_tableViewList:moveNextCell(self.curMoveIndex + 1)
        end
        self:onPlayEnterFrame()
    end
    if #self.showData > 1 then
        self:stopAllActions()
        runTimeDelayFunc(self, delayFunc, 10)
    end
end

function LuaGoldExchangeAdView:setCurrentMoving( dt )
    if self:getActionByTag(self.m_curMovingTag) then
        self:stopActionByTag(self.m_curMovingTag)
    end

    self.m_inMoving = true
    local tAct = utils.getDelayAction(dt or 2,function (  )
        self.m_inMoving = false
    end)
    tAct:setTag(self.m_curMovingTag)
    self:runAction(tAct)
end

function LuaGoldExchangeAdView:recoverScroll()
    self:stopScroll()
    self:onPlayEnterFrame()
end

function LuaGoldExchangeAdView:stopScroll()
    self:stopAllActions()
end

function LuaGoldExchangeAdView:errorPayment()
    
end

function LuaGoldExchangeAdView:onEnter()
    dump("LuaGoldExchangeAdView:onEnter() ~~~~~~~~~~~~~~~~~~~~ ")
    registerScriptObserver(self, self.refreshView, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshView, GOLDEXCHANGE_GROUP_LIST_CHANGE)
    registerScriptObserver(self, self.refreshView, GOLDEXCHANGE_LIST_CHANGE)
    registerScriptObserver(self, self.refreshView_v1, "GoldExchange.Change.end.v1")
    registerScriptObserver(self, self.showRightTurnBtn, "LibaoGroupBtn.setTabVisible")

    -- 支付都会关闭当前界面，无需监听这个
    
    -- registerScriptObserver(self, self.errorPayment, MSG_PAY_FAILED)
    registerScriptObserver(self, self.recoverScroll, GOLDEXCHANGE_ADVERTISING_SCROLL)
    registerScriptObserver(self, self.stopScroll, GOLDEXCHANGE_ADVERTISING_STOP_SCROLL)

    ModifyLibaoMgrInst:getReadyBuyEvent():add(self.readyBuy,self)
    self:onPlayEnterFrame()
end

function LuaGoldExchangeAdView:onExit()
    dump("LuaGoldExchangeAdView:onExit() ~~~~~~~~~~~~~~~~~~~~") 

    unregisterScriptObserver(self, GOLDEXCHANGE_LIST_CHANGE)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, GOLDEXCHANGE_GROUP_LIST_CHANGE)
    unregisterScriptObserver(self, GOLDEXCHANGE_ADVERTISING_SCROLL)
    unregisterScriptObserver(self, GOLDEXCHANGE_ADVERTISING_STOP_SCROLL)
    unregisterScriptObserver(self, "GoldExchange.Change.end.v1")
    unregisterScriptObserver(self, "LibaoGroupBtn.setTabVisible")
    ModifyLibaoMgrInst:getReadyBuyEvent():remove(self.readyBuy,self)
    self:stopScroll()
end

function LuaGoldExchangeAdView:showRightTurnBtn(param)
    local tbl = dictToLuaTable(param)
    self.turnRightBtn:setVisible(not tbl.isVisi and self.m_turnRightBtnVisible)
end

function LuaGoldExchangeAdView:readyBuy( exchangeId )
    self.m_readyToBuyFlag = true
    self:setCurrentMoving(10)
end

function LuaGoldExchangeAdView:onTouchBegan(x, y)
end

function LuaGoldExchangeAdView:onTouchMoved(x, y)
end

function LuaGoldExchangeAdView:onTouchEnded(x, y)
end

function LuaGoldExchangeAdView:touchMoveCell(side)
    -- body
    if self.touchMoveBtnIndex == nil then
        if self.m_tableViewList then
            self:onPlayEnterFrame()
            self.m_tableViewList:moveNextCell(self.curMoveIndex - 1 + side * 2)
            self.turnRightBtn:setVisible(self.m_turnRightBtnVisible)
        end
    end
end

function LuaGoldExchangeAdView:getShowType(index)
    index = tonumber(index) or 1
    local show_type = nil
    if self.showData and #self.showData >= index then
        show_type = self.showData[index].show_type
    end
    return show_type
end

function LuaGoldExchangeAdView:getShowData()
    return self.showData
end

function LuaGoldExchangeAdView:onCleanup()
    LiBaoController.getInstance():destoryFactory()
end

return LuaGoldExchangeAdView