local DispatchMember = class("DispatchMember", PopupBaseView)

function DispatchMember:ctor(presentData)
    self.presentData = presentData
    Drequire("game.CommonPopup.CommonEmptyView_ui"):create(self, 1)
    self:createTableView()
end

function DispatchMember:reqData()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    self.ctrl:reqTeamMember(self.ctrl.teamUid, false)
    addLoadingAni(self.ui.m_listNode)
end

function DispatchMember:createTableView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)

    self.ui.m_tipBtn:setVisible(false)
    self.ui.m_titleTxt:setString(getLang(self.presentData.pDialogId))
end

local function sort(m1, m2)
    if atoi(m1.had) == atoi(m2.had) then
        return atoi(m2.power) < atoi(m1.power)
    else
        return atoi(m1.had) < atoi(m2.had)
    end
end

function DispatchMember:refreshView(param)
    removeLoadingAni(self.ui.m_listNode)

    local data = dictToLuaTable(param)
    self.members = data.members or {}

    table.sort(self.members, sort)

    local function dispatch(uid, name) self:dispatch(uid, name) end

    for _, member in ipairs(self.members) do
        member.dispatchCb = dispatch
    end

    self.m_tableView:reloadData()
end

function DispatchMember:dispatch(uid, name)
    if atoi(self.presentData.now) > 0 then
        local function confirm()
            self.ctrl:dispatchPresent(self.presentData.presentId, uid)
        end
        YesNoDialog:show(getLang("110118", name, getLang(self.presentData.pDialogId)), confirm)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200912"))
    end
end

function DispatchMember:dispatchHandler(param)
    local data = dictToLuaTable(param)

    local uid = data.infoDic.uid
    local presentId = data.infoDic.presentId

    if self.presentData.presentId == presentId then
        self.presentData.now = atoi(self.presentData.now) - 1

        for _, member in ipairs(self.members) do
            if member.uid == uid then
                member.had = 1
                break
            end
        end

        table.sort(self.members, sort)
        self.m_tableView:reloadData()
    end
end

function DispatchMember:onEnter()
    self:reqData()

    registerScriptObserver(self, self.refreshView, "msg.craft.myTeam")
    registerScriptObserver(self, self.dispatchHandler, "msg.craft.dispatch")
end

function DispatchMember:onExit()
    unregisterScriptObserver(self, "msg.craft.myTeam")
    unregisterScriptObserver(self, "msg.craft.dispatch")
end

function DispatchMember:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > table.getn(self.members) then return end
    
    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.worldCraft.match.DispatchMemberCell").new()
    end

    local info = self.members[luaIdx]
    cell:refreshCell(info, idx)
	return cell
end

function DispatchMember:numberOfCellsInTableView()
    return math.ceil(table.getn(self.members) / 3)
end

function DispatchMember:numberOfGridsInCell()
    return 3
end

function DispatchMember:gridSizeForTable()
    return 214, 300
end

return  DispatchMember