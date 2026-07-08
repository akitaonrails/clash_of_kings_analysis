local NewbeeCastleView = class("NewbeeCastleView",
    function()
        return PopupBaseView:create()
    end
)
NewbeeCastleView.__index = NewbeeCastleView
local rewardCell = Drequire("game.activity.NewbeeCastle.NewbeeCastleRewardCell")

function NewbeeCastleView:create()
    local view = NewbeeCastleView.new()
    Drequire("game.activity.NewbeeCastle.NewbeeCastleView_ui"):create(view, 8)
    if view:initView() then
        return view
    end
end

function NewbeeCastleView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_boxListTableView", "game.activity.NewbeeCastle.NewbeeCastleViewBoxCell", 0, 6, "ConsumeActivityPointCell")
end

function NewbeeCastleView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "manual")

    local icon = CCLoadSprite:call("createSprite","daily_activity_10.png")
    if not icon then
        icon = CCLoadSprite:call("createSprite","daily_activity_1.png")
    end
    self.ui.m_BGNode:removeAllChildren()
    if icon then
        if CCCommonUtilsForLua:isIosAndroidPad() then
            icon:setScaleY(1.1)
            self.ui.m_zhuziLeft:setPositionY(10)
            self.ui.m_zhuziRight:setPositionY(10)
        end
        self.ui.m_BGNode:addChild(icon)
    else
        dump("error, NewbeeCastleView bg icon not found+++")
    end

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_topNode:addChild(descNode)
    descNode:setPositionX(320)
    descNode:setVisible(false)
    self.descNode = descNode

    self:setTitleName(getLang("9401199"))

    self.ui.m_tipsLbl:setString(getLang("176389")) --176389=达到对应的城堡等级要求，系统将通过邮件的方式将奖励发送给玩家。
    self.ui.m_tipsLbl2:setString(getLang("176388")) --176388=升级城堡，赠送好礼！

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    return true
end

function NewbeeCastleView:initUpDataTbl()
    local data = NewbeeCastleController:getXMLData()
    local showData = {}
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv == 30 then
        mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    end
    -- mainCityLv = 20
    self.curRewardLevel = tonumber(NewbeeCastleController.curLevel)
    self.mainCityLv = mainCityLv
    self.m_showCurIndex = 0

    local function _callBack(itemData)
        self:onTouchCell(itemData)
    end
    local showLevel = mainCityLv + 2
    for i, info in ipairs(data) do
        local level = tonumber(info.level)
        if level <= showLevel then
            local tbl = {}
            tbl.level = level
            tbl.mainCityLv = mainCityLv
            tbl.curRewardLevel = self.curRewardLevel
            tbl._callBack = _callBack
            tbl.isGet = level < self.curRewardLevel
            local tmp1 = string.split(info.item, "|")
            local tmp2 = string.split(info.num, "|")
            local reward = {}
            for key, id in pairs(tmp1) do
                if tmp2[key] then
                    reward[#reward + 1] = {
                        type = 0,
                        itemId = id,
                        num = tonumber(tmp2[key])
                    }
                end
            end
            tbl.reward = reward
            showData[#showData + 1] = tbl
            tbl.index = #showData
            if self.curRewardLevel == level then
                self.m_showCurIndex = #showData
            end
        else
            break
        end
    end
    self.m_showData = showData
end

function NewbeeCastleView:getTableCellSize(index)
    local itemData = self.m_showData[index]
    return rewardCell.getCellSize(#(itemData.reward), itemData.level >= itemData.curRewardLevel)
end

function NewbeeCastleView:tableCellTouched(tab, cell)
    if cell.m_info and self._rewardViewList then
        local index = cell.m_info.index - 1
        if index >= 0 then
            local offset = 0
            for i = 1, index do
                offset = offset + self:getTableCellSize(i).height
            end
            local tableView = self._rewardViewList
            local curOffset = tableView:getContentOffset()
            local minPos = tableView:minContainerOffset()
            tableView:setContentOffset(cc.p(0, minPos.y + offset))

            tableView:checkOffsetRange()
        end
    end
end

function NewbeeCastleView:initRewardList()
    local offset = nil
    if self._rewardViewList then
        offset = self._rewardViewList:getContentOffset()
    end

    local rewardCell = Drequire("game.activity.NewbeeCastle.NewbeeCastleRewardCell")
    if self._rewardViewList then
        self._rewardViewList:reloadData()
    else
        local listViewSize = self.ui.m_listNode:getContentSize()
        local function _touchFunc(beShow, itemData, x, y)
            if beShow then
                self.descNode:setVisible(true)
                local itemId = itemData.itemId
                local name = CCCommonUtilsForLua:getPropById(itemId, "name")
                local content = CCCommonUtilsForLua:getPropById(itemId, "description")
                self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
                local contentSize = self.descNode:getContentSize()
                self.descNode:setPositionY(y + contentSize.height*0.5)
            else
                self.descNode:setVisible(false)
            end
        end


        local function createFunc(index)
            local item = rewardCell.new()
            return item:create({
                itemData = self.m_showData[index + 1],
                touchFunc   = _touchFunc,
                parent = self.ui.m_listNode
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.m_showData[index + 1],
                })
        end

        local function cellSizeFunc(view, index)
            return self:getTableCellSize(index + 1)
        end

        local function _numFunc()
            return #self.m_showData
        end

        self._rewardViewList = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSizeFunc = cellSizeFunc,
        })
        self.ui.m_listNode:addChild(self._rewardViewList)
        self.m_rewardListSize = listViewSize
        -- addTestLayerColor(self._rewardViewList, 200)
    end
    self:initTableOffset()
