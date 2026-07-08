local FlowerSendView = class('FlowerSendView', PopupBaseView)

function FlowerSendView:create(uid, name, beauty, pic, picVer, picfraId, hide)
    local view = FlowerSendView.new(uid, name, beauty, pic, picVer, picfraId, hide)
    Drequire("game.flower.FlowerSendView_ui"):create(view, 1)
    if view:initView() then return view end
end

function FlowerSendView:ctor(uid, name, beauty, pic, picVer, picfraId, hide)
    self.uid = uid
    self.name = name
    self.beauty = atoi(beauty)
    self.pic = pic
    self.picVer = picVer
    self.picfraId = picfraId
    self.hide = hide
    self.ctrl = require("game.flower.FlowerController").getInstance()
end

function FlowerSendView:initView()
    self:initAvatar()
    self:initItemData()
    self:initTableView()
    self.ctrl:getMainData()
    registerTouchHandler(self)
    return true
end

function FlowerSendView:touchForbidden()
    self.forbiddenTouch = true
end

function FlowerSendView:initAvatar()
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", self.uid, self.pic, self.picfraId, atoi(self.picVer), 98)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(headIcon)

    self.ui.m_nameLabel:setString(self.name)
    self.ui.m_flowerLabel:setString(getLang("42600007", CC_CMDITOA(self.beauty)))

    if self.hide == false then 
        self.ui.m_helpBtn:setVisible(false)
    end
end

function FlowerSendView:initItemData()
    self.sourceData = {}

    local data = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "beauty_guard_para", "k1")
    local solts = splitString(data, "|")
    for _, solt in ipairs(solts) do
        local info = splitString(solt, ";")
        if #info == 2 then
            local beauty = atoi(info[2]) * self.ctrl.multiple
            table.insert(self.sourceData, {["itemId"] = info[1], ["beauty"] = beauty})
        end
    end
end

function FlowerSendView:initTableView()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = cc.TableView:create(size)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()

    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function FlowerSendView:refreshView(params)
    if params and tolua.cast(params, "CCDictionary") then 
        local data = dictToLuaTable(params)
        if data.beautGirlValue then
            self.beauty = atoi(data.beautGirlValue)
        end
        if data.beautyValue then
            self.beauty = atoi(data.beautyValue)
        end
    end

    self.ui.m_nameLabel:setString(self.name)
    self.ui.m_flowerLabel:setString(getLang("42600007", CC_CMDITOA(self.beauty)))
    self.m_tableView:reloadData()
end

function FlowerSendView:onEnter()
    self.ctrl:getUserBeauty(self.uid)
    self.m_tableView:reloadData()
    registerScriptObserver(self, self.buy, "MSG.FLOWER.BUY")
    registerScriptObserver(self, self.send, "MSG.FLOWER.SEND")
    registerScriptObserver(self, self.refreshView, "MSG.FLOWER.SUCCESS")
    registerScriptObserver(self, self.refreshView, MSG_REFREASH_TOOL_DATA)
end

function FlowerSendView:onExit()
    unregisterScriptObserver(self, "MSG.FLOWER.BUY")
    unregisterScriptObserver(self, "MSG.FLOWER.SEND")
    unregisterScriptObserver(self, "MSG.FLOWER.SUCCESS")
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
end

function FlowerSendView:buy(params)
     local tbl = dictToLuaTable(params)
    if tbl.itemId and tbl.count then
        self.ctrl:sendFlower(self.uid, tbl.itemId, tbl.count, true)
    end
end

function FlowerSendView:send(params)
    local tbl = dictToLuaTable(params)
    if tbl.itemId and tbl.count then
        self.ctrl:sendFlower(self.uid, tbl.itemId, tbl.count, false)
    end
end

function FlowerSendView:onTouchBegan(x, y)
    if self.forbiddenTouch then return false end
    if isTouchInside(self.ui.m_avatarNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function FlowerSendView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("RoleInfoView"), "name")
    dict:setObject(CCString:create(self.uid), "uid")
    LuaController:call("openPopViewInLua", dict)
end

function FlowerSendView:cellSizeForTable(tab,idx)
    return 610, 145
end

function FlowerSendView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.flower.FlowerSendCell"):create()
    end
    local luaIdx = idx + 1
    cell:setData(self.sourceData[luaIdx], idx)
    return cell    
end

function FlowerSendView:numberOfCellsInTableView(tab)
    return #self.sourceData
end

function FlowerSendView:onClickHelp()
    local data = {}
    data[1] = self.uid
    data[2] = self.name
    data[3] = self.beauty
    data[4] = self.pic
    data[5] = self.picVer
    data[6] = self.picfraId
    self.ctrl:notifyHelp(data)
end

return FlowerSendView