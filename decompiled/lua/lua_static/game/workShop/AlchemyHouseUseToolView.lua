local AlchemyHouseUseToolView = class("AlchemyHouseUseToolView",PopupBaseView)

function AlchemyHouseUseToolView:create(modelInfo)
    local view = AlchemyHouseUseToolView.new()
    Drequire("game.workShop.AlchemyHouseUseToolView_ui"):create(view)
    if view:initView(modelInfo) then
        return view
    end
end

function AlchemyHouseUseToolView:initView(modelInfo)
    dump(modelInfo,"hxq modelInfo is ")
    self.m_info = modelInfo
    self.type = self.m_info.type
    self.color = self.m_info.color
    self.ctl = require("game.workShop.AlchemyHouseController").getInstance()
    self.ui.m_listTableView._saveOriginOffset = true

    local itemArr = ToolController:call("getToolIdsByType", ToolItemType.AlchemyMap_tType)
    local itemIdTbl = arrayToLuaTable(itemArr)
    self.tblData = {}
    for k,v in pairs(itemIdTbl) do
        local tinfo = ToolController:call("getToolInfoByIdForLua", v)
        if tinfo then
            table.insert(self.tblData, {tinfo=tinfo,parent=self})
        end
    end
    self.ui:setTableViewDataSource("m_listTableView",self.tblData)
    return true
end

function AlchemyHouseUseToolView:onEnter()
    self:setTitleName(getLang("9711223"))
    self:call("showCloseBtn", true)
    registerScriptObserver(self,self.refreshView,"msg.AlchemyHouseUseToolView.refresh")
end

function AlchemyHouseUseToolView:onExit()
    self:call("showCloseBtn", false)
    unregisterScriptObserver(self,"msg.AlchemyHouseUseToolView.refresh")
end

function AlchemyHouseUseToolView:refreshView(dict)
    local data = dictToLuaTable(dict)
    -- dump(data,"hxq AlchemyHouseUseToolView data is")
    local star = tonumber(data.star)
    if star == 3 then
        LuaController:flyHint("", "", getLang("101752"))
        PopupViewController:call("goBackPopupView")
    end
    self.lock = nil
    local itemArr = ToolController:call("getToolIdsByType", ToolItemType.AlchemyMap_tType)
    local itemIdTbl = arrayToLuaTable(itemArr)
    self.tblData = {}
    for k,v in pairs(itemIdTbl) do
        local tinfo = ToolController:call("getToolInfoByIdForLua", v)
        if tinfo then
            table.insert(self.tblData, {tinfo=tinfo,parent=self})
        end
    end
    self.ui:setTableViewDataSource("m_listTableView",self.tblData)
end

function AlchemyHouseUseToolView:upgradeModelQuality(uuid,count)
    if self.m_info.star == 3 then
        LuaController:flyHint("", "", getLang("101752")) 
    end
    if not self.lock then
        self.ctl:reqImproveModelExp(self.type,self.color,uuid,count)
        self.lock = true
    end
end

return AlchemyHouseUseToolView