end

function NewbeeCastleView:initTableOffset()
    
    if self.m_showCurIndex > 0 then
        local offset = 0
        for i = 1, self.m_showCurIndex - 1 do
            offset = offset + self:getTableCellSize(i).height
        end
        local curOffset = self._rewardViewList:getContentOffset()
        self._rewardViewList:setContentOffset(cc.p(0, curOffset.y + offset))
        self._rewardViewList:checkOffsetRange()
    end    
end

function NewbeeCastleView:onEnter()
    -- 获取数据
    registerScriptObserver(self, self.getDataBack, NewbeeCastleController.getLevelNotifyKey)
    registerScriptObserver(self, self.getDataBack, NewbeeCastleController.getRewardNotifyKey)
    
    NewbeeCastleController:getCurRewardLevel()
end

function NewbeeCastleView:onExit()
    unregisterScriptObserver(self, NewbeeCastleController.getLevelNotifyKey)
    unregisterScriptObserver(self, NewbeeCastleController.getRewardNotifyKey)
end

function NewbeeCastleView:update(dt)
end

function NewbeeCastleView:onTouchBegan(x, y)
    return true
end

function NewbeeCastleView:onTouchMoved(x, y)

end

function NewbeeCastleView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.m_bg, x, y)==false then
        PopupViewController:comFunc("removeLastPopupView", 0)
    elseif self.touchType == 2 then
        if self.m_urlNode:isVisible() and touchInside(self.m_urlTouchNode, x, y) then
            local url = self.iosTipUrl
            GameController:call("goTurntoUrl", url)
        end
    end
end

function NewbeeCastleView:getDataBack()
    self:initUpDataTbl()
    self:initRewardList()
end

function NewbeeCastleView:onTouchCell(itemData)
    if itemData.level > itemData.curRewardLevel then
        LuaController:flyHint("", "", getLang("9440048", itemData.curRewardLevel))
        local offset = 0
        for i = 1, itemData.curRewardLevel - 2 do
            offset = offset + self:getTableCellSize(i).height
        end
        local tableView = self._rewardViewList
        local curOffset = tableView:getContentOffset()
        local minPos = tableView:minContainerOffset()
        tableView:setContentOffset(cc.p(0, minPos.y + offset))

        tableView:checkOffsetRange()
    elseif itemData.level == itemData.curRewardLevel then
        NewbeeCastleController:getLevelReward()
    end
end
--------------------------------------------- 月卡模块End ---------------------------------------------------------
return NewbeeCastleView



