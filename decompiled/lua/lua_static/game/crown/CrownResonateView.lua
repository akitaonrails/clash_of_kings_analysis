--[[
    CrownResonateView
    神器共鸣-界面
]]

--*****************************************************************************
--*********************          CrownResonateView         *********************
--*****************************************************************************

local CrownResonateView = class("CrownResonateView", PopupBaseView)

function CrownResonateView:create(dominionIdx)
    local view = CrownResonateView.new()
    Drequire("game.crown.CrownResonateView_ui"):create(view)
    if view:initView(dominionIdx) then
        return view
    end

    return nil
end

function CrownResonateView:initView(dominionIdx)
    self.m_crownManager = require("game.crown.CrownManager")
    if not self.m_crownManager.crown_list or #self.m_crownManager.crown_list == 0 then
        return false
    end

    self.sourceData = self.m_crownManager.crown_list
    self.dominionIdx = dominionIdx
    if self.m_crownManager.isOpenDominion() and dominionIdx ~= nil then
        self.sourceData = self.m_crownManager.getCrownListByDominionIdx(dominionIdx)
    end
    if not self.sourceData or #self.sourceData == 0 then
        return false
    end

    self.m_nameLabelArr  = {self.ui.m_nameLabel1, self.ui.m_nameLabel2, self.ui.m_nameLabel3}
    self.m_deltaLabelArr = {self.ui.m_deltaLabel1, self.ui.m_deltaLabel2, self.ui.m_deltaLabel3}
    self.m_rateLabelArr  = {self.ui.m_rateLabel1, self.ui.m_rateLabel2, self.ui.m_rateLabel3}
    self.m_oldLabelArr  = {self.ui.m_oldLabel1, self.ui.m_oldLabel2, self.ui.m_oldLabel3}
    self.m_arrowArr  = {self.ui.m_arrow1, self.ui.m_arrow2, self.ui.m_arrow3}

    self.m_goodsNodeArr  = {self.ui.m_goodsNode1, self.ui.m_goodsNode2}
    self.m_goodsCountArr = {self.ui.m_goodsCount1, self.ui.m_goodsCount2}
    self.m_goodsBtnArr   = {self.ui.m_goodsBtn1, self.ui.m_goodsBtn2}

    LuaScriptGuideController:getInstance():addUI("ArtifactResonance_INF_1", self.ui.m_okButton)

    self.m_selIndex = 1
    self:onChangeClick()
    self:hideUI()
    self:refreshTableView()
    self:getResonateInfo()
    self:initCResponseHandler()
    return true
end

function CrownResonateView:getResonateInfo()
    local crownData = self.sourceData[self.m_selIndex]
    if crownData and crownData.state ~= self.m_crownManager.crownState_notHave then
        self.m_crownManager.getResonateInfo(crownData.crown_id)
    end
end

function CrownResonateView:refreshTableView()
    local data = {}
    for index, crownData in ipairs(self.sourceData or {}) do
        table.insert(data, {
            index = index,
            crownData = crownData,
            parentView = self,
            tableView = self.ui.m_tableView,
        })
    end
    self.ui:setTableViewDataSource("m_tableView", data)
end

