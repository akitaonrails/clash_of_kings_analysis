local VipStoreView = class("VipStoreView",
    function()
        return PopupBaseView:create()
    end
)
VipStoreView.__index = VipStoreView
MSG_VIP_STORE_CHANGE = "msg.vip.store.change"
local VipStoreController = Drequire("game.Vip.VipStoreController")

function VipStoreView:create(tabIdx)
	local view = VipStoreView.new()
	if view:initView(tabIdx) == false then
		return nil
	end
  	return view
end

function VipStoreView:initView(tabIdx)
    if self:init(true, 1) == false then
		dump("VipStoreView init error")
    	return false
	end
    
	self:setHDPanelFlag(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 514, true)
    CCLoadSprite:call("loadDynamicResourceByName", "science")

	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/Lua_VipStoreView.ccbi"
  	local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
	if ccbNode == nil then
		dump("VipStoreView loadccb error")
		return false
	end
	self.ccbNode = ccbNode
	local realSize = getWinSize()
	self:setContentSize(realSize)
  	self:addChild(ccbNode)
    local extH = 0
    self.m_wall_bgNode:removeAllChildren()
	if self.m_bIsPad then
  		ccbNode:setScale(2.4)
        addWrapSprite(self.m_wall_bgNode, "NEW_dikuang.png", 852)
  	else
  		extH = self:call("getExtendHeight")
        -- addWrapSprite(self.m_wall_bgNode, "NEW_dikuang.png", realSize.height)
        addWrapSprite(self.m_wall_bgNode, "svip_beijingzhong.png", realSize.height)
        ccbNode:setPositionY(extH)
    end

    local show_type = 50
    local showAd = false
    extH = extH + 115
    local itemList = LiBaoController.getInstance():getExchangeListByShowType(show_type)
    if #itemList > 0 then
        local advNode = require("game.LiBao.LuaGoldExchangeAdView").new(show_type, true)
        if (advNode) then
            self.m_adBaseNode:addChild(advNode, 1)
            advNode:setPositionX(320)
            extH = extH - 115
            showAd = true
        end
    end

    if showAd then
        self.m_adBaseNode:setVisible(true)
    else
        self.m_adBaseNode:setVisible(false)
        self.m_contentNode:setPositionY(self.m_contentNode:getPositionY() + 115)
    end

	local size = self.m_listNode:getContentSize()
	self.m_listNode:setContentSize(cc.size(size.width, size.height + extH))
    self.m_downBgSpr:setContentSize(cc.size(size.width, size.height+extH))
    self.m_descBaseNode:setPositionY(self.m_descBaseNode:getPositionY()- extH)
    -- addTestLayerColor(self.m_listNode)
  	-- self:registerTouchFuncs()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:registerScriptTouchHandler(onTouch)

  	registerNodeEventHandler(self)

    -- 按钮命名
    CCCommonUtilsForLua:setButtonTitle(self.m_leftBtn, getLang("9400875"))
    CCCommonUtilsForLua:setButtonTitle(self.m_rightBtn, getLang("9400877"))

    self.curTabIndex = tabIdx
    self:updateVipStoreState()
    self:initData()

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.m_descBaseNode:addChild(descNode)
    self.descNode = descNode
    descNode:setVisible(false)

    local guideId = "3900100"
    if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("svipShop_level") > 0 then
        guideId = "3900200"
    end

    return true
end

function VipStoreView:getGuideNode(key)
    if key == "LUA_SVIPStore_points" then
        return self.m_helpbtn
    elseif key == "LUA_SVIPStore_prerogative" then
        return self.m_baseTequanNode
    elseif key == "LUA_SVIPStore_buildingValue" then
        return self.m_barSpr
    end
end

function VipStoreView:onEnter()
	-- body
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    -- self:setViewByType()

    self.m_titleTxt:setString(getLang("9400865"));    -- 9400865=SVIP商店
    
    registerScriptObserver(self, self.updateVipStoreState, MSG_VIP_STORE_CHANGE)
    registerScriptObserver(self, self.initData, MSG_TOOL_HOT_GET_RETURN)
    registerScriptObserver(self, function()
        self:tabChanged(1)
    end, "svip_store_upgrade_finish")

    self:updateVipStoreState()
    self:tabChanged(2) -- 2019-10-15 hyp 默认切换到商品栏
    UIComponent:call("showPopupView", 1)

    -- SVIP 商店未开启时，检查是否达到激活条件，达到则返回上一个界面
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local svipShop_level = playerInfo:getProperty("svipShop_level")
    if svipShop_level <= 0 then
        local SVIPLevel = playerInfo:getProperty("SVIPLevel")
        if SVIPLevel >= 10 then
            -- 9400867=开启SVIP商店后可以获得额外的BUFF和道具，当您达到SVIP10之后可以激活SVIP商店！
            -- LuaController:flyHint("", "", getLang("9400867"))
            UIComponent:call("onPopupReturnClick")
        end
    end
