local FestivalCarnival = class("FestivalCarnival",
    function()
        return PopupBaseView:create()
    end
)

FestivalCarnival.__index = FestivalCarnival

local GoldGroupBuyController = Drequire("game.activity.GoldGroupBuy.GoldGroupBuyController").new()

function FestivalCarnival:create(params)
    local view = FestivalCarnival.new()

    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.FestivalStore.FestivalCarnival_ui"
	GlobalDataCtr.LoadLayerByCokPayment(path,view,8,winSize,66,"m_rootNode")
     

  --  local ret = Drequire("game.activity.FestivalStore.FestivalCarnival_ui"):create(view, 8)

    if view:initView(params) then
        return view
    end
end

--设置需要进入的子页
function FestivalCarnival:setOpenParams(openParams)
    self.openParams = openParams
end

function FestivalCarnival:showDetailByOpenParams( )
    if not self.openParams then 
        return false
    end
    local openId = self.openParams.mainViewId
    if not openId then 
        self.openParams = nil 
        return false
    end
    local JumpPageController = Drequire("game.JumpPageController")
    if tonumber(openId) == JumpPageController.ActView57189_SubPage_HaoHuaShop then 
        self:toggleIdx(2)
        self.openParams = nil 
        return true
    end
    self.openParams = nil 
    return false
end

function FestivalCarnival:initView(params)

    self:registerTouchFuncs()
    self.m_convertIns = ConvertHappyFestivalContrllerInst
    self.m_convertIns:removeDotFromView()
    self.ShopMallController = self.m_convertIns:getShopController()
    self.m_boxIdDesc = {"freeItemId","payItemId"}
    -- self.actObj = params.actObj
    self.activityId = params.activityId
    self.ui.m_timeDes:setString(getLang('52052088'))
    self.m_openRank = self.m_convertIns:isRankOpen()

    self.m_switchBtns = self.m_openRank and {self.ui.m_defaultButton,self.ui.m_luxuryButton,self.ui.m_rankButton} or 
    {self.ui.m_defaultButton,self.ui.m_luxuryButton}

    local titles = {"9440072","9440073","9800015"}
    for k,v in ipairs(self.m_switchBtns) do
        CCCommonUtilsForLua:setButtonTitle(v, getLang(titles[k]))
    end

    self.m_contents = self.m_openRank and {self.ui.m_listTableView_Default,self.ui.m_listTableView_Luxury,self.ui.m_rankNode} or 
    {self.ui.m_listTableView_Default,self.ui.m_listTableView_Luxury}

    if not self.m_openRank then
        local p = {10,630}
        self.ui.m_rankBtnNode:setVisible(false)
        for i,v in ipairs(self.m_switchBtns) do
            v:setPreferredSize(cc.size(310,61))
            v:setPositionX(p[i])
        end
        self.ui.m_sep1:setPositionX(320)
    else
        self:addRankView()
    end


    self:refreshAddImage()

    utils.attachBackFrom(self,"57189")
   return true
end

function FestivalCarnival:onInfoResp( tbl )
    
end

function FestivalCarnival:onBuyResp( tbl )
    
end

function FestivalCarnival:initTableViewByOwner()
    local openMulCol = ConvertHappyFestivalContrllerInst:isOpenMultipleColumns()
    if openMulCol then
        self.ui.m_timeDes:setVisible(true)
        self.ui.m_timeSpr:setVisible(false)
        self:initTableViewMultiCol( )
    else
        self.ui.m_timeDes:setVisible(false)
        self.ui.m_timeSpr:setVisible(true)
        local TableViewSmoker = Drequire("Editor.TableViewSmoker")
        TableViewSmoker:createView(self.ui, "m_listTableView_Default", "game.activity.FestivalStore.FestivalCarnivalCell", 1, 10, "FestivalStoreCell")
        TableViewSmoker:createView(self.ui, "m_listTableView_Luxury", "game.activity.FestivalStore.FestivalCarnivalCell", 1, 10, "FestivalStoreCell")
    end
    self.m_openMulCol = openMulCol
end

