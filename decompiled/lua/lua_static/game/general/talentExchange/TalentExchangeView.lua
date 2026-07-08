local TalentExchangeView = class("TalentExchangeView", PopupBaseView)

function TalentExchangeView:ctor()
    Drequire("game.general.talentExchange.TalentExchangeView_ui"):create(self, 1)
    self.mgr = require("game.general.talentExchange.TalentExchangeMgr").getInstance()
    self.mgr:reqData()

    self.ui.m_listView._saveOriginOffset = true
    registerTouchHandler(self)
end

function TalentExchangeView:refreshView()
    if self.waitInterface then
        self.waitInterface:call("remove")
        self.waitInterface = nil
    end

    self.sourceData = {}

    local reslists = ToolController:call("getInstance"):getProperty("m_typeTools")
    local reslist = reslists[3]
    local reslist57 = reslists[57]
    if reslist57 and #reslist57 > 0 then 
        for k,v in pairs(reslist57) do 
            reslist[#reslist+1] = v
        end
    end

    local function storeExp(itemId) self:storeExp(itemId) end

    for i = 1, #reslist do
        local info = ToolController:call("getToolInfoByIdForLua", reslist[i])
        local _type = info:getProperty("type")
        local type2 = info:getProperty("type2")
        local para3 = info:getProperty("para3")
        if (_type == 3 or _type == 57) and type2 == 14 and para3 == '' then
            local itemId = info:getProperty("itemId")
            local count = info:call("getCNT")
            if count > 0 then
                table.insert(self.sourceData, 
                {
                    ["itemId"] = itemId,
                    ["count"] = count,
                    ["cb"] = storeExp,
                    ["name"] = info:call("getName")
                }
            ) 
            end
        end
    end

    -- 排序：para2字段值从小到大排列
    if #self.sourceData > 1 then
        local function sortByPara(a, b)
            local infoA = ToolController:call("getToolInfoByIdForLua", a.itemId)
            local infoB = ToolController:call("getToolInfoByIdForLua", b.itemId)
            if infoA and infoB then
                local paraA = infoA:getProperty('para2')
                local paraB = infoB:getProperty('para2')
                if paraA and paraB then
                    return atoi(paraA) < atoi(paraB)
                end
            end
            return false
        end
        table.sort(self.sourceData, sortByPara)
    end

    self.ui:setTableViewDataSource("m_listView", self.sourceData)

    if #self.sourceData > 0 then    
        self.ui.m_noItemText:setVisible(false)
    else
        self.ui.m_noItemText:setVisible(true)
    end

    local nowStr = CC_ITOA_K(self.mgr.curNum)
    local needStr = CC_ITOA_K(self.mgr.needNum)
    self.ui.m_curNum:setString(nowStr)
    self.ui.m_needNum:setString(getLang('102173', nowStr, needStr))

    if self.mgr.curNum < self.mgr.needNum then
        self.ui.m_needNum:setColor(cc.c3b(255, 35, 35))
    else
        self.ui.m_needNum:setColor(cc.c3b(132, 233, 170))
    end
end

function TalentExchangeView:storeExp(itemId)
    local info = ToolController:call("getToolInfoByIdForLua", itemId)
    if info then
        local count = info:call("getCNT")
        if count > 1 then
            local ToolNumSelectView = Drequire("game.CommonPopup.ToolNumSelectView")
            local view = ToolNumSelectView:create(itemId, count, nil, ToolType.Talent, nil, "confirm" , 1, "msg.talent.store")
            PopupViewController:addPopupView(view)
        else
            self.mgr:store(tostring(itemId), 1)
        end
    end
end

function TalentExchangeView:storeNumSelect(params)
    local tbl = dictToLuaTable(params)
    if tbl.itemId and tbl.count then
        self.mgr:store(tostring(tbl.itemId), atoi(tbl.count))
    end
end

function TalentExchangeView:onEnter()
    registerScriptObserver(self, self.refreshView, "TalentExchangeView:refreshView")
    registerScriptObserver(self, self.storeNumSelect, "msg.talent.store")
end

function TalentExchangeView:onExit()
    unregisterScriptObserver(self, "TalentExchangeView:refreshView")
    unregisterScriptObserver(self, "msg.talent.store")
end

function TalentExchangeView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchStartPoint = ccp(x, y)
        return true
    end
end

function TalentExchangeView:onTouchEnded(x, y)
    if ccpDistance(self.touchStartPoint, ccp(x, y)) > 14 then return end

    self:call("closeSelf")
end

function TalentExchangeView:onClickClose()
    self:call("closeSelf")
end

function TalentExchangeView:onClickExchange()
    if self.mgr.remainExchange < 1 then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("80000056"))
        return 
    end

    if self.mgr.curNum < self.mgr.needNum then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("80000055"))
        return
    end

    self.waitInterface = GameController:call("showWaitInterface1", self.ui.m_exchangeBtn)
    self.mgr:exchange()
end

function TalentExchangeView:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("80000058"))
	PopupViewController:addPopupView(view)
end

return TalentExchangeView