end

function VipStoreView:onExit()
	-- body
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, MSG_VIP_STORE_CHANGE)
    unregisterScriptObserver(self, MSG_TOOL_HOT_GET_RETURN)
    unregisterScriptObserver(self, "svip_store_upgrade_finish")
end

function VipStoreView:update()
	self:onTimer()
end

function VipStoreView:onTouchBegan(x, y)
    self.touchType = nil
    if touchInside(self.m_listNode, x, y) 
        -- or touchInside(self.m_btnsNode, x, y)
        then
        return false
    elseif touchInside(self.m_baseTequanNode, x, y) then
        self.touchType = 100
        return true
    else
        return true
    end
end

function VipStoreView:onTouchMoved(x, y)
    -- dump(" VipStoreView:onTouchMoved ~~~~~~~~~~~~")
end

function VipStoreView:onTouchEnded(x, y)
    if self.touchType == 100 then
        if touchInside(self.m_baseTequanNode, x, y) then
            local view = Drequire("game.Vip.VipStoreBuffView"):create()
            PopupViewController:addPopupInView(view)
        end
    end
end

function VipStoreView:initData()
    -- self:updateVipStoreState()
    -- 数据初始化
    self:initItemDataList()
    self.listViewSize = self.m_listNode:getContentSize()
    self:tabChanged(self.curTabIndex or 1)
end