function FestivalCarnival:initTableViewMultiCol( )
	local delegate1 = {}
    delegate1.gridAtIndex = function(tab, idx) return self:gridAtIndex1(tab, idx) end
    delegate1.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView1(tab) end
    delegate1.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell1(tab) end
    delegate1.gridSizeForTable = function(tab, idx) return self:gridSizeForTable1(tab, idx) end
    local delegate2 = {}
    delegate2.gridAtIndex = function(tab, idx) return self:gridAtIndex2(tab, idx) end
    delegate2.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView2(tab) end
    delegate2.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell2(tab) end
    delegate2.gridSizeForTable = function(tab, idx) return self:gridSizeForTable2(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.ui.m_listTableView_Default = Drequire("game.utility.TableViewMultiCol").new(size)
    self.ui.m_listTableView_Default:setDelegate(delegate1)
    self.ui.m_listTableView_Default:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_listTableView_Default:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.ui.m_listTableView_Default)
    self.ui.m_listTableView_Luxury = Drequire("game.utility.TableViewMultiCol").new(size)
    self.ui.m_listTableView_Luxury:setDelegate(delegate2)
    self.ui.m_listTableView_Luxury:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_listTableView_Luxury:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.ui.m_listTableView_Luxury)
end

function FestivalCarnival:gridAtIndex1(tab, idx)
    local luaIdx = idx + 1
    local shopItemList = self.m_convertIns.defaultShopData
    if luaIdx > #shopItemList then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.FestivalStore.FestivalCarnivalCell"):create() 
    end
    local params = shopItemList[luaIdx]
    cell:refreshCell(params, idx)
    return cell
end

