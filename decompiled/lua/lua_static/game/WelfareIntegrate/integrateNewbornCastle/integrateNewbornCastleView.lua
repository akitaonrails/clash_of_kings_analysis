--[[ 
    日常奖励：城堡升级
 ]]
local integrateNewbornCastleView = class("integrateNewbornCastleView",
    function()
        return cc.Layer:create()
    end
)

integrateNewbornCastleView.__index = integrateNewbornCastleView
local defaultCell = "game.WelfareIntegrate.integrateNewbornCastle.integrateNewbornCastleRewardCell"
if CCCommonUtilsForLua:isFunOpenByKey("new_born_castle_v2") then
    defaultCell = "game.WelfareIntegrate.integrateNewbornCastle.integrateNewbornCastleRewardCell_v2"
end
local rewardCell = Drequire(defaultCell)

function integrateNewbornCastleView:create(viewSize)
    local view = integrateNewbornCastleView.new()
    Drequire("game.WelfareIntegrate.integrateNewbornCastle.integrateNewbornCastleView_ui"):create(view, 8, viewSize)
    if view:initView() then
        return view
    end
end

function integrateNewbornCastleView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_boxListTableView", "game.WelfareIntegrate.integrateNewbornCastle.integrateNewbornCastleViewBoxCell", 0, 6, "ConsumeActivityPointCell")
end

function integrateNewbornCastleView:initView()
    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_topNode:addChild(descNode)
    descNode:setPositionX(320)
    descNode:setVisible(false)
    self.descNode = descNode
    if CCCommonUtilsForLua:isFunOpenByKey("castle_up_new") then
        self.ui.m_tipsLbl:setString(getLang("176389")) --176389=达到对应的城堡等级要求，系统将通过邮件的方式将奖励发送给玩家。
    else
        local listViewSize = self.ui.m_listNode:getContentSize()
        self.ui.m_listNode:setContentSize(cc.size(listViewSize.width, listViewSize.height + 50))
    end
    registerTouchHandler(self)
    return true
end

function integrateNewbornCastleView:initUpDataTbl()
    local data = NewbeeCastleController:getXMLData()
    local showData = {}
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv == 30 then
        mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    end
    -- mainCityLv = 20
    dump(NewbeeCastleController.curLevel, "NewbeeCastleController.curLevel+++")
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

            -- 奖励翻倍数据
            if info.reward_add_rate then
                local rewardAddArr = string.split(info.reward_add_rate, "|")
                local rewardAddRate = {}
                for index, value in ipairs(rewardAddArr) do
                    if value then
                        local valueArr = string.split(value, ";")
                        if #valueArr > 0 then
                            rewardAddRate[valueArr[1]] = valueArr[2]
                        end
                    end
                end

                if #rewardAddRate then
                    tbl.rewardAddRate = rewardAddRate
                end
            end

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

function integrateNewbornCastleView:getTableCellSize(index)
    local itemData = self.m_showData[index]
    return rewardCell.getCellSize(#(itemData.reward), itemData.level >= itemData.curRewardLevel)
end

function integrateNewbornCastleView:tableCellTouched(tab, cell)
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

function integrateNewbornCastleView:initRewardList()
    local offset = nil
    if self._rewardViewList then
        offset = self._rewardViewList:getContentOffset()
    end

    local rewardCell = Drequire(defaultCell)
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
    -- self:pushUpdateTipCountMsg()
end

-- function integrateNewbornCastleView:pushUpdateTipCountMsg()
--     local dict = CCDictionary:create()
--     dict:setObject(CCString:create("integrateNewbornCastle"), "1")
--     CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
-- end

function integrateNewbornCastleView:initTableOffset()
    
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

function integrateNewbornCastleView:onEnter()
    -- 获取数据
    registerScriptObserver(self, self.getDataBack, NewbeeCastleController.getLevelNotifyKey)
    registerScriptObserver(self, self.getDataBack, NewbeeCastleController.getRewardNotifyKey)
    
    NewbeeCastleController:getCurRewardLevel()
end

function integrateNewbornCastleView:onExit()
    unregisterScriptObserver(self, NewbeeCastleController.getLevelNotifyKey)
    unregisterScriptObserver(self, NewbeeCastleController.getRewardNotifyKey)
end

function integrateNewbornCastleView:update(dt)
end

function integrateNewbornCastleView:onTouchBegan(x, y)
    if touchInside(self.ui.m_touchLayer, x, y) then
        return true
    else
        return false
    end
end

function integrateNewbornCastleView:onTouchMoved(x, y)

end

function integrateNewbornCastleView:onTouchEnded(x, y)
    
end

function integrateNewbornCastleView:getDataBack()
    self:initUpDataTbl()
    self:initRewardList()
end

function integrateNewbornCastleView:onTouchCell(itemData)
    if itemData.level > itemData.curRewardLevel then
        -- 9440048=请先领取{0}级奖励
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
function integrateNewbornCastleView:getGuideNode(key)
    Dprint('integrateNewbornCastleView:getGuideNode', key)
    if key == "LUA_UI_integrateCastleReward" then
        local _cell = nil
        for i, v in ipairs(self.m_showData or {}) do
            if v.level >= v.curRewardLevel then
                _cell = self._rewardViewList:cellAtIndex(i-1)
                break
            end
        end
        if _cell then
            local function callBack()
                _cell:onOkBtnClick()
            end
            return _cell:getGuideNode("okBtn")
        end
    end
end

return integrateNewbornCastleView