local function addMyTblByIndex(tbl, data)
    local tmp = tbl or {}
    tmp[#tmp + 1] = data
    return tmp
end

function VipStoreView:initItemDataList()
    local tbl = ToolController:getSellItemsByScaleType("13")
    local buffList = {}
    local itemList = {}
    -- buffList = {}
    for key, sellItem in pairs(tbl) do
        if sellItem.m_type2 == 0 then
            if sellItem.m_svip_shop_level ~= "" then
                -- itemList[#itemList + 1] = sellItem
                -- level格式为 “1”， 则为1以上的。“1|3”则为 1-3级
                local tmp = string.split(sellItem.m_svip_shop_level, "|")
                local key1 = tonumber(tmp[1])
                local key2 = tonumber(tmp[2])
                local curLevel = self.svipShop_level
                if key2 then
                    if curLevel <= key2 or curLevel >= key1 then
                        -- 在显示区间内
                        itemList[curLevel] = addMyTblByIndex(itemList[curLevel], sellItem)
                    elseif curLevel < key1 then
                        -- 物品显示最小等级超过商店
                        itemList[key1] = addMyTblByIndex(itemList[key1], sellItem)
                    end
                else
                    if curLevel >= key1 then
                        -- 不再显示区间内
                        itemList[curLevel] = addMyTblByIndex(itemList[curLevel], sellItem)
                    else
                        -- 物品显示最小等级超过商店
                        itemList[key1] = addMyTblByIndex(itemList[key1], sellItem)
                    end
                end
            end
        else
            -- buffList[#buffList + 1] = sellItem
            -- 等级划分, 组成的结构体是按照等级来划分的，所以buff必须是1-N级都有的
            local level = tonumber(sellItem.m_svip_shop_level)
            if level then
                if sellItem.onsale == 0 and sellItem.m_totalBuy == 0 then
                else
                    buffList[level] = addMyTblByIndex(buffList[level], sellItem)
                end
            end
        end
    end

    local function sortList(dataList, data)
        local stateList = {}
        for level, item in pairs(data) do
            dataList[#dataList + 1] = {curLevel = level, openState = true, sellItems = item}
            stateList[#stateList + 1] = true
        end

        table.sort( dataList, function (a, b)
            return a.curLevel < b.curLevel
        end)
        return stateList
    end

    self.buffDataList = {}
    self.itemDataList = {}
    -- 最终数据格式为： {
    --     {
    --         curLevel = 1,
    --         sellItems = {
    --             {sellItem},{sellItem},{sellItem},
    --         },
    --     },
    --     {
    --         curLevel = 2,
    --         sellItems = {
    --             {sellItem},{sellItem},{sellItem},
    --         },
    --     },
    -- }
    self.buffOpenStateList = sortList(self.buffDataList, buffList)
    self.itemOpenStateList = sortList(self.itemDataList, itemList)
    -- dump(self.buffDataList, "self.buffDataList is: ", 10)
    -- dump(self.itemDataList, "self.itemDataList is: ", 10)
end
-- Lua_VipStoreItemCell
-- Lua_VipStoreBuffCell
-- Lua_VipStoreIineCell
-- local 
local baseCellBodyHeight = 53
local baseCellDataHeight = 110
local baseCellDataHeight2 = 110
function VipStoreView:getCellHeight(viewType, index, beOpen)
    local openState
    local dataList
    local nums
    local height
    if viewType == 1 then
        dataList = self.itemDataList[index].sellItems
        openState = self.itemDataList[index].openState
        height = baseCellDataHeight2
        nums = #dataList
        -- 俩个一排
        -- nums = math.floor(#dataList/2 + 0.6)
    else
        dataList = self.buffDataList[index].sellItems
        openState = self.buffDataList[index].openState
        nums = #dataList
        height = baseCellDataHeight
    end
    if openState or beOpen then
        return baseCellBodyHeight + nums * height
    else
        return baseCellBodyHeight
    end
end

function VipStoreView:reloadDataOffset(tableView, openState, offsetH)
    -- self:reloadDataOffset(self.m_itemTableView, openState, height)
    local offset = tableView:getContentOffset()
    tableView:reloadData()
    local maxOffset = tableView:maxContainerOffset()
    local minOffset = tableView:minContainerOffset()
    if openState then
        offset.y = offset.y - offsetH
    else
        offset.y = offset.y + offsetH
    end
    if offset.y > maxOffset.y then
        offset.y = maxOffset.y
    end
    if offset.y < minOffset.y then
        offset.y = minOffset.y
    end
    tableView:setContentOffset(offset)
end

function VipStoreView:ontouchItemFunc(beShow, name, desc, pos)
    if beShow then
        self.descNode:setVisible(true)
        self.descNode:call("setItemNameAndContent", name, desc)
        local contentSize = self.descNode:getContentSize()
        self.descNode:setPosition(cc.p(0, pos.y + contentSize.height * 0.5 + 10))
    else
        self.descNode:setVisible(false)
    end
end

function VipStoreView:initItemTableView()
    if self.m_itemTableView then
        self.m_itemTableView:reloadData()
    else
        local cellView = Drequire("game.Vip.VipStoreItemCell")
        local function createFunc(index)
            local item = cellView.new()
            return item:create({
                itemData = self.itemDataList[index + 1],
                index = index + 1,
                itemType = 1,
                touchCellFunc = function(beShow, name, desc, pos)
                    local newPos = nil
                    if beShow then
                        newPos = self.m_itemTableView:convertToNodeSpace(pos)
                    end
                    self:ontouchItemFunc(beShow, name, desc, newPos)
                end,
                touchOpen = function (cellIndex)
                    local height = self:getCellHeight(1, cellIndex, true) - baseCellBodyHeight
                    local openState = self.itemDataList[cellIndex].openState
                    self:reloadDataOffset(self.m_itemTableView, openState, height)
                    -- self.m_itemTableView:reloadData()
                end,
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.itemDataList[index + 1],
                index = index + 1,
                })
        end

        local function _numFunc()
            return #self.itemDataList
        end

        local function _cellSizeFunc(view, index)
            return cc.size(self.listViewSize.width, self:getCellHeight(1, index+1))
        end

        self.m_itemTableView = require("game.utility.TableViewExt").new({
            size        = self.listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSizeFunc = _cellSizeFunc,
            cellSize    = cc.size(640, baseCellBodyHeight),
        })

        self.m_listNode:addChild(self.m_itemTableView)
    end
end

function VipStoreView:initBuffTableView()
    if self.m_buffTableView then
        self.m_buffTableView:reloadData()
    else
        local cellView = Drequire("game.Vip.VipStoreItemCell")
        local function createFunc(index)
            local item = cellView.new()
            return item:create({
                itemData = self.buffDataList[index + 1],
                index = index + 1,
                itemType = 2,
                touchCellFunc = function(beShow, name, desc, pos)
                    local newPos = nil
                    if beShow then
                        newPos = self.m_buffTableView:convertToNodeSpace(pos)
                    end
                    self:ontouchItemFunc(beShow, name, desc, newPos)
                end,
                touchOpen = function (cellIndex)
                    local height = self:getCellHeight(2, cellIndex, true) - baseCellBodyHeight
                    local openState = self.buffDataList[cellIndex].openState
                    self:reloadDataOffset(self.m_buffTableView, openState, height)
                end,
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.buffDataList[index + 1],
                index = index + 1,
                })
        end

        local function _numFunc()
            return #self.buffDataList
        end
        local function _cellSizeFunc(view, index)
            return cc.size(self.listViewSize.width, self:getCellHeight(2, index+1))
        end
        self.m_buffTableView = require("game.utility.TableViewExt").new({
            size        = self.listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSizeFunc = _cellSizeFunc,
            cellSize    = cc.size(640, baseCellBodyHeight),
        })
        self.m_listNode:addChild(self.m_buffTableView)

        local curLevel = self.svipShop_level
        local offset = 0
        for i = 1, curLevel - 1 do
            offset = offset + self:getCellHeight(2, i)
        end
        local curPos = self.m_buffTableView:getContentOffset()
        self.m_buffTableView:setContentOffset(cc.p(curPos.x, curPos.y + offset))
        self.m_buffTableView:checkOffsetRange()
    end
end

function VipStoreView:tabChanged(index)
    self.curTabIndex = index
    self.m_listNode:setVisible(true)
    if index == 1 then
        if not self.m_buffTableView then
            self:initBuffTableView()
        end
        self.m_buffTableView:setVisible(true)
        if self.m_itemTableView then
            self.m_itemTableView:setVisible(false)
        end
        self.m_leftBtn:setEnabled(false)
        self.m_rightBtn:setEnabled(true)
    else
        if not self.m_itemTableView then
            self:initItemTableView()
        end
        self.m_itemTableView:setVisible(true)
        if self.m_buffTableView then
            self.m_buffTableView:setVisible(false)
        end
        self.m_leftBtn:setEnabled(true)
        self.m_rightBtn:setEnabled(false)
    end
    self:onTimer()
end

function VipStoreView:onClickLeftBtn()
    self:tabChanged(1)
end

function VipStoreView:onClickRightBtn()
    self:tabChanged(2)
end

function VipStoreView:updateVipStoreState(ref)
    local stateChange = false
    if ref then
        stateChange = ref:getValue()
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.SVIPLevel = playerInfo:getProperty("SVIPLevel")

    -- 需先取经验，依赖经验计算下等级，然后再获取等级
    self.svipShop_exp, self.nextLevelExp = VipStoreController.getSvipStoreExp()
    self.svipShop_level = playerInfo:getProperty("svipShop_level")

    local SVIPPoint = playerInfo:getProperty("SVIPPoint")
    local maxSPoint = VipUtil:call("getMaxSpoint")
    self.SVIPPoint = SVIPPoint - maxSPoint

    self.m_svipPointTxt:setString(CC_CMDITOA(self.SVIPPoint))
    -- 初始化商店
    self.m_nameTxt:setString(getLang("9400873"))
    local posx = self.m_nameTxt:getPositionX() + self.m_nameTxt:getContentSize().width + 5
    -- 等级
    self.m_levelTxt:setString("LV."..self.svipShop_level)
    self.m_levelTxt:setPositionX(posx)
    posx = posx + self.m_levelTxt:getContentSize().width + 45
    -- 特权
    self.m_baseTequanNode:setPositionX(posx)
    self.m_tequanTxt:setString(getLang("9400875"))  -- 特权
    local tequanSize = self.m_tequanTxt:getContentSize()
    if tequanSize.width > 50 then
        self.m_tequanSign2:setScaleX((tequanSize.width - 50)/17)
        self.m_tequanSign3:setPositionX(tequanSize.width - 50 + 11)
    else
        tequanSize.width = 50
    end
    self.m_baseTequanNode:setContentSize(cc.size(tequanSize.width+22, 60))
    local middleX = (tequanSize.width+22)*0.5

    self.m_tequanTxt:setPositionX(middleX)
    self.m_tequanSign4:setPositionX(middleX)
    self.m_tequanSign5:setPositionX(middleX)

    -- 建筑经验
    self.m_upDesTxt:setString(getLang("9400874")..tostring(self.svipShop_exp).."/"..self.nextLevelExp)
    self.m_barSpr:setScaleX(math.min(self.svipShop_exp/self.nextLevelExp, 1))
    
    if stateChange then
        self:initData()
        self:initBuffTableView()
        self:initItemTableView()
        return
    end
end

function VipStoreView:onTimer()
    if self.curTabIndex ~= 1 then
        local curTime = GlobalData:call("getTimeStamp")
        local tomorrowTime = GlobalDataCtr.getTomorrowTime()
        if not self.tomorrowTime then
            self.tomorrowTime = tomorrowTime
        else
            if self.tomorrowTime < tomorrowTime then
                -- 隔天，重新整理数据
                self.tomorrowTime = tomorrowTime
                ToolController:resetSellTimesByDayChange()
                self:initData()
                return
            end
        end
        local time = format_time(tomorrowTime - curTime)
        self.m_timeTxt:setString(getLang("102164")..":"..time)
        self.m_timeSign:setVisible(true)
        local size = self.m_timeTxt:getContentSize()
        self.m_timeSign:setPositionX(300 - size.width*0.5)
    else
        self.m_timeSign:setVisible(false)
        self.m_timeTxt:setString(getLang("9400927"))
    end
end

function VipStoreView:onGetPointBtnClick()
    local dictP = CCDictionary:create()
    local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_VIP_PIC, dictP, "103002")
    PopupViewController:addPopupInView(view)
end

return VipStoreView