function FestivalCarnival:numberOfCellsInTableView1()
    local shopItemList = self.m_convertIns.defaultShopData
    return shopItemList and math.ceil(#shopItemList / 2)
end

function FestivalCarnival:numberOfGridsInCell1()
    return 2
end

function FestivalCarnival:gridSizeForTable1()
    return 320, 218
end

function FestivalCarnival:gridAtIndex2(tab, idx)
    local luaIdx = idx + 1
    local shopItemList = self.m_convertIns.luxuryShopData
    if luaIdx > #shopItemList then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.FestivalStore.FestivalCarnivalCell"):create() 
    end
    local params = shopItemList[luaIdx]
    cell:refreshCell(params, idx)
    return cell
end

function FestivalCarnival:numberOfCellsInTableView2()
    local shopItemList = self.m_convertIns.luxuryShopData
    return shopItemList and math.ceil(#shopItemList / 2)
end

function FestivalCarnival:numberOfGridsInCell2()
    return 2
end

function FestivalCarnival:gridSizeForTable2()
    return 320, 218
end

function FestivalCarnival:onEnter()
    local act = ActivityController:call("getActObj", self.activityId)
    self:setTitleName(act and act:getProperty("name") or getLang("9440071"))
    UIComponent:call("getInstance"):call("showPopupView", 8)

    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()

    -- 获取数据
    registerScriptObserver(self, self.getDataBack, self.ShopMallController.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getBuyDataBack, self.ShopMallController.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.onConfirmBuy, "FestivalStore_BuyConfirm")

    self:TryGetData()
    if not self:showDetailByOpenParams() then
        -- self:showDetail(false)
        self:toggleIdx(1)
    end

    self.m_goldNewNode = UIComponent:call("getInstance"):getProperty("m_goldNewNode")
    self.m_goldNewNode:setVisible(false)
end

function FestivalCarnival:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    unregisterScriptObserver(self, self.ShopMallController.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.ShopMallController.m_buyShopItemNotifyKey)
    unregisterScriptObserver(self, "FestivalStore_BuyConfirm")
end

function FestivalCarnival:update(dt)
    local act = ActivityController:call("getActObj", self.activityId)
    if act then
        local endTime = tonumber(act:getProperty("endTime"))
        local offTime = endTime - getWorldTime()
        if self.m_openMulCol then
            endTime = atoi(self.m_convertIns.m_mallEndTime) / 1000
            offTime = endTime - getTimeStamp()
        end
        if offTime > 0 then
            self.ui.m_timeLabel:setString(format_time(offTime))
        else
            self.ui.m_timeLabel:setString(format_time(0))-- PopupViewController:call("removeLastPopupView")
        end
    end
end

function FestivalCarnival:onTouchBegan(x, y)
    return true
end

function FestivalCarnival:onTouchMoved(x, y)

end

function FestivalCarnival:onTouchEnded(x, y)
end

function FestivalCarnival:getDataBack(fromBuy)
    self.m_convertIns:onShopDataBack()
    self.ui.m_timeNode:setVisible(true)
    local defaultShopData = self.m_convertIns.defaultShopData
    local luxuryShopData = self.m_convertIns.luxuryShopData
    self.defaultItemID = self.m_convertIns.defaultItemID
    self.luxuryItemID = self.m_convertIns.luxuryItemID

    -- 设置列表显示内容
    if self.m_openMulCol then
        self.ui.m_listTableView_Default:reloadData()
        self.ui.m_listTableView_Luxury:reloadData()
    else
        self.ui:setTableViewDataSource("m_listTableView_Default", defaultShopData)
        self.ui:setTableViewDataSource("m_listTableView_Luxury", luxuryShopData)
    end
    self:UpdateConsumeItemIconAndCount()

    --
    if not fromBuy then
        self.m_lastBoxProgressData = nil
        for i=1,2 do
            self:refreshBoxProgress(self:getBoxProgressData(i,self.ShopMallController:getLastInfoRespData()),i)
        end
    end
end

function FestivalCarnival:getBoxProgressData( idx,infoData )
    idx = math.numInRange(idx,1,2)
    if self.m_lastBoxProgressData and self.m_lastBoxProgressData[idx] then
        return self.m_lastBoxProgressData[idx]
    end

    -- local infoData = self.ShopMallController:getLastInfoRespData()
    infoData = infoData or self.ShopMallController:getLastInfoRespData()
    if not infoData then
        return
    end
    local boxData = self:parseBoxData(infoData)
    -- local keys = table.keys(boxData)
    self.m_boxData = boxData
    local bd = boxData[infoData[self.m_boxIdDesc[idx]]]

    self.m_lastBoxProgressData = self.m_lastBoxProgressData or {}
    self.m_lastBoxProgressData[idx] = self:getProgressData(bd)
    return self.m_lastBoxProgressData[idx]
end

function FestivalCarnival:toggleBox( idx )
    local isShow = idx < 3
    local box_uis = self.m_boxUis
    if not box_uis then
        box_uis = {self.ui.m_boxNode,self.ui.m_costBg,self.ui.m_itemNumLabel}
        self.m_boxUis = box_uis
    end
    for _,v in ipairs(self.m_boxUis) do
        v:setVisible(isShow)
    end
    if isShow then
        self:refreshBoxProgress(self:getBoxProgressData(idx),idx)
    end
end

function FestivalCarnival:getProgressData(t_data)
    local nowProgress, maxProcess = tonumber(t_data.score),tonumber(t_data.boxScoreConfig[#t_data.boxScoreConfig][2])
    nowProgress = math.min(nowProgress,maxProcess)

    --[[
        这里的处理逻辑是: boxStr 1;3;5 表示 1,3,5宝箱已经领过
    ]]
    local boxStats = {}
    local boxStrArr = not string.isNilOrEmpty(t_data.boxStr) and string.split(t_data.boxStr,';')
    --[[
        先将1;3;5置为1,1表示已经领过
    ]]
    if boxStrArr then
        for _,v in ipairs(boxStrArr) do
            boxStats[tonumber(v)] = '1'
        end
    end
    --[[
        再将除了1;3;5的其它位置 置为0,0表示未领过
    ]]
    for i,_ in ipairs(t_data.boxScoreConfig) do
        boxStats[i] = boxStats[i] or '0'
    end

    local data = {}

    for k, v in ipairs(t_data.boxConfig) do
        local one = {
            -- fetchId = v.target_id,
            reward = v[2], 
            target = t_data.boxScoreConfig[k][2], --v.target_score, 
            curPro = nowProgress, 
            maxPro = maxProcess,
            state = boxStats[k],
        }
        
        table.insert(data, one)
    end
    
    local function sortfunc(a,b)
        return tonumber(a.target) < tonumber(b.target) 
    end
    if data and #(data) > 0 then
        table.sort(data, sortfunc)
        local len = #(data)
        for i = 1, len do --插入bottom数据
            -- data[i].getRewardFunc = function()
            --     EquipUpgradeCarnivalFetchRewardCmd.new(data[i].fetchId, function (result)
            --         createTableFlyReward(result.reward)
            --     end):send()
            -- end
            if i == 1 then
                data[1].bottom = "0"
            else
                data[i].bottom = data[i - 1].target
            end
        end
    end
    return data
end

function FestivalCarnival:parseBoxData( infoData )
    local box_cfg = self.m_box_cfg
    if not box_cfg then
        box_cfg = {{"boxConfig","|;"},{"boxScoreConfig","|;"},{"boxStr"},{"score"}}
        self.m_box_cfg = box_cfg
    end

    local res = {}
    for k,v in ipairs(box_cfg) do
        local k1 = v[1]
        local pattern = "%d+_" .. k1
        local split = v[2]

        for k3,v3 in pairs(infoData) do
            local tn = string.findNumWithPattern(k3,pattern)

            if tn then
                -- cclog("string.find(k3,pattern) %s %s",tn,k3)
                local s_tn = tostring(tn)
                if not res[s_tn] then
                    res[s_tn] = {}
                end

                res[s_tn][k1] = split and string.splitNSep(v3,split) or v3
            end
        end
    end
    return res
end

function FestivalCarnival:UpdateConsumeItemIconAndCount()
    local consumItemID = (self.ui.m_listTableView_Default:isVisible() == true) and self.defaultItemID or self.luxuryItemID
    if consumItemID == nil then
        return
    end

    local comumeItemID = tonumber(consumItemID)
    if comumeItemID > 0 then
        self.ui.m_itemPicNode:removeAllChildren()
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(comumeItemID))
        
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
        self.ui.m_itemPicNode:addChild(icon)

        local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
        if tinfo == nil then
            return
        end

        local count = tinfo:call("getCNT")
        self.ui.m_itemNumLabel:setString('X' .. count)
    end
end

function FestivalCarnival:getBuyDataBack()
    local offset1 = self.ui.m_listTableView_Default:getContentOffset()
    local offset2 = self.ui.m_listTableView_Luxury:getContentOffset()
    self:getDataBack(true)
    self.ui.m_listTableView_Default:setContentOffset(offset1)
    self.ui.m_listTableView_Luxury:setContentOffset(offset2)

    self:UpdateConsumeItemIconAndCount()

    self.m_lastBoxProgressData = nil
    for i=1,2 do
        self:refreshBoxProgress(self:getBoxProgressData(i,self.ShopMallController:getLastBuRespData()),i)
    end
end

function FestivalCarnival:onDefaultButtonClick()
    self:toggleIdx(1)
end

function FestivalCarnival:onLuxuryButtonClick()
    self:toggleIdx(2)
end

function FestivalCarnival:onRankButtonClick()
    self:toggleIdx(3)
end

function FestivalCarnival:toggleIdx( idx )
    idx = idx or 1
    if self.m_curIdx == idx then
        return
    end

    self.m_curIdx = idx
    for i,v in ipairs(self.m_switchBtns) do
        v:setEnabled( i ~= idx )
    end

    for i,v in ipairs(self.m_contents) do
        v:setVisible( i == idx )
    end

    self:toggleBox(idx)
    if idx < 3 then
        self:UpdateConsumeItemIconAndCount()
        self.ui.m_activityNode:setVisible(true)
        
    elseif idx == 3 then
        self.ui.m_activityNode:setVisible(false)
        -- local content_node = self.m_randPage
        -- if not content_node then
        --     local params = self:getRandkParams()
        --     local winSize = params.viewSize

        --     local rankStr = self.luxuryItemID and getLang("9800011",utils.getItemNameByItemId(self.luxuryItemID)) or getLang("default")
        --     content_node = Drequire("game.activity.FestivalStore.FestivalRankView"):create(params,rankStr)
        --     content_node:setPosition(cc.p(0, winSize.height - content_node:getContentSize().height))
            
        --     content_node:setPowerLable(rankStr)
        --     self.ui.m_rankNode:addChild(content_node)
        -- end
    end

end

-- function FestivalCarnival:getRandkParams(  )
--     local winSize = self.ui.m_rankNode:getContentSize()
--     local params = {
--         type = "festival_mall",
--         viewType = 2,-- 全服
--         viewSize = winSize,
--         pageSize = 20,
--         selfId = utils.getSelfUid()
--     }
--     return params
-- end

function  FestivalCarnival:TryGetData()
    -- self.ShopMallController:getSellItem("21")
   self.ShopMallController:getSellItem()
end

function FestivalCarnival:onConfirmBuy(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
        self.ShopMallController:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
    end
end

function FestivalCarnival:refreshAddImage(  )
    local act = ActivityController:call("getActObj", self.activityId)

    -- 活动图
    if act then
        local spr = nil
        local sf = act:getAdFrame()
        if sf ~= nil then
            spr = cc.Sprite:createWithSpriteFrame(sf)
        else
            spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        end
        local size = self.ui.m_picNode:getContentSize()
        local clipNode = CCClipNode:call("create", size.width, size.height)
        clipNode = tolua.cast(clipNode, "cc.Node")

        self.ui.m_picNode:addChild(clipNode)
        spr:setPosition(cc.p(size.width * 0.5, size.height * 0.5))
        clipNode:addChild(spr)
    end
end

function FestivalCarnival:refreshBoxProgress( _precessData,idx )
    idx = idx or 1
    if idx > 2 then
        return
    end
    if _precessData and #(_precessData) > 0 then
        local progressArr = self.m_progressArr
        if not progressArr then
            progressArr = {}
            self.m_progressArr = progressArr
        end

        local t_view = progressArr[idx]
        local need_create = (not t_view or t_view.m_lastData ~= _precessData)
        if need_create then
            local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 580)
            if _view then
                if t_view then
                    self.ui.m_boxNode:removeChildByTag(idx)
                end
                _view.m_lastData = _precessData
                progressArr[idx] = _view
                _view:setTag(idx)
                self.ui.m_boxNode:addChild(_view)
            end
        -- else
        --     for i=1,2 do
        --         local _v = progressArr[i]
        --         if _v then
        --             _v:setVisible(i == idx)
        --         end
        --     end
        end

        for i=1,2 do
            local _v = progressArr[i]
            if _v then
                _v:setVisible(i == self.m_curIdx)
            end
        end
    end

    self:refreshMyCost(idx)
end

function FestivalCarnival:refreshMyCost( idx )
    if idx > 2 then
        return
    end
    local consumItemID = (self.ui.m_listTableView_Default:isVisible() == true) and self.defaultItemID or self.luxuryItemID
    if consumItemID == nil then
        return
    end

    self.ui.m_mycost:setString(getLang("9800010",utils.getItemNameByItemId(consumItemID),self.m_boxData[consumItemID].score))
end

function FestivalCarnival:showDetail(isDefaultOrLuxury)
    -- dump(isDefaultOrLuxury, "FestivalCarnival:showDetail isDefaultOrLuxury is:")
    assert(false)
    if (isDefaultOrLuxury) then
        self.ui.m_defaultButton:setEnabled(true)
        self.ui.m_luxuryButton:setEnabled(false)
    else
        self.ui.m_defaultButton:setEnabled(false)
        self.ui.m_luxuryButton:setEnabled(true)
    end

    if(isDefaultOrLuxury) then
        self.ui.m_listTableView_Default:setVisible(false)
        self.ui.m_listTableView_Luxury:setVisible(true)
    else
        self.ui.m_listTableView_Default:setVisible(true)
        self.ui.m_listTableView_Luxury:setVisible(false)
    end

    local act = ActivityController:call("getActObj", self.activityId)

    -- 活动图
    if act then
        local spr = nil
        local sf = act:getAdFrame()
        if sf ~= nil then
            spr = cc.Sprite:createWithSpriteFrame(sf)
        else
            spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        end
        local size = self.ui.m_picNode:getContentSize()

        local clipNode = CCClipNode:call("create", size.width, size.height)
        clipNode = tolua.cast(clipNode, "cc.Node")

        self.ui.m_picNode:addChild(clipNode)

        spr:setPosition(cc.p(size.width * 0.5, size.height * 0.5))
        clipNode:addChild(spr)
    end
    
    -- 两个按钮的文字
    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_defaultButton, getLang("9440072"));
    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_luxuryButton, getLang("9440073"));
end

function FestivalCarnival:onClickRecord()
    -- local text = getLang("4250196")
    local text = getLang("9440550")
    YesNoDialog:show(text)
end

function FestivalCarnival:addRankView()
    local configLocal = {
        name = "festival_mall",
        id = "35366001",
        title = "182045"
    }
    local configGlobal = {
        name = "festival_mall",
        id = "35366002",
        title = "182044"
    }
    local viewSize = self.ui.m_rankNode:getContentSize()
    local rankView 
    if CCCommonUtilsForLua:isFunOpenByKey("happy_mall_local_rank") and 
        CCCommonUtilsForLua:isFunOpenByKey("happy_mall_global_rank") then
        rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithTwoGroup(
            configLocal, configGlobal, viewSize
        )
    else
        if CCCommonUtilsForLua:isFunOpenByKey("happy_mall_local_rank") then
            rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                configLocal.id, configLocal.name, viewSize
            )
        else
            rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                configGlobal.id, configGlobal.name, viewSize
            )
        end
    end
    if rankView then
        if self.rankView then
            self.ui.m_rankNode:removeChild(self.rankView)
        end
        self.rankView = rankView
        self.ui.m_rankNode:addChild(self.rankView)
    end
end

return FestivalCarnival