function CrownResonateView:refreshView()
    self:hideUI()
    self.ui.m_curRate:setString(string.format("%.2f%%", self.m_crownManager.getAverageResonance(self.dominionIdx)))

    local oldValue = {}
    local crownData = self.sourceData[self.m_selIndex]
    if crownData then
        local resonanceInfo = crownData.resonanceInfo
        if resonanceInfo then
            --[[
                changeList  array       下次升级同步率变化数组
                    crownId     String      神器id
                    delta       double      变化值
                    resonance   double      同步率 变化后的值
            ]]
            for index, value in ipairs(resonanceInfo.changeList or {}) do
                self.m_nameLabelArr[index]:setVisible(true)
                self.m_deltaLabelArr[index]:setVisible(true)
                self.m_rateLabelArr[index]:setVisible(true)
                self.m_oldLabelArr[index]:setVisible(true)
                self.m_arrowArr[index]:setVisible(true)
    
                local crownIndex = self.m_crownManager.getIndexById(value.crownId)
                local tempData = self.m_crownManager.crown_list[crownIndex]
                oldValue[tempData.crownId] = atoi(value.resonance) - atoi(value.delta)
                self.m_nameLabelArr[index]:setString(getLang(self.m_crownManager.getCrownNameByClassAndId(tempData.class, tempData.crown_id)))
                self.m_rateLabelArr[index]:setString(string.format("%.2f%%", atoi(value.resonance)))
                self.m_oldLabelArr[index]:setString(string.format("%.2f%%", oldValue[tempData.crownId]))
                if atoi(value.delta) > 0 then
                    self.m_deltaLabelArr[index]:setString(string.format("+%.2f%%", tonumber(value.delta)))
                    self.m_deltaLabelArr[index]:setColor(cc.c3b(0, 255, 0))
                    self.m_rateLabelArr[index]:setColor(cc.c3b(0, 255, 0))
                else
                    self.m_deltaLabelArr[index]:setString(string.format("%.2f%%", tonumber(value.delta)))
                    self.m_deltaLabelArr[index]:setColor(cc.c3b(255, 0, 0))
                    self.m_rateLabelArr[index]:setColor(cc.c3b(255, 0, 0))
                end
            end
    
            --[[
                goods       array       需要的道具和数量
                    itemId      String      道具id
                    num         int         需要的数量
            ]]
            for index, value in ipairs(resonanceInfo.goods) do
                self.m_goodsNodeArr[index]:setVisible(true)
                self.m_goodsCountArr[index]:setVisible(true)
                self.m_goodsBtnArr[index]:setVisible(true)
    
                CCCommonUtilsForLua:call("createGoodsIcon", tonumber(value.itemId), self.m_goodsNodeArr[index], CCSizeMake(60, 60))
                local tinfo = ToolController:call("getToolInfoForLua", tonumber(value.itemId))
                if tinfo then
                    local count = tinfo:call("getCNT")
                    self.m_goodsCountArr[index]:setString(string.format("%d/%s", tinfo:call("getCNT"), value.num))
    
                    if count < atoi(value.num) then
                        self.m_goodsCountArr[index]:setColor(cc.c3b(255, 0, 0))
                    else
                        self.m_goodsCountArr[index]:setColor(cc.c3b(255, 255, 255))
                    end
                end
            end

            self.ui.m_okButton:setEnabled(not table_is_empty(resonanceInfo.goods))
    
            self:refreshTableView()
            self:refreshBuff(oldValue)
        end
    end
end

function CrownResonateView:crownResonateCallback()
    if self.m_cresponseNode then
        self.m_cresponseNode:onResponse({
            self.ui.m_curRate
        }, true)
    end
end

function CrownResonateView:refreshBuff(oldValue)
    -- 计算变化前的平均值
    local averageResonance = self.m_crownManager.getAverageResonance(self.dominionIdx)
    local deltaAverage = 0
    local totalValue = 0
    local totalCount = 0
    for _, crown in pairs(self.sourceData or {}) do
        if crown.state ~= self.m_crownManager.crownState_notHave then
            totalCount = totalCount + 1
            if oldValue[crown.crownId] then
                totalValue = totalValue + oldValue[crown.crownId]
            else
                totalValue = totalValue + atoi(crown.resonance)
            end
        end
    end

    if totalCount <= 0 then
        deltaAverage = averageResonance     -- averageResonance - 0
    else
        deltaAverage = averageResonance - totalValue/totalCount
    end
    

    local curCrown = self.sourceData[self.m_selIndex]
    local desc = curCrown.desc
    local values = curCrown.value
    local classDesc = self.m_crownManager.getCrownDesc(curCrown.class, curCrown.subClass, curCrown.crownId)
    local classValues = self.m_crownManager.getCrownValue(curCrown.class,curCrown.subClass, curCrown.crownId)

    if desc ~= "" and classDesc ~= "" then
        desc,values = self.m_crownManager.delSameBufDesc(desc, values, classDesc, classValues)
    end

    local descArr = string.split(desc, "|")
    local valuesArr = string.split(values, "|")

    local isCrownActive = curCrown.state == self.m_crownManager.crownState_active
    local crownResonanceOpen = CCCommonUtilsForLua:isFunOpenByKey("crown_resonance")

    local buffArr = {}
    for index, desc in ipairs(descArr) do
        local value = valuesArr[index]
        local pos = string.find(tostring(value), "%%")
        local parValue = 0
        if pos == string.len(value) then
            local strValue = string.sub(value, 1, string.len(value)-1)
            parValue = tonumber(strValue)
        else
            parValue = tonumber(value)
        end

        local tempAverage = parValue * deltaAverage/100
        local deltaAverageStr = string.format("%.3f", tempAverage)
        if tempAverage >= 0 then
            deltaAverageStr = "+" .. deltaAverageStr
        end

        if pos then
            deltaAverageStr = deltaAverageStr .. "%"
        end

        if isCrownActive then
            table.insert(buffArr, {
                name = desc,
                curValue = value,
                changeValue = deltaAverageStr,
            })
        else
            local tempValue = 0
            if crownResonanceOpen then
                tempValue = parValue * averageResonance / 100
            else
                tempValue = parValue * tonumber(curCrown.assist_pre) / 10000
            end
            local reduceValue = string.format("%.1f", tempValue)
            local subMsgValue = tostring(reduceValue)
            if pos then
                subMsgValue = subMsgValue .. "%"
            end

            table.insert(buffArr, {
                name = desc,
                curValue = string.format("%s(%s)", subMsgValue, value),
                changeValue = deltaAverageStr,
            })
        end
    end

    self.ui:setTableViewDataSource("m_tableViewBuff", buffArr)
