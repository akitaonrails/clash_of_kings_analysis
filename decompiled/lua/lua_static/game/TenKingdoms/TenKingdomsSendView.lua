---十大王国送道具界面
local TenKingdomsSendView = class('TenKingdomsSendView', PopupBaseView)

function TenKingdomsSendView:create(id)
    local view = TenKingdomsSendView.new(id)
    Drequire("game.TenKingdoms.TenKingdomsSendView_ui"):create(view, 1)
    if view:initView() then return view end
end

function TenKingdomsSendView:ctor(id)
    self.id = tonumber(id)
    self.ctrl = require("game.TenKingdoms.TenKingdomsController").getInstance()
end

function TenKingdomsSendView:initView()
  
    self:initItemData()
    self:initTableView()
    registerTouchHandler(self)
 
 
   self.curTag = 1
   self:refreshUI()
    return true
end

function TenKingdomsSendView:refreshServerInfo()
    local serverInfo = self.ctrl.serverInfo
    if table.isNilOrEmpty(serverInfo) then return end
    self.ui.m_iconNode:removeAllChildren()
    local headIcon = nil
    if serverInfo.kingName == "" then
        headIcon = CCLoadSprite:call("createSprite", "g044.png")
        CCCommonUtilsForLua:call("setSpriteMaxSize", headIcon, 98, true)
    else
        headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", serverInfo.uid, serverInfo.pic, serverInfo.picfraId, atoi(serverInfo.picVer), 98)
    end
    self.ui.m_iconNode:addChild(headIcon)
    self.ui.m_lbServer:setString(getLang("105047")..serverInfo.id)
    local kingName = serverInfo.kingName == "" and getLang("682328") or serverInfo.kingName
    self.ui.m_nameLabel:setString(getLang("110025", kingName))
    self.ui.m_flowerLabel:setString(getLang("52095522").. CC_CMDITOA(serverInfo.score))
end

function TenKingdomsSendView:initItemData()
    self.sourceData = {}

    local data = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel" ,  self.ctrl.actId, "para1")
   -- data = "210104;1|210105;10|210106;100|36004607;1|36004608;5"
    local solts = splitString(data, "|")
    for _, solt in ipairs(solts) do
        local info = splitString(solt, ";")
        if #info == 2 then
            local beauty = atoi(info[2]) 
            table.insert(self.sourceData, {["itemId"] = info[1], ["beauty"] = beauty})
        end
    end
end

function TenKingdomsSendView:initTableView()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = cc.TableView:create(size)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()

    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTableSend(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndexSend(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableViewSend(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
end



function TenKingdomsSendView:onEnter()
    self.m_tableView:reloadData()
    registerScriptObserver(self, self.buy, "MSG.FLOWER.BUY")
    registerScriptObserver(self, self.send, "MSG.FLOWER.SEND")
    registerScriptObserver(self, self.refreshUI, "TenKingdomsSendView_refresh")
    registerScriptObserver(self, self.refreshUI, MSG_REFREASH_TOOL_DATA)
end

function TenKingdomsSendView:onExit()
    unregisterScriptObserver(self, "MSG.FLOWER.BUY")
    unregisterScriptObserver(self, "MSG.FLOWER.SEND")
    unregisterScriptObserver(self, "TenKingdomsSendView_refresh")
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
end

function TenKingdomsSendView:buy(params)
     local tbl = dictToLuaTable(params)
    if tbl.itemId and tbl.count then
       self.ctrl:reqSend(self.ctrl.serverInfo.id, tbl.itemId, tbl.count, true)
    end
end

function TenKingdomsSendView:send(params)
    local tbl = dictToLuaTable(params)
    if tbl.itemId and tbl.count then
        self.ctrl:reqSend(self.ctrl.serverInfo.id, tbl.itemId, tbl.count, false)
    end
end

function TenKingdomsSendView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_avatarNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function TenKingdomsSendView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("RoleInfoView"), "name")
    dict:setObject(CCString:create(self.uid), "uid")
    LuaController:call("openPopViewInLua", dict)
end

function TenKingdomsSendView:cellSizeForTableSend(tab,idx)
    return 610, 145
end

function TenKingdomsSendView:tableCellAtIndexSend(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.flower.FlowerSendCell"):create(data)
    end
    local luaIdx = idx + 1
    local data = self.sourceData[luaIdx]
    data.dialogs = {"52095525"} 
    data.isOver = self.ctrl.sendEndTime <= getTimeStamp()
    cell:setData(data, idx)
    return cell    
end

function TenKingdomsSendView:numberOfCellsInTableViewSend(tab)
    return #self.sourceData
end

function TenKingdomsSendView:onClickHelp()
    local data = {}
    data[1] = self.uid
    data[2] = self.name
    data[3] = self.beauty
    data[4] = self.pic
    data[5] = self.picVer
    data[6] = self.picfraId
    self.ctrl:notifyHelp(data)
end

function TenKingdomsSendView:onClickBtn(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 and tag > 2 then
        return
    end
    if self.curTag ~= tag then
        self.curTag = tag
        self:refreshUI()
       
    end
    
end
function TenKingdomsSendView:refreshUI()
   for i = 1, 2 do
       self.ui["m_btn"..i]:setEnabled(self.curTag ~= i)
   end
   self.ui.m_nodeDonate:setVisible(self.curTag == 1)
   self.ui.m_nodeRank:setVisible(self.curTag == 2)
   if self.curTag == 1 then
       self.m_tableView:reloadData()
   elseif self.curTag == 2 then
       self:refreshRank()
   end
   self:refreshServerInfo()
end
function TenKingdomsSendView:refreshRank()
    local isRankNil =  table.isNilOrEmpty(self.ctrl.rankArray)
    self.ui.m_tbRank:setVisible(isRankNil == false)
    self.ui.m_noneTxt:setVisible(isRankNil ==  true)
    if isRankNil ==  false then
        self.ui:setTableViewDataSource("m_tbRank",self.ctrl.rankArray)
    end
    
end

return TenKingdomsSendView