end

function CrownResonateView:onChangeClick()
    self.ui.m_btnChange:setEnabled(false)
    self.ui.m_btnBuff:setEnabled(true)
    self.ui.m_infoRoot:setVisible(true)
    self.ui.m_buffRoot:setVisible(false)
end

function CrownResonateView:onBuffClick()
    self.ui.m_btnChange:setEnabled(true)
    self.ui.m_btnBuff:setEnabled(false)
    self.ui.m_infoRoot:setVisible(false)
    self.ui.m_buffRoot:setVisible(true)
end

function CrownResonateView:hideUI()
    for index, value in ipairs(self.m_nameLabelArr) do
        self.m_nameLabelArr[index]:setVisible(false)
        self.m_deltaLabelArr[index]:setVisible(false)
        self.m_rateLabelArr[index]:setVisible(false)
        self.m_oldLabelArr[index]:setVisible(false)
        self.m_arrowArr[index]:setVisible(false)
    end

    for index, value in ipairs(self.m_goodsNodeArr) do
        self.m_goodsNodeArr[index]:setVisible(false)
        self.m_goodsCountArr[index]:setVisible(false)
        self.m_goodsBtnArr[index]:setVisible(false)
        self.m_goodsNodeArr[index]:removeAllChildren()
    end

    self.ui.m_okButton:setEnabled(false)
end

function CrownResonateView:onSelectCrown(index)
    if self.m_selIndex == index then
        return
    end

    self.m_selIndex = index
    self:getResonateInfo()
    CCSafeNotificationCenter:postNotification("CrownResonateCell:refreshSelect")
end

function CrownResonateView:onClickGetGoods1()
    local crownData = self.sourceData[self.m_selIndex]
    local resonanceInfo = crownData and crownData.resonanceInfo
    if resonanceInfo and resonanceInfo.goods and resonanceInfo.goods[1] then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(resonanceInfo.goods[1].itemId)
        if view then
            PopupViewController:call("addPopupView", view)
        end
    end
end

function CrownResonateView:onClickGetGoods2()
    local crownData = self.sourceData[self.m_selIndex]
    local resonanceInfo = crownData and crownData.resonanceInfo
    if resonanceInfo and resonanceInfo.goods and resonanceInfo.goods[2] then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(resonanceInfo.goods[2].itemId)
        if view then
            PopupViewController:call("addPopupView", view)
        end
    end
end

function CrownResonateView:onEnter()
    registerScriptObserver(self, self.refreshView, "CrownResonateView:refreshView")
    registerScriptObserver(self, self.crownResonateCallback, "CrownResonateView:crownResonateCallback")
    registerScriptObserver(self, self.refreshView, MSG_TOOL_CHANGE)
end

function CrownResonateView:onExit()
    unregisterScriptObserver(self, "CrownResonateView:refreshView")
    unregisterScriptObserver(self, "CrownResonateView:crownResonateCallback")
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function CrownResonateView:onOKButtonClick()
    if not self.ui.m_okButton:isEnabled() then
        self.ui.m_okButton:setEnabled(false)
        return
    end
    local crownData = self.sourceData[self.m_selIndex]
    if crownData then
        self.m_crownManager.resonateCrown(crownData.crown_id)
        return true
    end
end

function CrownResonateView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function CrownResonateView:initCResponseHandler()
    local params = {}
    params.moduleType = 2
    params.clickBtn = self.ui.m_okButton
    params.moduleType = 10
    params.requestFun = function()
        return self:onOKButtonClick()
    end
    params.canRequest = function()
        return self.ui.m_okButton:isEnabled()
    end
    self.m_cresponseNode = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params)
    self.ui.m_nodeCresponseParent:addChild(self.m_cresponseNode)
end

return CrownResonateView